#' Information about a phylomap
#'
#' `PhyloMapInfo` records where a phylomap comes from and how it was
#' computed: the species, the annotation the gene IDs belong to, the gene age
#' inference tool and aligner settings, and how to cite it. It is stored in the
#' `@info` property of a [PhyloMap].
#'
#' @param id Stable identifier of the phylomap, e.g. `"Homo_sapiens"` or
#'   `"Homo_sapiens_ENSEMBL_GRCh37hg19"`. Used by [load_phylomap()].
#' @param species Scientific name, e.g. `"Homo sapiens"`.
#' @param taxid NCBI taxonomy ID of the species (`NA` if not known).
#' @param id_type Convention of the gene IDs in the phylomap, one of
#'   `r paste0("\"", phylomap_id_types, "\"", collapse = ", ")`.
#' @param annotation Free-text description of the proteome / annotation the
#'   genes come from.
#' @param tool Gene age inference tool, e.g. `"GenEra"` (empty if not known).
#' @param aligner Sequence aligner used by `tool`, e.g. `"DIAMOND"` (empty if
#'   not known).
#' @param aligner_mode Aligner sensitivity, e.g. `"sensitive"` or
#'   `"ultra-sensitive"`.
#' @param citation Short citation of the source of the phylomap.
#' @param doi DOI of the source (empty if unpublished).
#' @returns A `PhyloMapInfo` S7 object.
#' @examples
#' PhyloMapInfo(
#'   id = "Homo_sapiens", species = "Homo sapiens", taxid = 9606L,
#'   id_type = "uniprot", annotation = "UniProt reference proteome"
#' )
#' @export
PhyloMapInfo <- new_class(
  "PhyloMapInfo",
  package = "phylomapr",
  properties = list(
    id           = class_character,
    species      = class_character,
    taxid        = new_property(class_integer, default = NA_integer_),
    id_type      = new_property(class_character, default = "unknown"),
    annotation   = new_property(class_character, default = ""),
    tool         = new_property(class_character, default = ""),
    aligner      = new_property(class_character, default = ""),
    aligner_mode = new_property(class_character, default = ""),
    citation     = new_property(class_character, default = ""),
    doi          = new_property(class_character, default = "")
  ),
  validator = function(self) {
    scalars <- c("id", "species", "taxid", "id_type", "annotation", "tool",
                 "aligner", "aligner_mode", "citation", "doi")
    bad <- scalars[vapply(scalars, function(p) length(prop(self, p)) != 1L, logical(1))]
    if (length(bad)) {
      return(sprintf("@%s must be length 1", bad))
    }
    if (is.na(self@id) || !nzchar(self@id)) {
      return("@id must be a non-empty string")
    }
    if (!self@id_type %in% phylomap_id_types) {
      sprintf("@id_type must be one of: %s", paste(phylomap_id_types, collapse = ", "))
    }
  }
)
