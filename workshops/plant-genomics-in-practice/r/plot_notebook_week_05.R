#!/usr/bin/env Rscript
# Companion for Week 05: plot the revised Python notebook's genotype_support.csv.
# This does not replace the original plot_week_05.R worked example.
# Usage: Rscript plot_notebook_week_05.R genotype_support.csv week_05_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply genotype_support.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("CHROM", "POS", "sample", "GT", "DP", "alternate_fraction"))
site <- d[d$CHROM == d$CHROM[1] & d$POS == d$POS[1], , drop=FALSE]
stopifnot(nrow(site)==4, all(is.finite(site$alternate_fraction)), all(site$alternate_fraction >= 0 & site$alternate_fraction <= 1))
p <- ggplot(site, aes(sample, alternate_fraction, size=DP)) + geom_point(colour="#2676B8") + geom_text(aes(label=GT), nudge_y=.08, size=3, show.legend=FALSE) + coord_cartesian(ylim=c(0,1.12)) + labs(x="Accession", y="Alternate-allele read fraction", title=paste("First regional variant:", site$CHROM[1], site$POS[1])) + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
