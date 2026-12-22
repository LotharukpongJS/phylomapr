# Histogram of the gene ages of a phylomap

[`hist()`](https://rdrr.io/r/graphics/hist.html) of a
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md)
plots the number of genes in each phylostratum, from the oldest (rank 1,
left) to the youngest. There is one bar per phylostratum (also for
phylostrata without genes), so the bar heights are the `n_genes` of
[summary()](https://lotharukpongjs.github.io/phylomapr/reference/summary.PhyloMap.md).
Genes without a phylostratum are not plotted (see `x@n_unassigned`). The
tool, aligner and aligner mode the phylomap was made with, if known, are
written under the title.

## Arguments

- x:

  A
  [PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

- ...:

  Further arguments passed to
  [`graphics::plot.histogram()`](https://rdrr.io/r/graphics/plothistogram.html),
  e.g. `col`, `border`, `main`, `xlab`, `ylab`, `ylim`.

- labels:

  What to write below the bars: the phylostratum names (`"name"`, the
  default) or their ranks (`"rank"`).

- plot:

  If `FALSE`, only compute the histogram.

## Value

An object of class `"histogram"` (see
[`graphics::hist()`](https://rdrr.io/r/graphics/hist.html)), invisibly
if `plot = TRUE`. Its `counts` are the number of genes per phylostratum.

## Examples

``` r
pm <- load_phylomap("Borreliella_burgdorferi")
hist(pm)

hist(pm, labels = "rank", col = "steelblue", main = "Gene ages")


# the counts without plotting
hist(pm, plot = FALSE)$counts
#> [1] 623 343  23   2  12 309  46   9
```
