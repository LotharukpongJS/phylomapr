test_that("the bundled index matches the file", {
  idx <- phylomap_index()
  expect_equal(unname(tools::md5sum(example_path("Borreliella_burgdorferi"))), idx$md5)
})
