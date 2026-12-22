test_that("read_phylomap() reads the bundled GenEra file", {
  pm <- read_phylomap(example_path("Borreliella_burgdorferi"))
  expect_s3_class(pm, "phylomapr::PhyloMap")
  expect_equal(pm@n_genes, 1367L)
  expect_equal(levels(pm@data$Phylostratum)[c(1, 8)], c("cellular organisms", "Borreliella burgdorferi"))
  # without `info` a minimal one is made from the file name
  expect_equal(pm@info@id, "Borreliella_burgdorferi")
  expect_equal(pm@info@id_type, "unknown")
})

test_that("read_phylomap() keeps the reason for unassigned genes", {
  tmp <- tempfile(fileext = ".tsv.gz")
  con <- gzfile(tmp, "w")
  writeLines(c(
    "#gene\tphylostratum\trank\ttaxonomic_representativeness",
    "g1\tcellular organisms\t1\t100",
    "g2\tMetazoa\t2\t50",
    "g3\tPossible contamination or HGT\t\t",
    "g4\tAbsent from the DIAMOND/MMseqs2 results\tNA\t"
  ), con)
  close(con)
  pm <- read_phylomap(tmp, PhyloMapInfo(id = "t", species = "T t"))
  expect_equal(pm@n_genes, 4L)
  expect_equal(pm@n_unassigned, 2L)
  expect_equal(
    pm@unassigned,
    c("Absent from the DIAMOND/MMseqs2 results" = 1L, "Possible contamination or HGT" = 1L)
  )
  expect_equal(pm@data$Representativeness, c(100, 50, NA, NA))
})

test_that("read_phylomap() fails clearly", {
  expect_error(read_phylomap("does/not/exist.tsv.gz"), "File not found")
})
