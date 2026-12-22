#' @include phylomap.R
NULL

#' Phylomap as a table for myTAI
#'
#' `as_myTAI()` is an S7 generic that converts a phylomap into the two-column
#' table (phylostratum, gene ID) that [myTAI](https://github.com/drostlab/myTAI)
#' matches to expression data with `myTAI::match_map()`.
#'
#' The phylostratum column is a factor whose levels are in rank order, so
#' `as.numeric()` of it gives the ranks myTAI uses to compute the transcriptome
#' age index. Pass `strata_legend = strata(x)` to `myTAI::match_map()` to keep
#' the phylostratum names in myTAI's plots.
#'
#' myTAI does not accept genes without a phylostratum, so these are dropped by
#' default. Their number is `x@n_unassigned`.
#'
#' @param x A [PhyloMap].
#' @param ... Not used.
#' @param drop_unassigned Drop genes without a phylostratum (default `TRUE`).
#' @returns A tibble with the columns `Phylostratum` (factor) and `GeneID`.
#' @examples
#' pm <- load_phylomap("Borreliella_burgdorferi")
#' head(as_myTAI(pm))
#'
#' \dontrun{
#' # expression: data frame with GeneID in column 1 and one column per stage
#' phyex_set <- myTAI::match_map(
#'   expression, as_myTAI(pm),
#'   strata_legend = strata(pm)
#' )
#' myTAI::plot_signature(phyex_set)
#' }
#' @export
as_myTAI <- new_generic("as_myTAI", "x", function(x, ..., drop_unassigned = TRUE) {
  S7_dispatch()
})

method(as_myTAI, PhyloMap) <- function(x, ..., drop_unassigned = TRUE) {
  d <- x@data[, c("Phylostratum", "GeneID")]
  if (drop_unassigned) {
    d <- d[!is.na(d$Phylostratum), ]
  }
  dplyr::as_tibble(d)
}
