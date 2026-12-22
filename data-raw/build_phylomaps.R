# NOTE (historical): this script built data-raw/phylomaps from sources that have
# since been removed from the repository (the local TSVs in data-raw/, data/ and
# the R/<Species>.R help files; the three Springer xlsx and seven Zenodo files
# can still be downloaded). The result was checked to be identical to those
# sources, and `index.tsv` has a `source` column with the origin of every map, so
# the script cannot be re-run as is. New maps: add `<id>.tsv.gz` + a row to
# `index.tsv`.
#
# Build the on-disk phylomap collection: data-raw/phylomaps/<id>.tsv.gz + index.tsv
#
# Each map is stored in the GenEra gene-age format, gzipped:
#   #gene <tab> phylostratum <tab> rank <tab> taxonomic_representativeness
# where `phylostratum` is the phylostratum NAME (e.g. "Metazoa") and `rank` the
# integer rank (1 = oldest). Genes without a rank (NA) carry a reason in the
# name column ("Possible contamination or HGT", "Absent from ... results").
# Sources that only provide ranks (Manley et al. 2023) have an empty name.
#
# The sources are those used by data-raw/DATASET.R. Local TSVs are read from
# data-raw/; the Springer xlsx files and Zenodo TSVs are looked for in
# `raw_dir` and downloaded there when missing (data preparation only; the
# package itself has no download functionality).
#
# Usage (from the package root):
#   Sys.setenv(PHYLOMAPR_RAW = "/some/scratch/dir")  # optional, default data-raw/
#   source("data-raw/build_phylomaps.R")

stopifnot(file.exists("DESCRIPTION"), dir.exists("data-raw"))

raw_dir <- Sys.getenv("PHYLOMAPR_RAW", unset = "data-raw")
out_dir <- file.path("data-raw", "phylomaps")
dir.create(raw_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(out_dir, showWarnings = FALSE)

# ---- 1. which source feeds which map (parsed from DATASET.R) -----------------
ds <- paste(readLines("data-raw/DATASET.R"), collapse = "\n")
pat <- paste0(
  "([A-Za-z0-9_.]+)\\.data\\s*<-\\s*(read_excel|readr::read_tsv)\\(\\s*",
  "\"([^\"]+)\"(?:\\s*,\\s*sheet\\s*=\\s*\"([^\"]+)\")?"
)
m <- regmatches(ds, gregexpr(pat, ds, perl = TRUE))[[1]]
src <- do.call(rbind, lapply(m, function(s) {
  g <- regmatches(s, regexec(pat, s, perl = TRUE))[[1]]
  data.frame(id = g[2], kind = g[3], file = basename(g[4]), sheet = g[5])
}))
# the three Springer supplements (local names as in DATASET.R) and the Zenodo
# (Manley et al. 2023) files
springer_url <- function(f) {
  esm <- c(
    "Barrera-Redondo_2023_Maps_fungus.xlsx"  = "13059_2023_2895_MOESM3_ESM.xlsx",
    "Barrera-Redondo_2023_Maps_animal.xlsx" = "13059_2023_2895_MOESM4_ESM.xlsx",
    "Barrera-Redondo_2023_Maps_plant.xlsx"  = "13059_2023_2895_MOESM5_ESM.xlsx"
  )
  paste0("https://static-content.springer.com/esm/art%3A10.1186%2Fs13059-023-02895-z/MediaObjects/",
         esm[[f]])
}
zenodo_url <- function(f) paste0("https://zenodo.org/records/7713976/files/", f, "?download=1")

fetch <- function(file, url) {
  dest <- file.path(raw_dir, file)
  if (!file.exists(file.path("data-raw", file)) && !file.exists(dest)) {
    old <- options(timeout = 600); on.exit(options(old))
    message("downloading source ", file)
    utils::download.file(url, dest, mode = "wb", quiet = TRUE)
  }
  if (file.exists(file.path("data-raw", file))) file.path("data-raw", file) else dest
}

# ---- 2. read a source into the standard 4-column layout ----------------------
std_cols <- c("gene", "phylostratum", "rank", "taxonomic_representativeness")

read_source <- function(kind, file, sheet) {
  if (kind == "read_excel") {
    x <- readxl::read_excel(
      fetch(file, springer_url(file)), sheet = sheet, col_types = "text")
  } else {
    path <- if (grepl("_phyloranks\\.tsv$", file)) fetch(file, zenodo_url(file)) else file.path("data-raw", file)
    x <- utils::read.delim(path, quote = "", comment.char = "", check.names = FALSE,
                           colClasses = "character")
    if (ncol(x) == 2L) {            # rank-only source (Rhizophagus irregularis): GeneID, PS
      x <- data.frame(gene = x[[1]], phylostratum = NA_character_, rank = x[[2]],
                      taxonomic_representativeness = NA_character_)
    }
  }
  x <- as.data.frame(x, stringsAsFactors = FALSE)
  stopifnot(ncol(x) == 4L)
  names(x) <- std_cols             # headers differ between sources; columns are positional
  # the xlsx sheets store missing values as the text "NA"
  x[] <- lapply(x, function(v) replace(v, v %in% c("NA", ""), NA))
  x$rank <- as.integer(x$rank)
  x$taxonomic_representativeness <- as.numeric(x$taxonomic_representativeness)
  x
}

write_gz <- function(x, path) {
  stopifnot(!any(grepl("[\t\n\r]", x$gene)))
  con <- gzfile(path, "w")
  on.exit(close(con))
  writeLines(paste0("#", paste(std_cols, collapse = "\t")), con)
  utils::write.table(x, con, sep = "\t", quote = FALSE, row.names = FALSE,
                     col.names = FALSE, na = "")
}

# ---- 3. metadata from the existing roxygen blocks (R/<Species>.R) ------------
# (only the per-dataset files, i.e. those documenting a `<id>.PhyloMap` object)
doc_files <- Filter(function(f) {
  l <- readLines(f, warn = FALSE)
  grepl("\\.PhyloMap\"$", tail(l[nzchar(l)], 1))
}, list.files("R", pattern = "\\.R$", full.names = TRUE))
meta <- do.call(rbind, lapply(doc_files, function(f) {
  l <- readLines(f, warn = FALSE)
  obj <- sub("\\.PhyloMap$", "", gsub("\"", "", tail(l[nzchar(l)], 1)))
  desc <- grep("Gene ages inferred", l, value = TRUE)
  mode <- grep("DIAMOND", l, value = TRUE)
  idline <- grep("GeneID\\}", l, value = TRUE)
  s <- which(l == "#' @source")
  cit <- sub("^#' ", "", l[s + 1]); url <- sub("^#' \\\\url\\{(.*)\\}$", "\\1", l[s + 2])
  data.frame(
    id = obj,
    species = sub("^(\\S+ \\S+).*", "\\1", sub("^#' Phylomap of ", "", l[1])),
    annotation = sub("\\.$", "", sub(".*GenEra\\)\\s+on ", "", paste(desc, collapse = " "))),
    aligner_mode = sub(".*using the `(.*) mode`.*", "\\1", mode),
    id_type = if (grepl("UniProt", idline)) "uniprot"
              else if (grepl("ENSEMBL", idline)) "ensembl_protein"
              else if (grepl("NCBI", idline)) "ncbi_protein"
              else if (grepl("JGI", idline)) "jgi"
              else if (grepl("WormBase", idline)) "wormbase"
              else "custom",
    citation = gsub("_", "", sub("\\s*\\\\*$", "", cit)),
    doi = if (grepl("^https://doi.org/", url)) sub("^https://doi.org/", "", url) else "",
    stringsAsFactors = FALSE
  )
}))
stopifnot(nrow(meta) == 72L, setequal(meta$id, src$id))

# The roxygen text is not reliable for the ID type (e.g. maps with JGI IDs are
# described as "UniProt"), so UniProt and JGI IDs are detected from the gene
# IDs themselves; ENSEMBL / NCBI / WormBase are taken from the text, anything
# else is "custom".
detect_id_type <- function(genes, claimed) {
  if (mean(grepl("^(sp|tr)\\|", genes)) > 0.9) return("uniprot")
  if (mean(grepl("^jgi\\|", genes)) > 0.9) return("jgi")
  if (claimed %in% c("ensembl_protein", "ncbi_protein", "wormbase")) return(claimed)
  "custom"
}

# NCBI taxid, only where the source itself gives it (xlsx sheet / file prefix)
src$taxid <- NA_integer_
i <- !is.na(src$sheet); src$taxid[i] <- as.integer(sub("_gene_ages$", "", src$sheet[i]))
i <- grepl("^[0-9]+_gene_ages\\.tsv$", src$file); src$taxid[i] <- as.integer(sub("_.*", "", src$file[i]))
i <- grepl("_phyloranks\\.tsv$", src$file); src$taxid[i] <- as.integer(sub(".*_([0-9]+)_phyloranks\\.tsv$", "\\1", src$file[i]))

# ---- 4. convert, check against the legacy .rda, write -----------------------
index <- vector("list", nrow(src))
for (k in seq_len(nrow(src))) {
  s <- src[k, ]
  x <- read_source(s$kind, s$file, s$sheet)

  # the new file must reproduce the map shipped in data/ exactly
  e <- new.env()
  load(file.path("data", paste0(s$id, ".PhyloMap.rda")), envir = e)
  old <- get(paste0(s$id, ".PhyloMap"), envir = e)
  stopifnot(
    identical(as.character(old$GeneID), x$gene),
    identical(as.integer(old$Phylostratum), x$rank)
  )

  f <- paste0(s$id, ".tsv.gz")
  write_gz(x, file.path(out_dir, f))
  meta$id_type[meta$id == s$id] <- detect_id_type(x$gene, meta$id_type[meta$id == s$id])
  p <- file.path(out_dir, f)
  index[[k]] <- cbind(
    meta[meta$id == s$id, ],
    taxid = s$taxid, n_genes = nrow(x), file = f,
    md5 = unname(tools::md5sum(p)), size_kb = round(file.size(p) / 1024, 1)
  )
  message(sprintf("[%2d/%d] %-45s %7d genes", k, nrow(src), s$id, nrow(x)))
}
index <- do.call(rbind, index)
index <- index[order(index$id), c("id", "species", "taxid", "id_type", "annotation",
  "aligner_mode", "n_genes", "file", "md5", "size_kb", "citation", "doi")]
utils::write.table(index, file.path(out_dir, "index.tsv"), sep = "\t", quote = FALSE,
                   row.names = FALSE, na = "")

# ---- 5. a tiny map bundled with the package for examples and tests ----------
dir.create("inst/extdata/phylomaps", recursive = TRUE, showWarnings = FALSE)
ex <- "Borreliella_burgdorferi"
file.copy(file.path(out_dir, paste0(ex, ".tsv.gz")), "inst/extdata/phylomaps", overwrite = TRUE)
utils::write.table(index[index$id == ex, ], "inst/extdata/phylomaps/index.tsv", sep = "\t",
                   quote = FALSE, row.names = FALSE, na = "")
message("done: ", nrow(index), " phylomaps in ", out_dir)
