#!/usr/bin/env Rscript
# Companion for Week 09: plot the revised Python notebook's heterozygosity.csv.
# This does not replace the original plot_week_09.R worked example.
# Usage: Rscript plot_notebook_week_09.R heterozygosity.csv week_09_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply heterozygosity.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("sample", "heterozygous", "called", "Hobs", "pop"))
stopifnot(all(d$called > 0), all(d$heterozygous >= 0), all(abs(d$Hobs - d$heterozygous/d$called) < 1e-8))
p <- ggplot(d, aes(pop, Hobs, colour=pop)) + geom_jitter(width=.12, height=0, alpha=.7) + labs(x="Population", y="Observed heterozygous genotypes / called sites", title="Observed heterozygosity at retained SNP calls") + theme_classic() + theme(legend.position="none")
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
