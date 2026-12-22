# Phylomap as a table for myTAI

`as_myTAI()` is an S7 generic that converts a phylomap into the
two-column table (phylostratum, gene ID) that
[myTAI](https://github.com/drostlab/myTAI) matches to expression data
with
[`myTAI::match_map()`](https://drostlab.github.io/myTAI/reference/match_map.html).

## Usage

``` r
as_myTAI(x, ..., drop_unassigned = TRUE)
```

## Arguments

- x:

  A
  [PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

- ...:

  Not used.

- drop_unassigned:

  Drop genes without a phylostratum (default `TRUE`).

## Value

A tibble with the columns `Phylostratum` (factor) and `GeneID`.

## Details

The phylostratum column is a factor whose levels are in rank order, so
[`as.numeric()`](https://rdrr.io/r/base/numeric.html) of it gives the
ranks myTAI uses to compute the transcriptome age index. Pass
`strata_legend = strata(x)` to
[`myTAI::match_map()`](https://drostlab.github.io/myTAI/reference/match_map.html)
to keep the phylostratum names in myTAI's plots.

myTAI does not accept genes without a phylostratum, so these are dropped
by default. Their number is `x@n_unassigned`.

## Examples

``` r
pm <- load_phylomap("Borreliella_burgdorferi")
head(as_myTAI(pm))
#> # A tibble: 6 × 2
#>   Phylostratum       GeneID        
#>   <fct>              <chr>         
#> 1 cellular organisms WP_002556617.1
#> 2 Bacteria           WP_002556618.1
#> 3 cellular organisms WP_002556628.1
#> 4 cellular organisms WP_002556631.1
#> 5 cellular organisms WP_002556639.1
#> 6 cellular organisms WP_002556647.1

if (FALSE) { # \dontrun{
# expression: data frame with GeneID in column 1 and one column per stage
phyex_set <- myTAI::match_map(
  expression, as_myTAI(pm),
  strata_legend = strata(pm)
)
myTAI::plot_signature(phyex_set)
} # }
```
