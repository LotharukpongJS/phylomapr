# Gene age of genes

`gene_age()` is an S7 generic that looks up the phylostratum of genes by
their gene ID.

## Usage

``` r
gene_age(x, genes, ...)
```

## Arguments

- x:

  A
  [PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

- genes:

  Character vector of gene IDs.

- ...:

  Not used.

## Value

A factor the length of `genes` with the levels of `x@data$Phylostratum`.
Genes that are not in the phylomap, or that have no phylostratum, are
`NA`. Use [`as.integer()`](https://rdrr.io/r/base/integer.html) to get
ranks.

## Examples

``` r
pm <- load_phylomap("Borreliella_burgdorferi")
gene_age(pm, c(pm@data$GeneID[1:3], "not-a-gene"))
#> [1] cellular organisms Bacteria           cellular organisms <NA>              
#> 8 Levels: cellular organisms Bacteria Spirochaetota ... Borreliella burgdorferi
```
