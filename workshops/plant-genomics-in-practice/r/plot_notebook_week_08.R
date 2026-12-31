#!/usr/bin/env Rscript
# Companion for Week 08: plot the revised Python notebook's pca_ld_pruned.csv.
# This does not replace the original plot_week_08.R worked example.
# Usage: Rscript plot_notebook_week_08.R pca_ld_pruned.csv week_08_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply pca_ld_pruned.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("sample", "PC1", "PC2", "pop"))
stopifnot(!anyDuplicated(d$sample), all(is.finite(d$PC1)), all(is.finite(d$PC2)))
p <- ggplot(d, aes(PC1, PC2, colour=pop)) + geom_point(size=2.4, alpha=.85) + labs(x="PC1", y="PC2", colour="Population", title="LD-pruned population-genotype PCA") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
