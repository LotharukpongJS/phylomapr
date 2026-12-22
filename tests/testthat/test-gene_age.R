test_that("gene_age() looks up phylostrata by gene ID", {
  pm <- toy_map()
  a <- gene_age(pm, c("g4", "nope", "g5"))
  expect_equal(as.integer(a), c(4L, NA, NA))
  expect_equal(levels(a), levels(pm@data$Phylostratum))
})
