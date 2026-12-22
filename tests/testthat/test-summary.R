test_that("summary() counts genes per phylostratum, ordered by rank", {
  pm <- as_phylomap(
    data.frame(Phylostratum = c(3, 1, 1, 1, 3, NA, NA, 4), GeneID = paste0("g", 1:8)),
    PhyloMapInfo(id = "toy", species = "Toyus example"),
    strata = c("a", "b", "c", "d")
  )
  s <- summary(pm)
  expect_s3_class(s, "tbl_df")
  expect_named(s, c("Rank", "Phylostratum", "n_genes"))
  expect_true(is.factor(s$Phylostratum))
  # ordered by rank; empty phylostratum 2 is kept with 0 genes
  expect_equal(s$Rank, c(1:4, NA))
  expect_equal(as.character(s$Phylostratum), c("a", "b", "c", "d", NA))
  expect_equal(s$n_genes, c(3L, 0L, 2L, 1L, 2L))
  # genes without a phylostratum are the last row, so counts add up
  expect_equal(sum(s$n_genes), pm@n_genes)
})

test_that("summary() has no NA row when every gene has an age", {
  pm <- as_phylomap(
    data.frame(Phylostratum = c(1, 2, 2), GeneID = c("a", "b", "c")),
    PhyloMapInfo(id = "toy", species = "Toyus example")
  )
  s <- summary(pm)
  expect_equal(nrow(s), 2L)
  expect_false(anyNA(s$Rank))
})

test_that("unassigned genes are reported with their reason", {
  pm <- read_phylomap(example_path("Borreliella_burgdorferi"))
  expect_equal(sum(summary(pm)$n_genes), pm@n_genes)
  expect_equal(unname(sum(pm@unassigned)), pm@n_unassigned)
})
