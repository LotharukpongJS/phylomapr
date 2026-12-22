# Changelog

## phylomapr 0.0.3

### S7 phylomaps

- Phylomaps –\> now `S7` objects (<https://rconsortium.github.io/S7/>)
  of class `PhyloMap` (gene ages in `@data`, info about the map in
  `@info`, a `PhyloMapInfo`), consistent with the `S7` objects of myTAI
  \>= 2.0.0.
- `Phylostratum` is a factor whose levels are the phylostratum names
  ordered by rank (oldest first). Phylostrata without genes are kept as
  levels; ranks without a known name are labelled `PS<rank>`.
- The phylostratum names, the taxonomic representativeness and the
  reason why a gene has no phylostratum (contamination/HGT or absent
  from the search results), which were dropped in the earlier
  `.PhyloMap` data frames, are now kept.
- [`summary()`](https://rdrr.io/r/base/summary.html) of a `PhyloMap`
  gives the number of genes per phylostratum, ordered by rank, and
  [`hist()`](https://rdrr.io/r/graphics/hist.html) plots them.
- New functions:
  [`load_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/load_phylomap.md),
  [`phylomap_index()`](https://lotharukpongjs.github.io/phylomapr/reference/phylomap_index.md),
  [`read_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/read_phylomap.md),
  [`as_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/as_phylomap.md),
  [`strata()`](https://lotharukpongjs.github.io/phylomapr/reference/strata.md),
  [`gene_age()`](https://lotharukpongjs.github.io/phylomapr/reference/gene_age.md)
  and
  [`as_myTAI()`](https://lotharukpongjs.github.io/phylomapr/reference/as_myTAI.md)
  (the table for
  [`myTAI::match_map()`](https://drostlab.github.io/myTAI/reference/match_map.html)).
- [`convertID()`](https://lotharukpongjs.github.io/phylomapr/reference/convert_id.md)
  is renamed
  [`convert_id()`](https://lotharukpongjs.github.io/phylomapr/reference/convert_id.md)
  (the old name still works but is deprecated). It accepts and returns a
  `PhyloMap`.
- All 72 phylomaps are available as gzipped GenEra tables in
  `data-raw/phylomaps`, with an `index.tsv` that records information
  about each map (annotation, tool settings, citation, DOI and original
  source file). They are read from a local folder
  (`options(phylomapr.dir = )` or the `dir` argument); downloading on
  demand is not implemented yet.
- **Breaking:** the 72 `<Species>.PhyloMap` data frames and their help
  pages are removed from the package (and `data/`, `LazyData`); use
  `load_phylomap("<Species>")` instead. **Important: your own phylomaps
  can be created with
  [`read_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/read_phylomap.md)
  and
  [`as_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/as_phylomap.md)**.
- Requires R \>= 4.2.0 and the `S7` package.

## phylomapr 0.0.2

### New Functions

- [`convertID()`](https://lotharukpongjs.github.io/phylomapr/reference/convert_id.md)
  converts Gene IDs between databases (e.g. from uniprot to ensembl)

### New Features

- Phylomap added for *Strongylocentrotus purpuratus*.

## phylomapr 0.0.1

Introducing phylomapr 0.0.1:

A package to get precomputed gene age maps (phylomaps) in R.
