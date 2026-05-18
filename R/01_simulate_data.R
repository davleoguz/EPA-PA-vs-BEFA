# =============================================================
# 01_simulate_data.R
#
# Generate and save all simulated ordinal datasets across the
# full factorial design described in the article.
#
# Output: data/ordinal_datasets.rds
# =============================================================

library(dplyr)
library(tidyr)
library(purrr)

source("R/helpers/generate_loadings.R")
source("R/helpers/factor_corr_matrix.R")
source("R/helpers/simulate_ordinal.R")

# -------------------------------------------------------------
# Configuration
# -------------------------------------------------------------
# Set TEST_MODE = TRUE for a quick check (5 replications);
# set it to FALSE to run the full study (200 replications).
TEST_MODE <- TRUE
n_reps    <- if (TEST_MODE) 5 else 200

# -------------------------------------------------------------
# Simulation design
# -------------------------------------------------------------
scenarios <- tibble(
  n_factors    = c(1, 1, 2, 2, 4, 4, 5, 5),
  n_items      = c(5, 10, 10, 20, 20, 40, 25, 50),
  sample_sizes = list(
    c(6,  20,  30,  40,  50),
    c(11, 30,  50,  75,  100),
    c(11, 30,  50,  75,  100),
    c(21, 50,  75,  100, 200),
    c(21, 50,  75,  100, 200),
    c(41, 75,  100, 250, 400),
    c(26, 50,  75,  100, 250),
    c(51, 75,  200, 300, 500)
  )
) |>
  unnest_longer(sample_sizes, values_to = "n") |>
  mutate(load_type = list(c("low", "medium", "high"))) |>
  unnest_longer(load_type) |>
  mutate(
    corr_type = map(n_factors, function(k) {
      if (k == 1) "orthogonal"
      else c("orthogonal", "oblique_0.3", "oblique_0.6")
    })
  ) |>
  unnest_longer(corr_type)

# -------------------------------------------------------------
# Generate datasets
# -------------------------------------------------------------
set.seed(999)
datasets <- list()

for (i in seq_len(nrow(scenarios))) {
  sc <- scenarios[i, ]
  for (r in seq_len(n_reps)) {
    key <- paste("BASE",
                 sc$n_factors, sc$n_items, sc$n,
                 sc$load_type, sc$corr_type, r,
                 sep = "_")

    mat <- simulate_ordinal(
      n_factors = sc$n_factors,
      n_items   = sc$n_items,
      n         = sc$n,
      load_type = sc$load_type,
      corr_type = sc$corr_type,
      seed      = 6000 + r
    )

    storage.mode(mat) <- "double"
    datasets[[key]]   <- mat
  }
}

cat("Datasets generated:", length(datasets), "\n")

dir.create("data", showWarnings = FALSE)
saveRDS(datasets, "data/ordinal_datasets.rds")
cat("Saved: data/ordinal_datasets.rds\n")
