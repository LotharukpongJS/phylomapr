test_that("tool_label() writes tool, aligner and mode, leaving out what is missing", {
  info <- function(...) PhyloMapInfo(id = "toy", species = "Toyus example", ...)
  expect_equal(
    tool_label(info(tool = "GenEra", aligner = "DIAMOND", aligner_mode = "sensitive")),
    "GenEra + DIAMOND (sensitive)"
  )
  expect_equal(tool_label(info(tool = "GenEra", aligner = "DIAMOND")), "GenEra + DIAMOND")
  expect_equal(tool_label(info(tool = "GenEra")), "GenEra")
  expect_equal(tool_label(info(aligner = "DIAMOND", aligner_mode = "fast")), "DIAMOND (fast)")
  expect_equal(tool_label(info(aligner_mode = "fast")), "(fast)")
  # NA counts as missing, not as the text "NA"
  expect_equal(
    tool_label(info(tool = "GenEra", aligner = NA_character_, aligner_mode = NA_character_)),
    "GenEra"
  )
  expect_equal(tool_label(info()), "")
})

test_that("a wrong directory explains how to set phylomapr.dir", {
  withr::local_options(phylomapr.dir = "~/does/not/exist")
  expect_error(load_phylomap("Homo_sapiens"), "set by the option `phylomapr.dir`")
  expect_error(load_phylomap("Homo_sapiens"), "options\\(phylomapr.dir = ")
  expect_error(load_phylomap("Homo_sapiens"), ".Rprofile")
  expect_error(phylomap_index(dir = "nope"), "set by the `dir` argument")
})
