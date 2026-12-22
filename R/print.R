#' @include phylomap.R
NULL

method(print, PhyloMap) <- function(x, ...) {
  cat(format(x), sep = "\n")
  invisible(x)
}
