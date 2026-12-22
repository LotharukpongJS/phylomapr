#' @include phylomap.R
#' @include make_phylomap_data.R
NULL

#' Read a phylomap from a GenEra gene age file
#'
#' Reads the gene age table written by [GenEra](https://github.com/josuebarrera/GenEra)
#' (`<taxid>_gene_ages.tsv`, optionally gzip-compressed, which is also the
#' format phylomapr stores its phylomaps in) and returns a [PhyloMap].
#'
#' The file must have four tab-separated columns, in this order: gene ID,
#' phylostratum name, phylostratum rank (1 = oldest) and taxonomic
#' representativeness. The header line is skipped, whatever its column names.
#' Genes without a rank (`NA` or empty) are kept as unassigned, with the text in
#' the phylostratum-name column as the reason.
#'
#' @param path Path to a `.tsv` or `.tsv.gz` file.
#' @param info A [PhyloMapInfo] describing the map. If `NULL`, a minimal one is
#'   made from the file name (`id_type = "unknown"`).
#' @returns A [PhyloMap].
#' @examples
#' path <- system.file("extdata", "phylomaps", "Borreliella_burgdorferi.tsv.gz",
#'                     package = "phylomapr")
#' read_phylomap(path)
#' @export
read_phylomap <- function(path, info = NULL) {
  if (!file.exists(path)) {
    stop("File not found: ", path, call. = FALSE)
  }
  x <- utils::read.delim(
    path, header = TRUE, quote = "", comment.char = "", check.names = FALSE,
    na.strings = c("", "NA"),
    colClasses = c("character", "character", "integer", "numeric")
  )
  if (ncol(x) != 4L) {
    stop("Expected 4 columns (gene, phylostratum, rank, representativeness), found ",
         ncol(x), ".", call. = FALSE)
  }
  if (is.null(info)) {
    id <- sub("(_gene_ages)?\\.(tsv|csv)(\\.gz)?$", "", basename(path))
    info <- PhyloMapInfo(id = id, species = gsub("_", " ", id))
  }
  PhyloMap(
    data = make_phylomap_data(x[[1]], x[[3]], name = x[[2]], representativeness = x[[4]]),
    info = info
  )
}
