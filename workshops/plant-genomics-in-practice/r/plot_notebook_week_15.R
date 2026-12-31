#!/usr/bin/env Rscript
# Companion for Week 15: plot the revised Python notebook's gene_scores.csv.
# This does not replace the original plot_week_15.R worked example.
# Usage: Rscript plot_notebook_week_15.R gene_scores.csv week_15_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply gene_scores.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("gene_id", "n_fst_snps", "max_FST"))
valid <- d[is.finite(d$max_FST) & d$n_fst_snps > 0, , drop=FALSE]
stopifnot(nrow(valid)>0)
p <- ggplot(valid, aes(n_fst_snps, max_FST)) + geom_point(alpha=.15, size=.7, colour="#2676B8") + scale_x_log10() + labs(x="Tested SNPs per gene (log scale)", y="Maximum SNP AMOVA FST per gene", title="SNP support in the GO gene ranking") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
