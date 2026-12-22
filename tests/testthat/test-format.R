test_that("format()/print() describe the map", {
  out <- format(toy_map())
  expect_match(out[1], "<PhyloMap> Toyus example [toy]", fixed = TRUE)
  expect_match(out[2], "6 genes in 4 phylostrata, 2 without phylostratum")
  expect_output(print(toy_map()), "oldest: old \\| youngest: young")
})
