test_that("ranks without a known name are labelled PS<rank>", {
  pm <- as_phylomap(data.frame(r = c(1, 3, 3), g = c("a", "b", "c")), toy_info())
  expect_equal(levels(pm@data$Phylostratum), c("PS1", "PS2", "PS3"))
})
