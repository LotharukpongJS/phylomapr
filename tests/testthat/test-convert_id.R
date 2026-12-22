test_that("convert_id() converts a PhyloMap and keeps the phylostratum levels", {
  pm <- as_phylomap(
    data.frame(
      Phylostratum = c(1, 2, 3, NA),
      GeneID = c("sp|P1|A_HUMAN", "sp|P2|B_HUMAN", "sp|P3|C_HUMAN", "sp|P4|D_HUMAN")
    ),
    PhyloMapInfo(id = "toy", species = "Toyus example", id_type = "uniprot"),
    strata = c("old", "mid", "young")
  )
  fake_biomart <- function(genes, mart, dataset, attributes, filters) {
    data.frame(
      uniprot_gn_id = c("P1", "P2", "P3"),
      ensembl_gene_id = c("ENSG1", "ENSG1", "ENSG3"),   # P1 and P2 share a gene
      ensembl_peptide_id = c("ENSP1", "ENSP2", "ENSP3")
    )
  }
  testthat::local_mocked_bindings(biomart = fake_biomart, .package = "biomartr")

  out <- suppressMessages(convert_id(
    pm, dataset = "toy_dataset", attributes = c("ensembl_gene_id", "ensembl_peptide_id")
  ))
  expect_s3_class(out, "phylomapr::PhyloMap")
  expect_equal(out@info@id_type, "ensembl_gene")
  expect_equal(levels(out@data$Phylostratum), c("old", "mid", "young"))
  expect_setequal(out@data$GeneID, c("ENSG1", "ENSG3"))
  # the oldest phylostratum is chosen when several genes map to one ID
  expect_equal(as.integer(gene_age(out, "ENSG1")), 1L)
  expect_equal(as.integer(gene_age(out, "ENSG3")), 3L)
})

test_that("convertID() is a deprecated alias of convert_id()", {
  expect_warning(
    suppressMessages(try(convertID(phylomap = NULL), silent = TRUE)),
    "'convertID' is deprecated"
  )
})
