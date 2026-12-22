# List the available phylomaps

Reads the `index.tsv` of a phylomap directory. It has one row per
phylomap with its `id`, species, gene ID type, annotation, number of
genes, citation and source.

## Usage

``` r
phylomap_index(dir = NULL)
```

## Arguments

- dir:

  Directory holding the phylomaps (`index.tsv` plus one `<id>.tsv.gz`
  file per map). Defaults to the option `phylomapr.dir`, and if that is
  not set to the small collection bundled with the package. In a clone
  of the repository the complete collection is in `data-raw/phylomaps`.
  See the section "Setting the directory".

## Value

A tibble.

## Setting the directory

Phylomaps are read from a folder on your computer. Downloading them on
demand is not available yet, so for the complete collection clone or
download the phylomapr repository and use its `data-raw/phylomaps`
folder. Tell phylomapr where it is either for one call with the `dir`
argument, or for the whole session with

    options(phylomapr.dir = "~/phylomapr/data-raw/phylomaps")

(replace `~/phylomapr` by the location of your copy). To set it in every
session, put that line in your `.Rprofile`, which
`usethis::edit_r_profile()` opens. Without `dir` and the option, only
the small phylomap of *Borreliella burgdorferi* that is bundled with the
package is found.

## Examples

``` r
phylomap_index()
#> # A tibble: 1 × 13
#>   id           species taxid id_type annotation aligner_mode n_genes file  md5  
#>   <chr>        <chr>   <int> <chr>   <chr>      <chr>          <int> <chr> <chr>
#> 1 Borreliella… Borrel…    NA ncbi_p… reference… sensitive       1367 Borr… 0b1b…
#> # ℹ 4 more variables: size_kb <dbl>, citation <chr>, doi <chr>, source <chr>
```
