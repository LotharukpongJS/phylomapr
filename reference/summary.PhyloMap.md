# Number of genes per phylostratum

[`summary()`](https://rdrr.io/r/base/summary.html) of a
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md)
counts the genes in each phylostratum, ordered from oldest (rank 1) to
youngest. Phylostrata without genes are listed with `n_genes = 0`. Genes
without a phylostratum are counted in a final row with `NA` rank and
phylostratum, so that `n_genes` always sums to the number of genes in
the map; the reasons are in the `@unassigned` property.

## Arguments

- object:

  A
  [PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

- ...:

  Not used.

## Value

A tibble with columns `Rank` (integer), `Phylostratum` (factor with the
levels of the phylomap) and `n_genes` (integer).

## Examples

``` r
pm <- load_phylomap("Borreliella_burgdorferi")
summary(pm)
#> # A tibble: 8 × 3
#>    Rank Phylostratum            n_genes
#>   <int> <fct>                     <int>
#> 1     1 cellular organisms          623
#> 2     2 Bacteria                    343
#> 3     3 Spirochaetota                23
#> 4     4 Spirochaetia                  2
#> 5     5 Spirochaetales               12
#> 6     6 Borreliaceae                309
#> 7     7 Borreliella                  46
#> 8     8 Borreliella burgdorferi       9
pm@unassigned
#> integer(0)
```
