# Read a phylomap from a GenEra gene age file

Reads the gene age table written by
[GenEra](https://github.com/josuebarrera/GenEra)
(`<taxid>_gene_ages.tsv`, optionally gzip-compressed, which is also the
format phylomapr stores its phylomaps in) and returns a
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

## Usage

``` r
read_phylomap(path, info = NULL)
```

## Arguments

- path:

  Path to a `.tsv` or `.tsv.gz` file.

- info:

  A
  [PhyloMapInfo](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMapInfo.md)
  describing the map. If `NULL`, a minimal one is made from the file
  name (`id_type = "unknown"`).

## Value

A
[PhyloMap](https://lotharukpongjs.github.io/phylomapr/reference/PhyloMap.md).

## Details

The file must have four tab-separated columns, in this order: gene ID,
phylostratum name, phylostratum rank (1 = oldest) and taxonomic
representativeness. The header line is skipped, whatever its column
names. Genes without a rank (`NA` or empty) are kept as unassigned, with
the text in the phylostratum-name column as the reason.

## Examples

``` r
path <- system.file("extdata", "phylomaps", "Borreliella_burgdorferi.tsv.gz",
                    package = "phylomapr")
read_phylomap(path)
#> <PhyloMap> Borreliella burgdorferi [Borreliella_burgdorferi]
#>   1,367 genes in 8 phylostrata, 0 without phylostratum
#>   oldest: cellular organisms | youngest: Borreliella burgdorferi
#>   gene IDs: unknown
```
