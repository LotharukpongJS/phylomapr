test_that("as_myTAI() gives the table myTAI expects", {
  pm <- toy_map()
  m <- as_myTAI(pm)
  expect_named(m, c("Phylostratum", "GeneID"))
  expect_true(is.factor(m$Phylostratum))
  # myTAI cannot handle NA strata, so unassigned genes are dropped by default...
  expect_equal(nrow(m), 4L)
  expect_false(anyNA(m$Phylostratum))
  # ...but the levels (and hence the ranks) are kept, also the empty one
  expect_equal(levels(m$Phylostratum), levels(pm@data$Phylostratum))
  expect_equal(as.integer(m$Phylostratum), c(1L, 2L, 2L, 4L))
  expect_equal(nrow(as_myTAI(pm, drop_unassigned = FALSE)), 6L)
})
