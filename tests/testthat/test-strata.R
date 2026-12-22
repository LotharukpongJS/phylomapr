test_that("strata() returns the legend of the phylomap", {
  pm <- toy_map()
  expect_identical(strata(pm), pm@strata)
})
