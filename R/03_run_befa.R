# =============================================================
# 03_run_befa.R
#
# Run Bayesian Exploratory Factor Analysis (BEFA) with
# non-informative priors across all multi-factor scenarios
# (k = 2, 4, 5) and save aggregated results.
#
# Output: results_befa.xlsx
# =============================================================

library(dplyr)
library(tidyr)
library(furrr)
library(BayesFM)
library(writexl)

datasets <- readRDS("data/ordinal_datasets.rds")

# -------------------------------------------------------------
# Configuration
# -------------------------------------------------------------
# TEST_MODE = TRUE runs only the first scenario with shortened
# MCMC chain (quick check). Set to FALSE for the full study.
TEST_MODE <- TRUE

# -------------------------------------------------------------
# Scenario design (k >= 2)
# -------------------------------------------------------------
specs <- list(
  list(n_factors = 2, n_items = 10, n = c(11, 30,  50,  75,  100)),
  list(n_factors = 2, n_items = 20, n = c(21, 50,  75,  100, 200)),
  list(n_factors = 4, n_items = 20, n = c(21, 50,  75,  100, 200)),
  list(n_factors = 4, n_items = 40, n = c(41, 75,  100, 250, 400)),
  list(n_factors = 5, n_items = 25, n = c(26, 50,  75,  100, 250)),
  list(n_factors = 5, n_items = 50, n = c(51, 75,  200, 300, 500))
)

design <- do.call(rbind, lapply(specs, function(s) {
  expand.grid(
    n_factors = s$n_factors,
    n_items   = s$n_items,
    n         = s$n,
    load_type = c("low", "medium", "high"),
    corr_type = c("orthogonal", "oblique_0.3", "oblique_0.6"),
    stringsAsFactors = FALSE
  )
}))

cat("Total scenarios to evaluate:", nrow(design), "\n")
if (TEST_MODE) {
  design <- design[1, ]
  cat("[TEST MODE] Running only", nrow(design), "scenario\n")
}

# -------------------------------------------------------------
# Index available datasets
# -------------------------------------------------------------
dataset_index <- tibble(name = names(datasets)) |>
  extract(
    name,
    into  = c("tag", "n_factors", "n_items", "n",
              "load_type", "corr_type", "rep"),
    regex = "^([A-Za-z]+)_(\\d+)_(\\d+)_(\\d+)_(low|medium|high)_(orthogonal|oblique_0\\.3|oblique_0\\.6)_(\\d+)$",
    remove  = FALSE,
    convert = TRUE
  )

# -------------------------------------------------------------
# BEFA settings
# -------------------------------------------------------------
BURNIN <- if (TEST_MODE) 200 else 1000
ITER   <- if (TEST_MODE) 1000 else 10000
NID    <- 3

# -------------------------------------------------------------
# Parallel execution
# -------------------------------------------------------------
options(future.globals.maxSize = 8 * 1024^3)
plan(multisession, workers = 5)

results <- vector("list", nrow(design))

for (i in seq_len(nrow(design))) {
  sc   <- design[i, ]
  kmax <- floor(sc$n_items / 3)

  replicas <- dataset_index |>
    filter(
      n_factors == sc$n_factors,
      n_items   == sc$n_items,
      n         == sc$n,
      load_type == sc$load_type,
      corr_type == sc$corr_type
    )

  estimated <- future_pmap(
    list(replicas$name),
    ~ {
      data <- datasets[[..1]]
      set.seed(123)

      fit <- tryCatch(
        befa(data,
             Nid       = NID,
             Kmax      = kmax,
             kappa     = 1,
             kappa0    = 1,
             xi0       = 1,
             indp.tau0 = FALSE,
             S0        = 1,
             nu0       = kmax + 1,
             burnin    = BURNIN,
             iter      = ITER),
        error = function(e) NULL
      )

      if (is.null(fit)) return(NA)

      # Fix column- and sign-switching before summarizing
      fit <- tryCatch(
        post.sign.switch(post.column.switch(fit)),
        error = function(e) fit
      )

      as.numeric(names(which.max(summary(fit)$nfac)))
    },
    .progress = TRUE,
    .options  = furrr_options(seed = TRUE)
  )

  results[[i]] <- tibble(
    n_factors    = sc$n_factors,
    n_items      = sc$n_items,
    n            = sc$n,
    load_type    = sc$load_type,
    corr_type    = sc$corr_type,
    prop_correct = mean(unlist(estimated) == sc$n_factors, na.rm = TRUE),
    mean_bias    = mean(unlist(estimated) - sc$n_factors, na.rm = TRUE)
  )

  cat(sprintf("[%d/%d] done\n", i, nrow(design)))
}

plan(sequential)

write_xlsx(bind_rows(results), "results_befa.xlsx")
cat("\nSaved: results_befa.xlsx\n")
