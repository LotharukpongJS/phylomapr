#' @include phylomap.R
#' @include make_phylomap_data.R
NULL

#' Create a phylomap from ranks and gene IDs
#'
#' Builds a [PhyloMap] from a table with the phylostratum rank and the ID of
#' each gene, e.g. from a gene age inference tool other than GenEra. For GenEra
#' output files use [read_phylomap()].
#'
#' @param x A data frame whose first column is the phylostratum rank (numeric,
#'   1 = oldest, `NA` for genes without age) and whose second column is the gene
#'   ID. Further columns are ignored.
#' @param info A [PhyloMapInfo].
#' @param strata Optional character vector with the phylostratum names ordered
#'   by rank. Ranks without a name are labelled `PS<rank>`.
#' @returns A [PhyloMap].
#' @examples
#' ranks <- data.frame(Phylostratum = c(1, 2, 2, 3, NA), GeneID = paste0("g", 1:5))
#' pm <- as_phylomap(
#'   ranks,
#'   PhyloMapInfo(id = "toy", species = "Toyus example"),
#'   strata = c("cellular organisms", "Eukaryota", "Metazoa")
#' )
#' summary(pm)
#' @export
as_phylomap <- function(x, info, strata = NULL) {
  if (!is.data.frame(x) || ncol(x) < 2L) {
    stop("`x` must be a data frame with the rank in column 1 and the GeneID in column 2.", call. = FALSE)
  }
  rank <- x[[1]]
  if (is.factor(rank)) rank <- as.integer(rank)
  if (!is.null(strata)) {
    rank_ok <- is.na(rank) | (rank >= 1 & rank <= length(strata))
    if (!all(rank_ok)) stop("`strata` has fewer names than the highest rank in `x`.", call. = FALSE)
  }
  PhyloMap(
    data = make_phylomap_data(x[[2]], rank, levels = strata),
    info = info
  )
}
