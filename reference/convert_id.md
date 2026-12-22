# Convert Gene IDs between databases

*convert_id* takes a phylomap with gene IDs from one database and
converts them gene IDs used in another database. This function wraps
around the packages `biomartr`, `stringr` and `dplyr`.

## Usage

``` r
convert_id(
  phylomap = phylomap,
  mart = "ENSEMBL_MART_ENSEMBL",
  dataset = NULL,
  attributes = c("ensembl_gene_id", "ensembl_peptide_id"),
  filters = "uniprot_gn_id",
  split_uniprot_gene = TRUE
)

convertID(...)
```

## Arguments

- phylomap:

  a
  [PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md),
  e.g. `load_phylomap("Homo_sapiens")`, whose GeneIDs are to be
  converted. A data frame with the phylostratum rank in the first column
  and the GeneID in the second column is also accepted.

- mart:

  a character string specifying the mart to be used. Users can obtain
  available marts using
  [`biomartr::getMarts()`](https://docs.ropensci.org/biomartr/reference/getMarts.html).

- dataset:

  a character string specifying the dataset within the mart to be used,
  e.g. `dataset = "hsapiens_gene_ensembl"`.

- attributes:

  a character vector specifying the attributes that shall be used, e.g.
  `attributes = c("ensembl_gene_id", "ensembl_peptide_id")`.

- filters:

  a character vector specifying the filter (query key) for the BioMart
  query, `e.g. filter = "uniprot_gn_id"`.

- split_uniprot_gene:

  a Boolean value specifying whether the uniprot geneIDs (e.g.
  sp\|A0A061ACU2\|PIEZ1_CAEEL) should be split (via
  `stringr::str_split(x, "[|]"))[2])`)

- ...:

  Arguments passed to `convert_id()`.

## Value

A
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md)
if `phylomap` is a
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md)
(with the same phylostratum levels; `@info@id_type` is set from
`attributes[1]` and `Representativeness` is dropped), otherwise a data
frame with the columns `Phylostratum` and `GeneID`.

## Details

Gene IDs differ between databases used. Through `convert_id()`, users
can obtain the corresponding Gene IDs from a different database, e.g.
ENSEMBL.

Note: the lowest (oldest) phylostratum for each gene is chosen.

## Deprecated

`convertID()` is the former name of `convert_id()` and will be removed
in a future version.

## References

Lotharukpong JS et al. (2023) (unpublished)

Drost HG, Paszkowski J. Biomartr: genomic data retrieval with R.
Bioinformatics (2017) 33(8): 1216-1217.
doi:10.1093/bioinformatics/btw821.

## Examples

``` r
if (FALSE) { # \dontrun{
# the first 100 genes of the Homo_sapiens phylomap (see ?load_phylomap for
# where the phylomaps are read from)
phylomap_example <- load_phylomap("Homo_sapiens", dir = "data-raw/phylomaps")[1:100]

# convert phylomap from uniprot to ensembl gene IDs.
converted_phylomap_example <- convert_id(
      phylomap = phylomap_example,
      mart = "ENSEMBL_MART_ENSEMBL",
      dataset = "hsapiens_gene_ensembl",
      filters = "uniprot_gn_id"
)

# Previously
phylomap_example
# Converted
converted_phylomap_example
} # }
```
