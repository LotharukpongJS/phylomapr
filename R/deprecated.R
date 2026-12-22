#' @rdname convert_id
#' @param ... Arguments passed to `convert_id()`.
#' @section Deprecated:
#' `convertID()` is the former name of `convert_id()` and will be removed in a
#' future version.
#' @export
convertID <- function(...) {
  .Deprecated("convert_id", package = "phylomapr")
  convert_id(...)
}
