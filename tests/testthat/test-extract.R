test_that("[ keeps info and levels and stays valid", {
  pm <- toy_map()
  sub <- pm[1:2]
  expect_s3_class(sub, "phylomapr::PhyloMap")
  expect_equal(length(sub), 2L)
  expect_equal(levels(sub@data$Phylostratum), levels(pm@data$Phylostratum))
  expect_identical(sub@info, pm@info)
})
