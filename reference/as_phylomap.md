# Create a phylomap from ranks and gene IDs

Builds a
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md)
from a table with the phylostratum rank and the ID of each gene, e.g.
from a gene age inference tool other than GenEra. For GenEra output
files use
[`read_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/read_phylomap.md).

## Usage

``` r
as_phylomap(x, info, strata = NULL)
```

## Arguments

- x:

  A data frame whose first column is the phylostratum rank (numeric, 1 =
  oldest, `NA` for genes without age) and whose second column is the
  gene ID. Further columns are ignored.

- info:

  A
  [PhyloMapInfo](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMapInfo.md).

- strata:

  Optional character vector with the phylostratum names ordered by rank.
  Ranks without a name are labelled `PS<rank>`.

## Value

A
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

## Examples

``` r
ranks <- data.frame(Phylostratum = c(1, 2, 2, 3, NA), GeneID = paste0("g", 1:5))
pm <- as_phylomap(
  ranks,
  PhyloMapInfo(id = "toy", species = "Toyus example"),
  strata = c("cellular organisms", "Eukaryota", "Metazoa")
)
summary(pm)
#> # A tibble: 4 × 3
#>    Rank Phylostratum       n_genes
#>   <int> <fct>                <int>
#> 1     1 cellular organisms       1
#> 2     2 Eukaryota                2
#> 3     3 Metazoa                  1
#> 4    NA NA                       1
```
