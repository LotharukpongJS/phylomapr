#' @include phylomap.R
NULL

# Subset genes; the result is still a valid PhyloMap with the same info and
# the same phylostratum levels.
method(`[`, PhyloMap) <- function(x, i, ...) {
  x@data <- x@data[i, , drop = FALSE]
  x
}
