#!/usr/bin/env Rscript
# Companion for Week 10: plot the revised Python notebook's five_window_statistics.csv.
# This does not replace the original plot_week_10.R worked example.
# Usage: Rscript plot_notebook_week_10.R five_window_statistics.csv week_10_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply five_window_statistics.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("CHROM", "start", "ESP_D", "SWE_D"))
long <- rbind(data.frame(population="ESP", TajimaD=d$ESP_D), data.frame(population="SWE", TajimaD=d$SWE_D))
long <- long[is.finite(long$TajimaD), , drop=FALSE]
stopifnot(nrow(long)>0)
p <- ggplot(long, aes(population, TajimaD, fill=population)) + geom_violin(trim=TRUE, alpha=.55) + geom_boxplot(width=.15, outlier.size=.5) + labs(x="Population", y="Tajima's D (unitless; 10-kb windows)", title="Windowed Tajima's D in the retained SNP panel") + theme_classic() + theme(legend.position="none")
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
