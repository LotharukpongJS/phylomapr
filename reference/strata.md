# Phylostrata of a phylomap

`strata()` is an S7 generic that returns the legend of a phylomap: the
rank and name of each phylostratum, from oldest (rank 1) to youngest.
Phylostrata without any gene are included. The result can be passed to
myTAI as `strata_legend`, see
[`as_myTAI()`](https://lotharukpongjs.github.io/phylomapr/reference/as_myTAI.md).

## Usage

``` r
strata(x, ...)
```

## Arguments

- x:

  A
  [PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

- ...:

  Not used.

## Value

A tibble with columns `Rank` and `Phylostratum`.

## Examples

``` r
strata(load_phylomap("Borreliella_burgdorferi"))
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
```
