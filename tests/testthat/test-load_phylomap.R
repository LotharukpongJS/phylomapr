test_that("phylomap_index() and load_phylomap() use the bundled collection", {
  idx <- phylomap_index()
  expect_true("Borreliella_burgdorferi" %in% idx$id)
  expect_true(all(c("id", "species", "taxid", "id_type", "annotation", "file", "md5") %in% names(idx)))

  pm <- load_phylomap("Borreliella_burgdorferi")
  expect_equal(pm@info@species, "Borreliella burgdorferi")
  expect_equal(pm@info@id_type, "ncbi_protein")
  expect_equal(pm@info@aligner_mode, "sensitive")
  expect_equal(c(pm@info@tool, pm@info@aligner), c("GenEra", "DIAMOND"))
  expect_equal(pm@info@id, idx$id[1])
})

test_that("load_phylomap() suggests ids and checks its input", {
  expect_error(load_phylomap("Borreliella_burgdorfer"), "Did you mean: Borreliella_burgdorferi")
  expect_error(load_phylomap(c("a", "b")), "single string")
  expect_error(load_phylomap("x", dir = tempfile()), "directory not found")
})

test_that("every phylomap of the full collection loads and is consistent", {
  dir <- test_path("..", "..", "data-raw", "phylomaps")
  skip_if_not(file.exists(file.path(dir, "index.tsv")), "full collection not available")
  skip_on_cran()
  idx <- phylomap_index(dir)
  expect_equal(nrow(idx), 72L)
  for (id in idx$id) {
    pm <- load_phylomap(id, dir)
    expect_equal(pm@n_genes, idx$n_genes[idx$id == id], info = id)
    expect_equal(sum(summary(pm)$n_genes), pm@n_genes, info = id)
    expect_true(is.factor(pm@data$Phylostratum), info = id)
  }
})
