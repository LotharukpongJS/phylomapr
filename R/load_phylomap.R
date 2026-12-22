#' @include phylomap.R
#' @include read_phylomap.R
NULL

#' Load a phylomap by its ID
#'
#' Looks `id` up in [phylomap_index()] and reads the corresponding file with
#' [read_phylomap()], attaching the information recorded in the index.
#'
#' @param id Phylomap ID, see the `id` column of [phylomap_index()], e.g.
#'   `"Homo_sapiens"`.
#' @inheritParams phylomap_index
#' @returns A [PhyloMap].
#' @examples
#' load_phylomap("Borreliella_burgdorferi")
#' @export
load_phylomap <- function(id, dir = NULL) {
  if (!is.character(id) || length(id) != 1L || is.na(id)) {
    stop("`id` must be a single string.", call. = FALSE)
  }
  dir <- phylomap_dir(dir)
  idx <- phylomap_index(dir)
  row <- idx[idx$id == id, ]
  if (nrow(row) != 1L) {
    near <- utils::head(idx$id[agrepl(id, idx$id, max.distance = 0.2)], 5L)
    stop("No phylomap with id '", id, "' in '", dir, "'.",
         if (length(near)) paste0(" Did you mean: ", paste(near, collapse = ", "), "?")
         else " See phylomap_index().", call. = FALSE)
  }
  path <- file.path(dir, row$file)
  if (!file.exists(path)) {
    stop("The index lists '", row$file, "' but it is not in '", dir, "'.", call. = FALSE)
  }
  na_to <- function(x, to = "") if (is.na(x)) to else x
  info <- PhyloMapInfo(
    id = row$id, species = row$species, taxid = row$taxid,
    id_type = na_to(row$id_type, "unknown"), annotation = na_to(row$annotation),
    tool = "GenEra", aligner = "DIAMOND", aligner_mode = na_to(row$aligner_mode), citation = na_to(row$citation),
    doi = na_to(row$doi)
  )
  read_phylomap(path, info)
}
