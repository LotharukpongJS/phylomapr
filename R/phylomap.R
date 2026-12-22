#' @include phylomap_info.R
NULL

#' A phylomap: gene ages of one species
#'
#' A `PhyloMap` holds the output of gene age inference for one species: the
#' phylostratum (gene age) of every gene, together with information about the
#' map ([PhyloMapInfo]): species, gene ID type, how it was computed, citation.
#'
#' @section The `@data` table:
#' `@data` is a data frame with one row per gene and the columns
#'
#' * `Phylostratum`: a **factor**. Its levels are the names of the
#'   phylostrata ordered from oldest (rank 1) to youngest, so the rank of a
#'   gene is `as.integer(Phylostratum)`. Every rank from 1 to the youngest
#'   phylostratum is a level, also if no gene was assigned to it. Genes
#'   without an age are `NA`.
#' * `GeneID`: character, unique.
#' * `Representativeness`: taxonomic representativeness (0-100) reported by
#'   GenEra for the assignment, `NA` if not available.
#' * `Unassigned`: for genes with `NA` phylostratum, the reason given by the
#'   inference tool (e.g. `"Possible contamination or HGT"`), otherwise `NA`.
#'
#' Phylostrata whose name is not known (some sources only report ranks) are
#' labelled `PS<rank>`, e.g. `PS3`. Levels have to be unique: if two ranks have
#' the same name (e.g. the mouse lineage has both a genus and a subgenus
#' "Mus"), the rank is appended to both, e.g. `Mus (27)` and `Mus (28)`.
#'
#' @param data A data frame with the columns described above. Use
#'   [read_phylomap()], [load_phylomap()] or [as_phylomap()] to create one from
#'   files or from a rank/gene table instead of building it by hand.
#' @param info A [PhyloMapInfo].
#' @prop n_genes Number of genes (read-only).
#' @prop species Species name, from `@info` (read-only).
#' @prop strata Table of phylostrata with columns `Rank` and `Phylostratum`
#'   (read-only), ordered by rank. See [strata()].
#' @prop unassigned Named integer vector with the number of genes without
#'   phylostratum, per reason (read-only).
#' @prop n_unassigned Number of genes without phylostratum (read-only).
#' @returns A `PhyloMap` S7 object.
#' @seealso [summary()] for the number of genes per phylostratum,
#'   [as_myTAI()] to use a phylomap with myTAI.
#' @examples
#' pm <- load_phylomap("Borreliella_burgdorferi")
#' pm
#' pm@strata
#' head(pm@data)
#' @export
PhyloMap <- new_class(
  "PhyloMap",
  package = "phylomapr",
  properties = list(
    data = new_property(
      class_data.frame,
      validator = function(value) {
        need <- c("Phylostratum", "GeneID", "Representativeness", "Unassigned")
        miss <- setdiff(need, names(value))
        if (length(miss)) {
          return(sprintf("is missing column(s): %s", paste(miss, collapse = ", ")))
        }
        if (!is.factor(value$Phylostratum)) return("$Phylostratum must be a factor")
        if (!is.character(value$GeneID)) return("$GeneID must be character")
        if (!is.numeric(value$Representativeness)) return("$Representativeness must be numeric")
        if (!is.character(value$Unassigned)) return("$Unassigned must be character")
        if (anyNA(value$GeneID)) return("$GeneID must not contain NA")
        if (anyDuplicated(value$GeneID)) return("$GeneID must be unique")
      }
    ),
    info = PhyloMapInfo,
    n_genes = new_property(getter = function(self) nrow(self@data)),
    species = new_property(getter = function(self) self@info@species),
    strata = new_property(getter = function(self) {
      lv <- levels(self@data$Phylostratum)
      dplyr::tibble(Rank = seq_along(lv), Phylostratum = lv)
    }),
    unassigned = new_property(getter = function(self) {
      u <- self@data$Unassigned[is.na(self@data$Phylostratum)]
      tab <- table(u, useNA = "no")
      stats::setNames(as.integer(tab), names(tab))
    }),
    n_unassigned = new_property(getter = function(self) {
      sum(is.na(self@data$Phylostratum))
    })
  )
)
