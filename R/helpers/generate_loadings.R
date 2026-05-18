# =============================================================
# generate_loadings.R
#
# Randomly sample factor loadings from a uniform distribution.
#
# Arguments
#   p    : number of items
#   type : "low"    -> U(0.35, 0.50)
#          "medium" -> U(0.55, 0.70)
#          "high"   -> U(0.75, 0.90)
# =============================================================

generate_loadings <- function(p, type) {
  switch(type,
    low    = runif(p, 0.35, 0.50),
    medium = runif(p, 0.55, 0.70),
    high   = runif(p, 0.75, 0.90),
    stop("Unknown loading type: ", type)
  )
}
