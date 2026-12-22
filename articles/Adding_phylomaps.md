# Adding phylomaps to phylomapr

This package aims to provide easy access to pre-computed phylomaps. But
the tree of life is huge (there are at least [millions of eukaryotic
species](https://www.nature.com/articles/news.2011.498)) and so the
production of phylomaps, be it for evolutionary transcriptomics or other
genomics/transcriptomics/proteomics studies, is a joint effort. For
advanced gene age mappers who have generated their own phylomaps and
would like to contribute to `phylomapr`, here is a short tutorial to do
just that!

## Easy option

The easiest way (easy here for you, not for me) to contribute is to just
post a github issue with the link to where the phylomap is hosted or the
paper that contains the phylomap and describe the method that was
employed to obtain it (e.g. the version of gene age inference tools such
as `GenEra` and parameters of the sequence aligner)! The maintainers of
phylomapr can then add the phylomaps manually from the link and
description provided.

## Advanced option

A phylomap in `phylomapr` is a gzipped table of gene ages in the format
that [GenEra](https://github.com/josuebarrera/GenEra) writes
(`<taxid>_gene_ages.tsv`), plus one row in the index that describes it.
Both are in the directory `data-raw/phylomaps` of the repository.

Note: this might change when phylomaps can be downloaded instead of
being read from a local directory.

1.  Fork the `phylomapr` repository and clone it in R (see tutorial
    [here](https://www.camplab.net/adding-code-to-an-r-package/): read
    until the end of `B. Rstudio` section).

2.  Get your gene ages into a table with four tab-separated columns:
    gene ID, phylostratum name, phylostratum rank (1 = oldest) and
    taxonomic representativeness. GenEra writes this directly. For
    output of other tools, see
    [`?as_phylomap`](https://lotharukpongjs.github.io/phylomapr/reference/as_phylomap.md):
    phylostratum names and representativeness are optional, and a table
    with only the rank and the gene ID is enough.

3.  Check that `phylomapr` can read the table and that it looks right,
    e.g.

``` r

pm <- read_phylomap(
  "my_gene_ages.tsv",
  info = PhyloMapInfo(
    id = "Genus_species",            # the name of the phylomap, unique in the index
    species = "Genus species",
    taxid = 12345L,                  # NCBI taxonomy ID (optional)
    id_type = "uniprot",             # convention of the gene IDs, see ?PhyloMapInfo
    annotation = "reference protein sequences from Uniprot proteomes",
    tool = "GenEra", aligner = "DIAMOND", aligner_mode = "ultra-sensitive"
  )
)
pm
summary(pm)
```

[`summary()`](https://rdrr.io/r/base/summary.html) shows the number of
genes per phylostratum, which is a quick way to spot problems, such as a
rank-ordered table that is upside down.

4.  Compress the table and put it in `data-raw/phylomaps`:

``` r

con <- gzfile("data-raw/phylomaps/Genus_species.tsv.gz", "w")
writeLines(readLines("my_gene_ages.tsv"), con)
close(con)
```

5.  Add one row to `data-raw/phylomaps/index.tsv`. The columns are: `id`
    (the same as the file name without `.tsv.gz`), `species`, `taxid`,
    `id_type`, `annotation`, `aligner_mode`, `n_genes` (the number of
    genes), `file`, `md5`
    ([`tools::md5sum()`](https://rdrr.io/r/tools/md5sum.html) of the
    file), `size_kb`, `citation`, `doi` and `source` (where the gene
    ages come from). Fields that are not known can stay empty. Then
    check that it can be loaded:

``` r

load_phylomap("Genus_species", dir = "data-raw/phylomaps")
```

6.  Stage the changed files, commit the changes (with description) and
    push your changes to your fork. Then in GitHub, make a pull request.

Done!
