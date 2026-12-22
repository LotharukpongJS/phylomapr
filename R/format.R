#' @include phylomap.R
NULL

method(format, PhyloMap) <- function(x, ...) {
  i <- x@info
  lv <- levels(x@data$Phylostratum)
  c(
    sprintf("<PhyloMap> %s [%s]", i@species, i@id),
    sprintf("  %s genes in %d phylostrata, %s without phylostratum",
            format(x@n_genes, big.mark = ","), length(lv),
            format(x@n_unassigned, big.mark = ",")),
    if (length(lv)) sprintf("  oldest: %s | youngest: %s", lv[1], lv[length(lv)]),
    paste0(
      "  gene IDs: ", i@id_type,
      if (nzchar(tool_label(i))) paste0(" | ", tool_label(i))
    )
  )
}
