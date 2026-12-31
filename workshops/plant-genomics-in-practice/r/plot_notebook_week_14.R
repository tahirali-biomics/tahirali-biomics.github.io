#!/usr/bin/env Rscript
# Companion for Week 14: plot the revised Python notebook's gene_scores.csv.
# This does not replace the original plot_week_14.R worked example.
# Usage: Rscript plot_notebook_week_14.R gene_scores.csv week_14_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply gene_scores.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("gene_id", "n_fst_snps", "max_FST", "mean_FST"))
valid <- d[is.finite(d$max_FST) & is.finite(d$mean_FST), , drop=FALSE]
stopifnot(nrow(valid)>0)
p <- ggplot(valid, aes(mean_FST, max_FST)) + geom_point(alpha=.2, size=.7, colour="#2676B8") + geom_abline(slope=1, intercept=0, linetype="dashed") + labs(x="Mean SNP AMOVA FST per gene", y="Maximum SNP AMOVA FST per gene", title="Gene scoring: mean versus maximum") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
