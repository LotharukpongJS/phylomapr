# Information about a phylomap

`PhyloMapInfo` records where a phylomap comes from and how it was
computed: the species, the annotation the gene IDs belong to, the gene
age inference tool and aligner settings, and how to cite it. It is
stored in the `@info` property of a
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

## Usage

``` r
PhyloMapInfo(
  id = character(0),
  species = character(0),
  taxid = NA_integer_,
  id_type = "unknown",
  annotation = "",
  tool = "",
  aligner = "",
  aligner_mode = "",
  citation = "",
  doi = ""
)
```

## Arguments

- id:

  Stable identifier of the phylomap, e.g. `"Homo_sapiens"` or
  `"Homo_sapiens_ENSEMBL_GRCh37hg19"`. Used by
  [`load_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/load_phylomap.md).

- species:

  Scientific name, e.g. `"Homo sapiens"`.

- taxid:

  NCBI taxonomy ID of the species (`NA` if not known).

- id_type:

  Convention of the gene IDs in the phylomap, one of "uniprot",
  "ensembl_protein", "ensembl_gene", "ncbi_protein", "jgi", "wormbase",
  "flybase", "custom", "unknown".

- annotation:

  Free-text description of the proteome / annotation the genes come
  from.

- tool:

  Gene age inference tool, e.g. `"GenEra"` (empty if not known).

- aligner:

  Sequence aligner used by `tool`, e.g. `"DIAMOND"` (empty if not
  known).

- aligner_mode:

  Aligner sensitivity, e.g. `"sensitive"` or `"ultra-sensitive"`.

- citation:

  Short citation of the source of the phylomap.

- doi:

  DOI of the source (empty if unpublished).

## Value

A `PhyloMapInfo` S7 object.

## Examples

``` r
PhyloMapInfo(
  id = "Homo_sapiens", species = "Homo sapiens", taxid = 9606L,
  id_type = "uniprot", annotation = "UniProt reference proteome"
)
#> <phylomapr::PhyloMapInfo>
#>  @ id          : chr "Homo_sapiens"
#>  @ species     : chr "Homo sapiens"
#>  @ taxid       : int 9606
#>  @ id_type     : chr "uniprot"
#>  @ annotation  : chr "UniProt reference proteome"
#>  @ tool        : chr ""
#>  @ aligner     : chr ""
#>  @ aligner_mode: chr ""
#>  @ citation    : chr ""
#>  @ doi         : chr ""
```
