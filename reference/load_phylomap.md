# Load a phylomap by its ID

Looks `id` up in
[`phylomap_index()`](https://lotharukpongjs.github.io/phylomapr/reference/phylomap_index.md)
and reads the corresponding file with
[`read_phylomap()`](https://lotharukpongjs.github.io/phylomapr/reference/read_phylomap.md),
attaching the information recorded in the index.

## Usage

``` r
load_phylomap(id, dir = NULL)
```

## Arguments

- id:

  Phylomap ID, see the `id` column of
  [`phylomap_index()`](https://lotharukpongjs.github.io/phylomapr/reference/phylomap_index.md),
  e.g. `"Homo_sapiens"`.

- dir:

  Directory holding the phylomaps (`index.tsv` plus one `<id>.tsv.gz`
  file per map). Defaults to the option `phylomapr.dir`, and if that is
  not set to the small collection bundled with the package. In a clone
  of the repository the complete collection is in `data-raw/phylomaps`.
  See the section "Setting the directory".

## Value

A
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

## Examples

``` r
load_phylomap("Borreliella_burgdorferi")
#> <PhyloMap> Borreliella burgdorferi [Borreliella_burgdorferi]
#>   1,367 genes in 8 phylostrata, 0 without phylostratum
#>   oldest: cellular organisms | youngest: Borreliella burgdorferi
#>   gene IDs: ncbi_protein | GenEra + DIAMOND (sensitive)
```
