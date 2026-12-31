#!/usr/bin/env Rscript
# Companion for Week 11: plot the revised Python notebook's estimator_example.csv.
# This does not replace the original plot_week_11.R worked example.
# Usage: Rscript plot_notebook_week_11.R estimator_example.csv week_11_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply estimator_example.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("FST", "WEIR_AND_COCKERHAM_FST", "CHROM", "POS"))
valid <- d[is.finite(d$FST) & is.finite(d$WEIR_AND_COCKERHAM_FST), , drop=FALSE]
stopifnot(nrow(valid)>0)
p <- ggplot(valid, aes(WEIR_AND_COCKERHAM_FST, FST)) + geom_point(alpha=.13, size=.5) + geom_abline(slope=1, intercept=0, linetype="dashed") + labs(x="Weir–Cockerham SNP FST", y="Stacks AMOVA SNP FST", title="Different estimators at matched SNPs") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
