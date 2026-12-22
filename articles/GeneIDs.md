# Gene names in different databases

## Motivation

The GeneID labels differ across databases. This is a potential problem
when gene age inference has been performed from protein sequences
obtained from one database (e.g. UniProtKB) and the RNA-seq
quantification has been performed on genes from another database
(e.g. ENSEMBL).

## Solution 1

In `phylomapr`, we try to mitigate this issue using the helper function
[`convert_id()`](https://lotharukpongjs.github.io/phylomapr/reference/convert_id.md),
which essentially wraps around the function `biomart()` in the
[`biomartr`](https://docs.ropensci.org/biomartr/) package. In this
article, we give an example of how *C. elegans* phylomaps can be
converted from the uniprot format to the wormbase format.

Typically, the gene IDs can be converted to the ENSEMBLE gene IDs, whose
`biomartr` attributes are `ensembl_gene_id` and `ensembl_peptide_id` by
default.

``` r

# default run of convert_id
Caenorhabditis_elegans.PhyloMap.ENSEMBL <- 
  phylomapr::convert_id(
    phylomap = phylomapr::load_phylomap("Caenorhabditis_elegans"),
    mart = "ENSEMBL_MART_ENSEMBL",
    dataset = "celegans_gene_ensembl",
    filters = "uniprot_gn_id"
    )
```

If you run this, the gene IDs are named as e.g. `WBGene00000001`.
However, gene IDs in other RNA-seq experiments employ other gene names.
In the case of *C. elegans* this may be wormbase IDs (e.g. `2L52.1a`).
How can we convert the phylomaps to accommodate this?

First, the `organismFilters` function in `biomartr` can be used to
obtain the attributes. Here, we ask for the topic `worm` because we are
interested in wormbase IDs

``` r

# queries the BioMart web service, so it needs an internet connection
c_elegans_BM.filt <- organismFilters(organism = "Caenorhabditis elegans", topic = "worm")
c_elegans_BM.filt
```

After scrolling through the results, we observe that the attribute
`wormbase_cds` should work as the IDs are formatted in the
`2L52.1a.1`-form.

Next, we convert the GeneID labels from uniprot to wormbase using
`"wormbase_cds"` as the attribute.

``` r

# here we use the phylomap "Caenorhabditis_elegans", see ?load_phylomap for where
# phylomaps are read from
Celegans.PhyloMap <- phylomapr::load_phylomap("Caenorhabditis_elegans")

Celegans.PhyloMap.wormbase <-
  phylomapr::convert_id(
    phylomap = Celegans.PhyloMap,
    mart = "ENSEMBL_MART_ENSEMBL",
    dataset = "celegans_gene_ensembl",
    attributes = c("wormbase_cds"),
    filters    = "uniprot_gn_id")
```

``` r
> Celegans.PhyloMap
# A tibble: 19,818 × 2
   Phylostratum GeneID                   
          <dbl> <chr>                    
 1            2 sp|A0A061ACU2|PIEZ1_CAEEL
 2            3 sp|A0A078BQN7|FKH3_CAEEL 
 3            1 sp|A0A078BQP2|GCY25_CAEEL
 4           10 sp|A0A0K3AUE4|SEA2_CAEEL 
 5            1 sp|A0A0K3AUJ9|PRDX_CAEEL 
 6            1 sp|A0A0K3AV08|MLK1_CAEEL 
 7            1 sp|A0A0K3AWM6|MOM5_CAEEL 
 8            3 sp|A0A0K3AXH1|ARID1_CAEEL
 9            1 sp|A0A131MBU3|IRG7_CAEEL 
10            1 sp|A0A131MCZ8|CNNM3_CAEEL
# ℹ 19,808 more rows
# ℹ Use `print(n = ...)` to see more rows
```

``` r
> Celegans.PhyloMap.wormbase
# A tibble: 16,319 × 2
   Phylostratum GeneID  
          <dbl> <chr>   
 1            2 2RSSE.1a
 2            2 2RSSE.1b
 3            2 2RSSE.1c
 4           14 3R5.1a  
 5           14 3R5.1b  
 6            1 4R79.1a 
 7            1 4R79.1b 
 8            1 AC3.10  
 9           11 AC3.1a  
10           11 AC3.1b  
# ℹ 16,309 more rows
# ℹ Use `print(n = ...)` to see more rows
```

[`convert_id()`](https://lotharukpongjs.github.io/phylomapr/reference/convert_id.md)
takes a `PhyloMap` and returns a `PhyloMap` (below, the output as
printed by earlier versions of `phylomapr`, where a phylomap was a data
frame). Tada! While the conversion issue between databases are
mitigated, there are still some aspects to be improved. For example, we
can see a drop in the number of genes in the phylomap. Furthermore, a
bit of fidgeting with `biomartr` is needed. However, this should still
be faster than running gene age inference from scratch!

## Solution 2

If the helper function
[`convert_id()`](https://lotharukpongjs.github.io/phylomapr/reference/convert_id.md)
in `phylomapr` doesn’t work out well, there are other solutions
involving fast and sensitive sequence alignment, though the sequences
must be downloaded. To achieve this,
`diamond_protein_to_protein_best_hits()` or
`diamond_protein_to_protein_best_reciprocal_hits()` in `rdiamond` (or
`diamond_best()` or `diamond_rec()` in `orthologr`) can be used. Here,
we show the example with
`rdiamond::diamond_protein_to_protein_best_hits()`.

### Setting up the example

To set up the example, we download the fasta sequences of each proteome
using [`biomartr`](https://docs.ropensci.org/biomartr/).

``` r

file_path.ENSEMBL <- biomartr::getProteome(
  db       = "ensembl",
  organism = "Caenorhabditis elegans",
  path     = file.path("_ensembl_downloads","proteomes") )

file_path.UNIPROT <- biomartr::getProteome(
  db       = "uniprot",
  organism = "Caenorhabditis elegans",
  path     = file.path("_uniprot_downloads","proteomes") )
```

#### Running solution for *C. elegans*

Now run we run `rdiamond::diamond_protein_to_protein_best_hits()` to
obtain the best hits

``` r

# obtain the best hit from ENSEMBL in the UNIPROT dataset
best_rec_hits <- rdiamond::diamond_protein_to_protein_best_hits(
  query = file_path.ENSEMBL,
  subject = file_path.UNIPROT,
  sensitivity_mode = "fast", # change to ultra-sensitive to increase time.
  cores = 8)

# select only subject and query
ENSEMBL_to_UNIPROT <- best_rec_hits %>% 
  dplyr::filter(perc_identity == 100) %>% # filter hits with percent identity 100% (assuming no misalignments have occured)
  dplyr::select(1,2) %>%
  dplyr::rename(ensembl = 1) %>%
  dplyr::rename(GeneID = 2)

# replace previous UNIPROT IDs with the new ENSEMBL IDs
Celegans.PhyloMap.UNIPROT <- phylomapr::as_myTAI(
  phylomapr::load_phylomap("Caenorhabditis_elegans"),
  drop_unassigned = FALSE
)

Celegans.PhyloMap.ENSEMBL <- Celegans.PhyloMap.UNIPROT %>%
  dplyr::left_join(ENSEMBL_to_UNIPROT) %>% # join the ENSEMBL IDs to UNIPROT PhyloMap 
  tidyr::drop_na() %>% # remove rows that do not have corresponding IDs
  dplyr::select(-GeneID) %>% # remove the previous UNIPROT IDs
  dplyr::rename(GeneID = ensembl) # rename the ensembl column as the GeneID
```

Tada! Previously, the phylomap had UNIPROT IDs, i.e.

``` r
> Celegans.PhyloMap.UNIPROT
# A tibble: 19,818 × 2
   Phylostratum GeneID                   
          <dbl> <chr>                    
 1            2 sp|A0A061ACU2|PIEZ1_CAEEL
 2            3 sp|A0A078BQN7|FKH3_CAEEL 
 3            1 sp|A0A078BQP2|GCY25_CAEEL
 4           10 sp|A0A0K3AUE4|SEA2_CAEEL 
 5            1 sp|A0A0K3AUJ9|PRDX_CAEEL 
 6            1 sp|A0A0K3AV08|MLK1_CAEEL 
 7            1 sp|A0A0K3AWM6|MOM5_CAEEL 
 8            3 sp|A0A0K3AXH1|ARID1_CAEEL
 9            1 sp|A0A131MBU3|IRG7_CAEEL 
10            1 sp|A0A131MCZ8|CNNM3_CAEEL
# ℹ 19,808 more rows
# ℹ Use `print(n = ...)` to see more rows
```

Now, we have ENSEMBL gene IDs.

``` r
> Celegans.PhyloMap.ENSEMBL
# A tibble: 26,425 × 2
   Phylostratum GeneID      
          <dbl> <chr>       
 1            2 C10C5.1g.1  
 2            2 C10C5.1i.1  
 3            2 C10C5.1k.1  
 4            2 C10C5.1l.1  
 5            1 Y105C5B.2a.1
 6           10 K10G6.3a.1  
 7           10 K10G6.3c.1  
 8           10 K10G6.3e.1  
 9           10 K10G6.3f.1  
10           10 K10G6.3g.1  
# ℹ 26,415 more rows
# ℹ Use `print(n = ...)` to see more rows
```

The main issue with solution 2 is the increased number of dependencies,
including the sequence aligner `DIAMOND`, though one can imagine that
other aligners could be used such as `MMSeqs2` or `BLAST`. The most
important thing here is that the corresponding IDs can be obtained and
that users cite the package/software that has been used.
