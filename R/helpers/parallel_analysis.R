# =============================================================
# parallel_analysis.R
#
# Estimate the number of factors via Parallel Analysis using
# polychoric correlations.
#
# Arguments
#   data : n x p ordinal matrix
#   n    : sample size (required by fa.parallel)
#
# Returns: integer number of retained factors, or NA on failure.
# =============================================================

library(psych)

parallel_analysis <- function(data, n) {
  R_poly <- tryCatch(
    polychoric(data)$rho,
    error = function(e) NULL
  )

  if (is.null(R_poly) || anyNA(R_poly)) return(NA)

  tryCatch(
    fa.parallel(R_poly,
                n.obs = n,
                fa    = "fa",
                fm    = "minres",
                cor   = "poly",
                plot  = FALSE)$nfact,
    error = function(e) NA
  )
}
