# =============================================================
# simulate_ordinal.R
#
# Simulate one ordinal dataset with a defined factor structure.
# Continuous multivariate normal scores are discretized into
# 5 ordinal categories using fixed symmetric thresholds.
#
# Returns an n x p integer matrix with values in {1, 2, 3, 4, 5}.
# =============================================================

library(MASS)

simulate_ordinal <- function(n_factors, n_items, n,
                             load_type, corr_type,
                             seed = NULL) {
  if (!is.null(seed)) set.seed(seed)

  k <- n_factors
  p <- n_items
  items_per_factor <- ceiling(p / k)

  # Factor loading matrix (Lambda)
  Lambda <- matrix(0, nrow = p, ncol = k)
  for (j in seq_len(k)) {
    rows <- seq((j - 1) * items_per_factor + 1,
                min(j * items_per_factor, p))
    Lambda[rows, j] <- generate_loadings(length(rows), load_type)
  }

  # Inter-factor correlation matrix (Phi), uniquenesses (Psi),
  # and covariance matrix (Sigma)
  Phi   <- factor_corr_matrix(k, corr_type)
  Psi   <- diag(1 - diag(Lambda %*% Phi %*% t(Lambda)))
  Sigma <- Lambda %*% Phi %*% t(Lambda) + Psi

  # Simulate continuous data and discretize into 5 ordinal categories
  continuous <- mvrnorm(n, mu = rep(0, p), Sigma = Sigma)
  apply(continuous, 2, function(x) {
    cut(x,
        breaks = c(-Inf, -0.841, -0.253, 0.253, 0.841, Inf),
        labels = FALSE)
  })
}
