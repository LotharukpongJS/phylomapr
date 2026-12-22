test_that("hist() counts genes per phylostratum, one bar per rank", {
  pm <- as_phylomap(
    data.frame(Phylostratum = c(3, 1, 1, 1, 3, NA, NA, 4), GeneID = paste0("g", 1:8)),
    PhyloMapInfo(id = "toy", species = "Toyus example"),
    strata = c("a", "b", "c", "d")
  )
  h <- hist(pm, plot = FALSE)
  expect_s3_class(h, "histogram")
  # same numbers as summary(), also for the empty phylostratum 2; NA genes are not counted
  expect_equal(h$counts, c(3L, 0L, 2L, 1L))
  expect_equal(h$counts, summary(pm)$n_genes[1:4])
  expect_equal(h$mids, 1:4)
})

test_that("hist() draws, restores par() and passes arguments on", {
  pm <- load_phylomap("Borreliella_burgdorferi")
  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  before <- graphics::par("mar")
  expect_no_error(h <- hist(pm))
  expect_equal(graphics::par("mar"), before)
  expect_s3_class(h, "histogram")
  expect_no_error(hist(pm, labels = "rank", col = "steelblue", main = "x", ylim = c(0, 700)))
  expect_error(hist(pm, labels = "bogus"), "should be one of")
})

test_that("hist() fails clearly when no gene has a phylostratum", {
  pm <- as_phylomap(
    data.frame(Phylostratum = c(NA_real_, NA_real_), GeneID = c("a", "b")),
    PhyloMapInfo(id = "toy", species = "Toyus example")
  )
  expect_error(hist(pm), "No gene of the phylomap has a phylostratum")
})

test_that("print() and hist() use the same tool text and skip it when unknown", {
  pm_info <- function(...) as_phylomap(
    data.frame(Phylostratum = c(1, 2), GeneID = c("a", "b")),
    PhyloMapInfo(id = "toy", species = "Toyus example", ...)
  )
  expect_match(format(pm_info(tool = "GenEra", aligner = "DIAMOND"))[4], "| GenEra + DIAMOND", fixed = TRUE)
  expect_no_match(format(pm_info(tool = NA_character_))[4], "NA")
  expect_equal(format(pm_info())[4], "  gene IDs: unknown")

  grDevices::pdf(NULL)
  on.exit(grDevices::dev.off())
  texts <- character()
  testthat::local_mocked_bindings(
    mtext = function(text, ...) texts <<- c(texts, text), .package = "graphics"
  )
  hist(pm_info(tool = "GenEra", aligner = "DIAMOND", aligner_mode = "sensitive"))
  expect_equal(texts, "GenEra + DIAMOND (sensitive)")
  # nothing is written when nothing is known; no count of unassigned genes either
  texts <- character()
  hist(pm_info())
  expect_equal(texts, character())
})
