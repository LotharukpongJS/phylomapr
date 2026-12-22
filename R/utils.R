# Miscellaneous internal helpers.

# Gene ID conventions a phylomap can use; used to validate `PhyloMapInfo@id_type`.
phylomap_id_types <- c(
  "uniprot", "ensembl_protein", "ensembl_gene", "ncbi_protein", "jgi",
  "wormbase", "flybase", "custom", "unknown"
)

`%||%` <- function(a, b) if (is.null(a)) b else a

# Where phylomaps are looked up: `dir` argument, then the option
# `phylomapr.dir`, then the small collection bundled with the package.
phylomap_dir <- function(dir = NULL) {
  from <- if (!is.null(dir)) {
    "the `dir` argument"
  } else if (!is.null(getOption("phylomapr.dir"))) {
    "the option `phylomapr.dir`"
  } else {
    "the folder bundled with phylomapr"
  }
  dir <- dir %||% getOption("phylomapr.dir") %||%
    system.file("extdata", "phylomaps", package = "phylomapr")
  if (!nzchar(dir) || !dir.exists(dir)) {
    stop(
      "Phylomap directory not found: '", dir, "' (set by ", from, ").\n",
      "Point phylomapr to the folder that holds the phylomaps (`index.tsv` and the\n",
      "`<id>.tsv.gz` files), i.e. `data-raw/phylomaps` in the phylomapr repository:\n",
      "  - for one call:       load_phylomap(\"Homo_sapiens\", dir = \"~/phylomapr/data-raw/phylomaps\")\n",
      "  - for this session:   options(phylomapr.dir = \"~/phylomapr/data-raw/phylomaps\")\n",
      "  - for every session:  put that options() line in your .Rprofile\n",
      "                        (usethis::edit_r_profile() opens it).\n",
      "Replace `~/phylomapr` by where you cloned or downloaded the repository.",
      call. = FALSE
    )
  }
  dir
}

# "GenEra + DIAMOND (sensitive)": tool, aligner and aligner mode of a
# PhyloMapInfo. Parts that are empty or NA are left out; "" if none is known.
tool_label <- function(info) {
  has <- function(x) length(x) == 1L && !is.na(x) && nzchar(x)
  tools <- c(info@tool, info@aligner)
  label <- paste(tools[vapply(tools, has, logical(1))], collapse = " + ")
  if (has(info@aligner_mode)) {
    label <- trimws(paste0(label, " (", info@aligner_mode, ")"))
  }
  label
}
