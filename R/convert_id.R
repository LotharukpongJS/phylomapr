#' @include phylomap.R
#' @include as_phylomap.R
NULL

#' @title Convert Gene IDs between databases
#' @description \emph{convert_id} takes a phylomap with gene IDs from one database
#'  and converts them gene IDs used in another database. This function wraps around the packages `biomartr`, `stringr` and `dplyr`.
#' @param phylomap a [PhyloMap], e.g. `load_phylomap("Homo_sapiens")`, whose
#' GeneIDs are to be converted. A data frame with the phylostratum rank in the
#' first column and the GeneID in the second column is also accepted.
#' @param mart a character string specifying the mart to be used. Users can
#' obtain available marts using `biomartr::getMarts()`.
#' @param dataset a character string specifying the dataset within the mart to be used, e.g. `dataset = "hsapiens_gene_ensembl"`.
#' @param attributes a character vector specifying the attributes that shall be used, e.g. `attributes = c("ensembl_gene_id", "ensembl_peptide_id")`.
#' @param filters a character vector specifying the filter (query key) for the BioMart query, `e.g. filter = "uniprot_gn_id"`.
#' @param split_uniprot_gene a Boolean value specifying whether the uniprot geneIDs (e.g. sp|A0A061ACU2|PIEZ1_CAEEL) should be split (via `stringr::str_split(x, "[|]"))[2])`)
#' @returns A [PhyloMap] if `phylomap` is a [PhyloMap] (with the same phylostratum
#' levels; `@info@id_type` is set from `attributes[1]` and `Representativeness`
#' is dropped), otherwise a data frame with the columns `Phylostratum` and `GeneID`.
#' @examples
#' \dontrun{
#' # the first 100 genes of the Homo_sapiens phylomap (see ?load_phylomap for
#' # where the phylomaps are read from)
#' phylomap_example <- load_phylomap("Homo_sapiens", dir = "data-raw/phylomaps")[1:100]
#'
#' # convert phylomap from uniprot to ensembl gene IDs.
#' converted_phylomap_example <- convert_id(
#'       phylomap = phylomap_example,
#'       mart = "ENSEMBL_MART_ENSEMBL",
#'       dataset = "hsapiens_gene_ensembl",
#'       filters = "uniprot_gn_id"
#' )
#'
#' # Previously
#' phylomap_example
#' # Converted
#' converted_phylomap_example
#' }
#'
#' @details
#' Gene IDs differ between databases used. Through `convert_id()`, users can obtain
#' the corresponding Gene IDs from a different database, e.g. ENSEMBL.
#'
#' Note: the lowest (oldest) phylostratum for each gene is chosen.
#'
#' @references
#'
#' Lotharukpong JS et al. (2023) (unpublished)
#'
#' Drost HG, Paszkowski J. Biomartr: genomic data retrieval with R. Bioinformatics (2017) 33(8): 1216-1217. doi:10.1093/bioinformatics/btw821.
#'
#' @export

convert_id <- function(
    phylomap = phylomap,
    mart = "ENSEMBL_MART_ENSEMBL",
    dataset = NULL,
    attributes = c("ensembl_gene_id", "ensembl_peptide_id"),
    filters = "uniprot_gn_id",
    split_uniprot_gene = TRUE
){

  if(S7::S7_inherits(phylomap, PhyloMap)){
    # convert on the integer ranks, then rebuild a PhyloMap with the same levels
    ranks <- data.frame(
      Phylostratum = as.integer(phylomap@data$Phylostratum),
      GeneID = phylomap@data$GeneID
    )
    converted <- convert_id(
      phylomap = ranks, mart = mart, dataset = dataset, attributes = attributes,
      filters = filters, split_uniprot_gene = split_uniprot_gene
    )
    info <- phylomap@info
    info@id_type <- switch(
      attributes[1],
      ensembl_gene_id = "ensembl_gene",
      ensembl_peptide_id = "ensembl_protein",
      "custom"
    )
    info@id <- paste0(info@id, "_", info@id_type)
    return(as_phylomap(converted, info, strata = levels(phylomap@data$Phylostratum)))
  }

  message("Starting Gene ID conversion...")
  if(is.null(phylomap))
    stop("Enter a phylomap, e.g. load_phylomap(\"Homo_sapiens\")", call. = FALSE)
  if(is.null(dataset))
    stop("Enter a dataset associated with the phylomap species, e.g. hsapiens_gene_ensembl", call. = FALSE)
  if(colnames(phylomap[1]) != "Phylostratum")
    stop("The first column in the phylomap must be named Phylostratum", call. = FALSE)
  if(colnames(phylomap[2]) != "GeneID")
    stop("The second column in the phylomap must be named GeneID", call. = FALSE)

  # Get a character vector containing all the gene names for input to biomartr::biomart(...)

  if(split_uniprot_gene){
    gene_input <-
      base::unlist(
        base::lapply(phylomap$GeneID, function(x)
          base::unlist(stringr::str_split(x, "[|]"))[2]))
  }else{
    gene_input <-
      base::unlist(phylomap$GeneID)
    # outside of the case of "uniprot_gn_id", the GeneIDs do not have two `|`.
    # so the above process is not needed.
  }

  # Map UniProtKB IDs to ENSEMBL gene ids
  # genes were retrieved using biomartr::getGenome()
  # marts were selected with biomartr::getMarts()
  # datasets were selected with biomartr::getDatasets()
  # attributes were selected with biomartr::getAttributes()
  # filters: specify what ID type was stored in the fasta file retrieved with biomartr::getGenome()

  result_BM <-
    biomartr::biomart(
      genes = gene_input,
      mart = mart,
      dataset = dataset,
      attributes = attributes,
      filters = filters
    )

  if(nrow(result_BM) == 0){
    stop("Something went wrong when trying to run biomartr::biomart(). \nThe search returned no results, please check your input data, particularly the IDs used for the biomartr::biomart() search.", call. = FALSE)
  }

  converted_phylomap <-
    dplyr::mutate(phylomap, !!filters := gene_input)

  # join phylomap with biomartr ENSEMBL ids
  converted_phylomap_joined <-
    dplyr::inner_join(converted_phylomap, result_BM, by = filters)

  # select the lowest (= oldest) Phylostratum value for each ensembl_gene_id
  Phylostratum <- NULL
  # https://www.r-bloggers.com/2019/08/no-visible-binding-for-global-variable/

  converted_phylomap_joined_filtered <-
    dplyr::group_by_at(converted_phylomap_joined,
                       dplyr::vars(attributes[1])) |>
    dplyr::summarise(Phylostratum = min(Phylostratum))

  names(converted_phylomap_joined_filtered)[1] <- "GeneID"

  # format map
  res_phylomap <- converted_phylomap_joined_filtered[c(2,1)]
  # remove NAs in GeneID
  res_phylomap <- res_phylomap[!is.na(res_phylomap[,2]),]
  # remove emptyp GeneID
  res_phylomap <- res_phylomap[res_phylomap[,2] != "",]

  return(res_phylomap)
}
