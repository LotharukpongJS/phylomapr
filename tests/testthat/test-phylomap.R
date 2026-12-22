test_that("Phylostratum is a factor with one level per rank, in rank order", {
  pm <- toy_map()
  f <- pm@data$Phylostratum
  expect_true(is.factor(f))
  expect_equal(levels(f), c("old", "mid", "gap", "young"))
  # rank == position of the level, also for a rank without genes (3)
  expect_equal(as.integer(f), c(1L, 2L, 2L, 4L, NA, NA))
  expect_equal(pm@strata$Rank, 1:4)
  expect_equal(pm@strata$Phylostratum, levels(f))
})

test_that("computed properties are read-only and correct", {
  pm <- toy_map()
  expect_equal(pm@n_genes, 6L)
  expect_equal(pm@species, "Toyus example")
  expect_equal(pm@n_unassigned, 2L)
  expect_error(pm@n_genes <- 1L, "read-only")
})

test_that("the data validator rejects malformed tables", {
  pm <- toy_map()
  d <- pm@data
  expect_error(PhyloMap(data = d[, c("Phylostratum", "GeneID")], info = toy_info()), "missing column")
  d2 <- d; d2$Phylostratum <- as.integer(d2$Phylostratum)
  expect_error(PhyloMap(data = d2, info = toy_info()), "must be a factor")
  d3 <- d; d3$GeneID[2] <- d3$GeneID[1]
  expect_error(PhyloMap(data = d3, info = toy_info()), "must be unique")
  expect_error(
    as_phylomap(data.frame(r = c(1, 5), g = c("a", "b")), toy_info(), strata = c("x", "y")),
    "fewer names"
  )
})
