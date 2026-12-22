# Build the `@data` table of a PhyloMap from ranks (1 = oldest) and, optionally,
# phylostratum names.
#
# * `levels`: phylostratum names ordered by rank; derived from `rank`/`name`
#   when NULL. Ranks without a known name are labelled `PS<rank>`.
# * `name`: for genes with a rank, the phylostratum name; for genes without a
#   rank, the reason why they are unassigned.
make_phylomap_data <- function(gene, rank, name = NULL, representativeness = NULL,
                               levels = NULL) {
  n <- length(gene)
  rank <- as.integer(rank)
  if (is.null(name)) name <- rep(NA_character_, n)
  if (is.null(representativeness)) representativeness <- rep(NA_real_, n)
  stopifnot(length(rank) == n, length(name) == n, length(representativeness) == n)

  if (is.null(levels)) {
    k <- if (all(is.na(rank))) 0L else max(rank, na.rm = TRUE)
    levels <- if (k > 0L) paste0("PS", seq_len(k)) else character(0)
    known <- unique(data.frame(rank = rank, name = name)[!is.na(rank) & !is.na(name), ])
    if (anyDuplicated(known$rank)) {
      stop("A rank is associated with more than one phylostratum name.", call. = FALSE)
    }
    levels[known$rank] <- known$name
    # two ranks can share a name (e.g. genus and subgenus "Mus"): keep the
    # levels unique by appending the rank to those names
    dup <- levels %in% levels[duplicated(levels)]
    levels[dup] <- paste0(levels[dup], " (", which(dup), ")")
  }
  if (anyDuplicated(levels)) {
    stop("Phylostratum names must be unique.", call. = FALSE)
  }

  data.frame(
    Phylostratum = factor(rank, levels = seq_along(levels), labels = levels),
    GeneID = as.character(gene),
    Representativeness = as.numeric(representativeness),
    Unassigned = ifelse(is.na(rank), name, NA_character_),
    stringsAsFactors = FALSE
  ) |> dplyr::as_tibble()
}
