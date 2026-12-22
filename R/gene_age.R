#' @include phylomap.R
NULL

#' Gene age of genes
#'
#' `gene_age()` is an S7 generic that looks up the phylostratum of genes by
#' their gene ID.
#'
#' @param x A [PhyloMap].
#' @param genes Character vector of gene IDs.
#' @param ... Not used.
#' @returns A factor the length of `genes` with the levels of
#'   `x@data$Phylostratum`. Genes that are not in the phylomap, or that have no
#'   phylostratum, are `NA`. Use `as.integer()` to get ranks.
#' @examples
#' pm <- load_phylomap("Borreliella_burgdorferi")
#' gene_age(pm, c(pm@data$GeneID[1:3], "not-a-gene"))
#' @export
gene_age <- new_generic("gene_age", "x", function(x, genes, ...) S7_dispatch())

method(gene_age, PhyloMap) <- function(x, genes, ...) {
  x@data$Phylostratum[match(genes, x@data$GeneID)]
}
