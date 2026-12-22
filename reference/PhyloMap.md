# A phylomap: gene ages of one species

A `PhyloMap` holds the output of gene age inference for one species: the
phylostratum (gene age) of every gene, together with information about
the map
([PhyloMapInfo](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMapInfo.md)):
species, gene ID type, how it was computed, citation.

## Usage

``` r
PhyloMap(data = data.frame(), info = PhyloMapInfo())
```

## Arguments

- data:

  A data frame with the columns described above. Use
  [`read_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/read_phylomap.md),
  [`load_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/load_phylomap.md)
  or
  [`as_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/as_phylomap.md)
  to create one from files or from a rank/gene table instead of building
  it by hand.

- info:

  A
  [PhyloMapInfo](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMapInfo.md).

## Value

A `PhyloMap` S7 object.

## The `@data` table

`@data` is a data frame with one row per gene and the columns

- `Phylostratum`: a **factor**. Its levels are the names of the
  phylostrata ordered from oldest (rank 1) to youngest, so the rank of a
  gene is `as.integer(Phylostratum)`. Every rank from 1 to the youngest
  phylostratum is a level, also if no gene was assigned to it. Genes
  without an age are `NA`.

- `GeneID`: character, unique.

- `Representativeness`: taxonomic representativeness (0-100) reported by
  GenEra for the assignment, `NA` if not available.

- `Unassigned`: for genes with `NA` phylostratum, the reason given by
  the inference tool (e.g. `"Possible contamination or HGT"`), otherwise
  `NA`.

Phylostrata whose name is not known (some sources only report ranks) are
labelled `PS<rank>`, e.g. `PS3`. Levels have to be unique: if two ranks
have the same name (e.g. the mouse lineage has both a genus and a
subgenus "Mus"), the rank is appended to both, e.g. `Mus (27)` and
`Mus (28)`.

## See also

[`summary()`](https://rdrr.io/r/base/summary.html) for the number of
genes per phylostratum,
[`as_myTAI()`](https://lotharukpongjs.github.io/phylomapr/reference/as_myTAI.md)
to use a phylomap with myTAI.

## Additional properties

- `@n_genes`:

  Number of genes (read-only).

- `@species`:

  Species name, from `@info` (read-only).

- `@strata`:

  Table of phylostrata with columns `Rank` and `Phylostratum`
  (read-only), ordered by rank. See
  [`strata()`](https://lotharukpongjs.github.io/phylomapr/reference/strata.md).

- `@unassigned`:

  Named integer vector with the number of genes without phylostratum,
  per reason (read-only).

- `@n_unassigned`:

  Number of genes without phylostratum (read-only).

## Examples

``` r
pm <- load_phylomap("Borreliella_burgdorferi")
pm
#> <PhyloMap> Borreliella burgdorferi [Borreliella_burgdorferi]
#>   1,367 genes in 8 phylostrata, 0 without phylostratum
#>   oldest: cellular organisms | youngest: Borreliella burgdorferi
#>   gene IDs: ncbi_protein | GenEra + DIAMOND (sensitive)
pm@strata
#> # A tibble: 8 × 2
#>    Rank Phylostratum           
#>   <int> <chr>                  
#> 1     1 cellular organisms     
#> 2     2 Bacteria               
#> 3     3 Spirochaetota          
#> 4     4 Spirochaetia           
#> 5     5 Spirochaetales         
#> 6     6 Borreliaceae           
#> 7     7 Borreliella            
#> 8     8 Borreliella burgdorferi
head(pm@data)
#> # A tibble: 6 × 4
#>   Phylostratum       GeneID         Representativeness Unassigned
#>   <fct>              <chr>                       <dbl> <chr>     
#> 1 cellular organisms WP_002556617.1                 85 NA        
#> 2 Bacteria           WP_002556618.1                100 NA        
#> 3 cellular organisms WP_002556628.1                100 NA        
#> 4 cellular organisms WP_002556631.1                100 NA        
#> 5 cellular organisms WP_002556639.1                100 NA        
#> 6 cellular organisms WP_002556647.1                100 NA        
```
