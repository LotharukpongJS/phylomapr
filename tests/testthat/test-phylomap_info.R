test_that("PhyloMapInfo validates its properties", {
  expect_s3_class(toy_info(), "phylomapr::PhyloMapInfo")
  expect_error(toy_info(id_type = "banana"), "@id_type must be one of")
  expect_error(PhyloMapInfo(id = c("a", "b"), species = "x"), "@id must be length 1")
  expect_error(PhyloMapInfo(id = "", species = "x"), "non-empty")
  expect_true(is.na(toy_info()@taxid))
  expect_false("license" %in% S7::prop_names(toy_info()))
  # nothing is assumed about the tool that made a phylomap
  expect_equal(c(toy_info()@tool, toy_info()@aligner), c("", ""))
  expect_no_match(format(toy_map())[4], "GenEra")
})
