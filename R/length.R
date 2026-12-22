#' @include phylomap.R
NULL

method(length, PhyloMap) <- function(x) nrow(x@data)
