example_path <- function(id) {
  system.file("extdata", "phylomaps", paste0(id, ".tsv.gz"), package = "phylomapr", mustWork = TRUE)
}

toy_info <- function(...) PhyloMapInfo(id = "toy", species = "Toyus example", ...)

toy_map <- function() {
  as_phylomap(
    data.frame(Phylostratum = c(1, 2, 2, 4, NA, NA), GeneID = paste0("g", 1:6)),
    toy_info(),
    strata = c("old", "mid", "gap", "young")
  )
}
