#' @include phylomap.R
NULL

#' Number of genes per phylostratum
#'
#' `summary()` of a [PhyloMap] counts the genes in each phylostratum, ordered
#' from oldest (rank 1) to youngest. Phylostrata without genes are listed with
#' `n_genes = 0`. Genes without a phylostratum are counted in a final row with
#' `NA` rank and phylostratum, so that `n_genes` always sums to the number of
#' genes in the map; the reasons are in the `@unassigned` property.
#'
#' @param object A [PhyloMap].
#' @param ... Not used.
#' @returns A tibble with columns `Rank` (integer), `Phylostratum` (factor with
#'   the levels of the phylomap) and `n_genes` (integer).
#' @examples
#' pm <- load_phylomap("Borreliella_burgdorferi")
#' summary(pm)
#' pm@unassigned
#' @name summary.PhyloMap
#' @aliases summary,PhyloMap-method
NULL

method(summary, PhyloMap) <- function(object, ...) {
  f <- object@data$Phylostratum
  out <- dplyr::tibble(
    Rank = seq_along(levels(f)),
    Phylostratum = factor(levels(f), levels = levels(f)),
    n_genes = as.integer(table(f))
  )
  n_na <- sum(is.na(f))
  if (n_na > 0L) {
    out <- dplyr::bind_rows(
      out,
      dplyr::tibble(
        Rank = NA_integer_,
        Phylostratum = factor(NA_character_, levels = levels(f)),
        n_genes = n_na
      )
    )
  }
  out
}
