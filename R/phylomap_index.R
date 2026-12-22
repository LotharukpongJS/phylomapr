#' List the available phylomaps
#'
#' Reads the `index.tsv` of a phylomap directory. It has one row per phylomap
#' with its `id`, species, gene ID type, annotation, number of genes,
#' citation and source.
#'
#' @section Setting the directory:
#' Phylomaps are read from a folder on your computer. Downloading them on
#' demand is not available yet, so for the complete collection clone or
#' download the phylomapr repository and use its `data-raw/phylomaps` folder.
#' Tell phylomapr where it is either for one call with the `dir` argument, or
#' for the whole session with
#'
#' ```
#' options(phylomapr.dir = "~/phylomapr/data-raw/phylomaps")
#' ```
#'
#' (replace `~/phylomapr` by the location of your copy). To set it in every
#' session, put that line in your `.Rprofile`, which `usethis::edit_r_profile()`
#' opens. Without `dir` and the option, only the small phylomap of
#' *Borreliella burgdorferi* that is bundled with the package is found.
#'
#' @param dir Directory holding the phylomaps (`index.tsv` plus one
#'   `<id>.tsv.gz` file per map). Defaults to the option `phylomapr.dir`, and
#'   if that is not set to the small collection bundled with the package. In a
#'   clone of the repository the complete collection is in `data-raw/phylomaps`.
#'   See the section "Setting the directory".
#' @returns A tibble.
#' @examples
#' phylomap_index()
#' @export
phylomap_index <- function(dir = NULL) {
  dir <- phylomap_dir(dir)
  path <- file.path(dir, "index.tsv")
  if (!file.exists(path)) {
    stop("No index.tsv in '", dir, "'.", call. = FALSE)
  }
  idx <- utils::read.delim(path, quote = "", colClasses = "character", na.strings = "")
  idx$taxid <- as.integer(idx$taxid)
  idx$n_genes <- as.integer(idx$n_genes)
  idx$size_kb <- as.numeric(idx$size_kb)
  dplyr::as_tibble(idx)
}
