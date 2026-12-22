# phylomapr

![Visitors](https://api.visitorbadge.io/api/visitors?path=https%3A%2F%2Fgithub.com%2FLotharukpongJS%2Fphylomapr&label=Visitors&countColor=%23263759&style=flat)

Visitors

Gene founder events facilitate evolutionary innovations. `phylomapr`
enables quick retrieval of precomputed gene age maps (phylomaps) in R.
Each phylomap is an [`S7`](https://rconsortium.github.io/S7/) object,
like the `PhyloExpressionSet` objects of
[`myTAI`](https://github.com/drostlab/myTAI) (version 2), and integrates
*seamlessly* with it. Furthermore, [carbon footprint of computational
work is on the
rise](https://www.ebi.ac.uk/about/news/perspectives/greener-principles/).
This package helps alleviate that for gene age inference.

## Installation

``` r

# install biomartr
if (!requireNamespace("BiocManager", quietly = TRUE))
  install.packages("BiocManager")

BiocManager::install("ropensci/biomartr")

devtools::install_github("LotharukpongJS/phylomapr")

# to run the evolutionary transcriptomics examples below (myTAI >= 2.0.0)
devtools::install_github("drostlab/myTAI")
```

## Create a `PhyloMap` S7 object from your own gene age data

A `PhyloMap` object can be made from the output of
[GenEra](https://github.com/josuebarrera/GenEra), or of any other gene
age inference tool, in two ways.

**Example 1: from a `.tsv` or `.tsv.gz` file.** The file has four
tab-separated columns, as written by GenEra: gene ID, phylostratum name,
phylostratum rank (1 = oldest) and taxonomic representativeness. The
header line is skipped, whatever its names. `info` (optional) describes
the map.

``` r

library(phylomapr)

Hs <- read_phylomap(
  "data-raw/phylomaps/Homo_sapiens.tsv.gz",
  info = PhyloMapInfo(id = "Homo_sapiens", species = "Homo sapiens", taxid = 9606L, id_type = "uniprot", aligner = "DIAMOND", aligner_mode = "sensitive")
)
Hs
```


    > Hs
    <PhyloMap> Homo sapiens [Homo_sapiens]
      20,598 genes in 0 phylostrata, 181 without phylostratum
      gene IDs: uniprot | GenEra + DIAMOND (sensitive)

**Example 2: from a data frame** with the phylostratum rank (1 = oldest,
`NA` if the gene has no age) in the first column and the gene ID in the
second column. `strata` (optional) gives the names of the phylostrata
ordered by rank; without it they are called `PS1`, `PS2`, …

``` r

set.seed(1)
example_species <- data.frame(
  Phylostratum = sample(c(1:4, NA), 100, replace = TRUE, prob = c(0.4, 0.3, 0.2, 0.05, 0.05)),
  GeneID = paste0("gene", 1:100)
)

pm <- as_phylomap(
  example_species,
  info = PhyloMapInfo(id = "example_species", species = "Example species"),
  strata = c("cellular organisms", "Eukaryota", "Metazoa", "Example species")
)
summary(pm)
```

    # A tibble: 5 × 3
       Rank Phylostratum       n_genes
      <int> <fct>                <int>
    1     1 cellular organisms      38
    2     2 Eukaryota               30
    3     3 Metazoa                 26
    4     4 Example species          2
    5    NA <NA>                     4

## Use Cases

### Retrieve gene age maps using `phylomapr`

A phylomap is a `PhyloMap` object.
[`load_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/load_phylomap.md)
loads one by its ID, e.g. the `phylomap` of *Apostichopus japonicus*
(Japanese sea cucumber) generated using
[GenEra](https://github.com/josuebarrera/GenEra).
[`phylomap_index()`](https://lotharukpongjs.github.io/phylomapr/reference/phylomap_index.md)
lists all available phylomaps and their IDs.

``` r

library(phylomapr)

# folder with the phylomaps: replace `phylomapr.dir` by where you cloned the repository
options(phylomapr.dir = system.file("data-raw/phylomaps", package = "phylomapr"))

phylomap_index()

Aj <- load_phylomap("Apostichopus_japonicus")
Aj
```

    <PhyloMap> Apostichopus japonicus [Apostichopus_japonicus]
      30,032 genes in 11 phylostrata, 503 without phylostratum
      oldest: cellular organisms | youngest: Apostichopus japonicus
      gene IDs: uniprot | GenEra + DIAMOND (ultra-sensitive)

> **Where are the precomputed phylomaps?** The precomputed phylomaps are
> gzipped GenEra tables (`<id>.tsv.gz`) listed in an `index.tsv`. The
> complete collection is in the folder
> [`data-raw/phylomaps`](https://lotharukpongjs.github.io/phylomapr/data-raw/phylomaps)
> of this repository; automatic download on demand is not available yet.
> Until then, download the package and tell `phylomapr` where the folder
> is: for the session with
> `options(phylomapr.dir = system.file("data-raw/phylomaps", package = "phylomapr"))`
> as above (or `options(phylomapr.dir = "<path>/data-raw/phylomaps")` if
> the package is cloned), for every session by putting that line in your
> `.Rprofile` (`usethis::edit_r_profile()` to open it), or for a single
> call with `load_phylomap(id, dir = "<path>/data-raw/phylomaps")`
> (e.g.,
> `load_phylomap("Homo_sapiens", dir = system.file("data-raw/phylomaps", package = "phylomapr"))`).
> If the path is wrong, the error message says so and shows these
> options. Without any of them,
> [`load_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/load_phylomap.md)
> only finds the small phylomap of *Borreliella burgdorferi* that is
> bundled with the package for examples.

The genes and their gene ages are in the `@data` table. As in `myTAI`,
the phylostratum is a `factor` whose levels are the names of the
phylostrata, ordered from the oldest (rank 1) to the youngest, so
[`as.integer()`](https://rdrr.io/r/base/integer.html) gives the rank.
Genes that GenEra could not assign (e.g. possible contamination or
horizontal gene transfer) have `NA` as phylostratum.

``` r

head(Aj@data)
```

    # A tibble: 6 × 4
      Phylostratum       GeneID                        Representativeness Unassigned
      <fct>              <chr>                                      <dbl> <chr>
    1 Eukaryota          tr|A0A0B6VS88|A0A0B6VS88_STI…                 88 <NA>
    2 cellular organisms tr|A0A0G2R1N3|A0A0G2R1N3_STI…                100 <NA>
    3 cellular organisms tr|A0A0H4BK46|A0A0H4BK46_STI…                100 <NA>
    4 Opisthokonta       tr|A0A0X7YCD7|A0A0X7YCD7_STI…                100 <NA>
    5 cellular organisms tr|A0A1B2ZDN7|A0A1B2ZDN7_STI…                100 <NA>
    6 Eukaryota          tr|A0A1X9J403|A0A1X9J403_STI…                 88 <NA>      

[`summary()`](https://rdrr.io/r/base/summary.html) gives the number of
genes per phylostratum, ordered by rank. Phylostrata without any gene
are listed too, and the genes without phylostratum are in the last row.

``` r

summary(Aj)
```

    # A tibble: 12 × 3
        Rank Phylostratum           n_genes
       <int> <fct>                    <int>
     1     1 cellular organisms       15238
     2     2 Eukaryota                 3521
     3     3 Opisthokonta               742
     4     4 Metazoa                    765
     5     5 Eumetazoa                 2476
     6     6 Bilateria                 1211
     7     7 Deuterostomia              409
     8     8 Echinodermata              264
     9     9 Eleutherozoa               466
    10    10 Echinozoa                  150
    11    11 Apostichopus japonicus    4287
    12    NA <NA>                       503

[`data.frame()`](https://rdrr.io/r/base/data.frame.html) converts a
`PhyloMap` S7 object to a dataframe:

``` r

Aj |> data.frame()
# or tibble
Aj |> tibble::as.tibble()
```

[`hist()`](https://rdrr.io/r/graphics/hist.html) plots them, one bar per
phylostratum.

``` r

hist(Aj)
```

![](reference/figures/README-phylomap-hist.png)

Other helpers: `strata(Aj)` is the table of phylostrata (rank and name),
`gene_age(Aj, genes)` looks up the age of genes, `Aj[1:100]` subsets
genes, `Aj@info` holds the information about the map (species, gene ID
type, annotation, GenEra/DIAMOND settings, citation), and
`Aj@unassigned` counts the genes without phylostratum by reason.

The information about the phylomaps of the collection (annotation, tool
and settings, citation, DOI, source) is in
[`phylomap_index()`](https://lotharukpongjs.github.io/phylomapr/reference/phylomap_index.md),
e.g. `phylomap_index()$citation`.

### Loading gene age maps into `myTAI`

[`myTAI`](https://github.com/drostlab/myTAI) facilitates evolutionary
transcriptomic studies. Since version 2, `myTAI` stores the gene
expression together with the gene ages in `S7` objects
(`BulkPhyloExpressionSet`, `ScPhyloExpressionSet`; see its
[vignette](https://drostlab.github.io/myTAI/articles/phylo-expression-object.html)),
which are created from the expression data and a phylomap with
[`myTAI::match_map()`](https://drostlab.github.io/myTAI/reference/match_map.html).
Below are some ways in which gene age maps retrieved via `phylomapr` can
be integrated *seamlessly* into `myTAI`.

[`myTAI::match_map()`](https://drostlab.github.io/myTAI/reference/match_map.html)
takes the phylomap as a table with the phylostratum in the first and the
gene ID in the second column.
[`phylomapr::as_myTAI()`](https://lotharukpongjs.github.io/phylomapr/reference/as_myTAI.md)
returns this table from a `PhyloMap` object (without the genes that have
no phylostratum, which `myTAI` cannot use), and
[`phylomapr::strata()`](https://lotharukpongjs.github.io/phylomapr/reference/strata.md)
provides the names of the phylostrata, so that they show up in the
plots.

#### Plot the developmental hourglass (on simulated gene expression data)

using simulated developmental gene expression of *Apostichopus
japonicus* (Japanese sea cucumber).

``` r

Aj <- phylomapr::load_phylomap("Apostichopus_japonicus")
```

Simulate developmental gene expression.

``` r

# Set the random seed for reproducibility
set.seed(123)

# Generate log-normally distributed counts (controversial) for each gene and developmental stage, and
# create a data frame with the count table: GeneID first, then one column per developmental stage
Aj.expression <- tibble::tibble(
  GeneID = Aj@data$GeneID,
  `24H` = stats::rlnorm(Aj@n_genes, meanlog = 3, sdlog = 1),
  `48H` = stats::rlnorm(Aj@n_genes, meanlog = 3, sdlog = 1),
  `72H` = stats::rlnorm(Aj@n_genes, meanlog = 3, sdlog = 1)
)
```

Match the expression data to the phylomap. This creates a `myTAI`
`BulkPhyloExpressionSet`.

``` r

Aj.phyex <- myTAI::match_map(
  Aj.expression,
  phylomapr::as_myTAI(Aj),
  strata_legend = phylomapr::strata(Aj),
  name = "Apostichopus japonicus (simulated)"
)
```

And plot the transcriptome age index (TAI) of the simulated data.

``` r

myTAI::plot_signature(Aj.phyex, show_p_val = FALSE)
```

![](reference/figures/README-signature.png)

#### Next, transform the simulated gene expression data

Note: this requires `myTAI (version >= 2.0.0)`.

``` r

Aj.phyex.log2 <- myTAI::tf(Aj.phyex, FUN = function(x) log2(x + 1), FUN_name = "log2")
```

Compare the distribution of the raw abundance (TPM) to the one of the
log2-transformed abundance. The expression matrices are in the
`@expression` property of the `myTAI` object.

``` r

par(mfrow = c(1, 2))
hist(Aj.phyex@expression[, "24H"], breaks = 200)
hist(Aj.phyex.log2@expression[, "24H"], breaks = 50)
```

![](reference/figures/README-hist.png)

``` r

myTAI::plot_signature(Aj.phyex.log2, show_p_val = FALSE)
```

![](reference/figures/README-signature-log2.png)

## Tutorials

- [Gene names in different
  databases](https://lotharukpongjs.github.io/phylomapr/articles/GeneIDs.html):
  GeneIDs can differ between databases. This could be an issue when the
  gene age is estimated with one gene naming convention and the RNA-seq
  mapping is done with another. This tutorial shows how one could
  convert gene IDs
  ([`convert_id()`](https://lotharukpongjs.github.io/phylomapr/reference/convert_id.md))
  between databases.
  [`convert_id()`](https://lotharukpongjs.github.io/phylomapr/reference/convert_id.md)
  also takes a `PhyloMap` and returns a `PhyloMap`.

- [Adding phylomaps to
  `phylomapr`](https://lotharukpongjs.github.io/phylomapr/articles/Adding_phylomaps.html):
  Advanced gene age (phylo)mappers who ran their own gene age inference
  may want to contribute to `phylomapr`, which is at its core a
  collaborative effort. This tutorial shows how one could add new
  phylomaps to `phylomapr`. (Being updated for the new `PhyloMap`
  objects: a phylomap is now a GenEra gene age table, which
  [`read_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/read_phylomap.md)
  turns into a `PhyloMap`.)

## Citation

Citations are in
[`phylomap_index()`](https://lotharukpongjs.github.io/phylomapr/reference/phylomap_index.md)
(columns `citation` and `doi`) and in `Aj@info`.

## Acknowledgement

I would like to thank several individuals for making this mini-project
possible.

First I would like to thank Hajk-Georg Drost for providing me with the
intellectual environment that enabled this project.

Furthermore, I would like to thank Susana M. Coelho for hosting and
facilitating this research, as well as the Max Planck Institute for
Biology Tübingen and the Max Planck Society.

I also thank the BMBF-funded de.NBI Cloud within the German Network for
Bioinformatics Infrastructure (de.NBI) (031A532B, 031A533A, 031A533B,
031A534A, 031A535A, 031A537A, 031A537B, 031A537C, 031A537D, 031A538A).
