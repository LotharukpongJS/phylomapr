test_that("ranks sharing a name get unique levels", {
  # e.g. mouse: genus "Mus" (27) and subgenus "Mus" (28)
  x <- data.frame(
    Phylostratum = c(1, 2, 3),
    GeneID = c("a", "b", "c")
  )
  d <- make_phylomap_data(x$GeneID, x$Phylostratum, name = c("Eukaryota", "Mus", "Mus"))
  expect_equal(levels(d$Phylostratum), c("Eukaryota", "Mus (2)", "Mus (3)"))
  expect_equal(as.integer(d$Phylostratum), 1:3)
})
