#' @include phylomap.R
NULL

# All columns of @data as a plain data frame
method(as.data.frame, PhyloMap) <- function(x, ...) as.data.frame(x@data, ...)
