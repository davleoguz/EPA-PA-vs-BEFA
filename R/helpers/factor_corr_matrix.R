# =============================================================
# factor_corr_matrix.R
#
# Build the inter-factor correlation matrix (Phi).
#
# Arguments
#   k    : number of factors
#   type : "orthogonal"  -> identity matrix
#          "oblique_0.3" -> off-diagonal = 0.3, diagonal = 1
#          "oblique_0.6" -> off-diagonal = 0.6, diagonal = 1
# =============================================================

factor_corr_matrix <- function(k, type) {
  switch(type,
    orthogonal  = diag(k),
    oblique_0.3 = matrix(0.3, k, k) + diag(0.7, k),
    oblique_0.6 = matrix(0.6, k, k) + diag(0.4, k),
    stop("Unknown correlation type: ", type)
  )
}
