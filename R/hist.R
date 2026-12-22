#' @include phylomap.R
NULL

#' Histogram of the gene ages of a phylomap
#'
#' `hist()` of a [PhyloMap] plots the number of genes in each phylostratum, from
#' the oldest (rank 1, left) to the youngest. There is one bar per phylostratum
#' (also for phylostrata without genes), so the bar heights are the `n_genes`
#' of [summary()][summary.PhyloMap]. Genes without a phylostratum are not
#' plotted (see `x@n_unassigned`). The tool, aligner and aligner mode the
#' phylomap was made with, if known, are written under the title.
#'
#' @param x A [PhyloMap].
#' @param ... Further arguments passed to [graphics::plot.histogram()], e.g.
#'   `col`, `border`, `main`, `xlab`, `ylab`, `ylim`.
#' @param labels What to write below the bars: the phylostratum names
#'   (`"name"`, the default) or their ranks (`"rank"`).
#' @param plot If `FALSE`, only compute the histogram.
#' @returns An object of class `"histogram"` (see [graphics::hist()]), invisibly
#'   if `plot = TRUE`. Its `counts` are the number of genes per phylostratum.
#' @examples
#' pm <- load_phylomap("Borreliella_burgdorferi")
#' hist(pm)
#' hist(pm, labels = "rank", col = "steelblue", main = "Gene ages")
#'
#' # the counts without plotting
#' hist(pm, plot = FALSE)$counts
#' @name hist.PhyloMap
#' @aliases hist,PhyloMap-method
#' @importFrom graphics hist
NULL

method(hist, PhyloMap) <- function(x, ..., labels = c("name", "rank"), plot = TRUE) {
  labels <- match.arg(labels)
  f <- x@data$Phylostratum
  k <- nlevels(f)
  if (k == 0L || all(is.na(f))) {
    stop("No gene of the phylomap has a phylostratum.", call. = FALSE)
  }
  # one bin per phylostratum: breaks at 0.5, 1.5, ..., k + 0.5
  h <- graphics::hist(as.integer(f), breaks = seq_len(k + 1L) - 0.5, plot = FALSE)
  h$xname <- "Phylostratum"
  if (!plot) {
    return(h)
  }

  tick_labels <- if (labels == "name") levels(f) else seq_len(k)
  args <- utils::modifyList(
    list(main = x@species, xlab = "", ylab = "Number of genes", axes = FALSE),
    list(...)
  )
  # room below the plot for the (rotated) phylostratum names
  bottom <- if (labels == "name") min(max(nchar(tick_labels)) * 0.4 + 1.5, 14) else 4
  old <- graphics::par(mar = c(bottom, 5.5, 4, 1), mgp = c(3.8, 1, 0))
  on.exit(graphics::par(old), add = TRUE)

  do.call(graphics::plot, c(list(h), args))
  graphics::axis(1, at = seq_len(k), labels = tick_labels, las = if (labels == "name") 2 else 1,
                 cex.axis = if (k > 20) 0.7 else 0.9)
  graphics::axis(2, las = 1)
  label <- tool_label(x@info)
  if (nzchar(label)) {
    graphics::mtext(label, side = 3, line = 0.3)
  }
  invisible(h)
}
