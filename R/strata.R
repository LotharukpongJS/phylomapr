#' @include phylomap.R
NULL

#' Phylostrata of a phylomap
#'
#' `strata()` is an S7 generic that returns the legend of a phylomap: the rank
#' and name of each phylostratum, from oldest (rank 1) to youngest. Phylostrata
#' without any gene are included. The result can be passed to myTAI as
#' `strata_legend`, see [as_myTAI()].
#'
#' @param x A [PhyloMap].
#' @param ... Not used.
#' @returns A tibble with columns `Rank` and `Phylostratum`.
#' @examples
#' strata(load_phylomap("Borreliella_burgdorferi"))
#' @export
strata <- new_generic("strata", "x")

method(strata, PhyloMap) <- function(x, ...) x@strata
