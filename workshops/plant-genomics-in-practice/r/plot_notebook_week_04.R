#!/usr/bin/env Rscript
# Companion for Week 04: plot the revised Python notebook's mapping_summary.csv.
# This does not replace the original plot_week_04.R worked example.
# Usage: Rscript plot_notebook_week_04.R mapping_summary.csv week_04_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply mapping_summary.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("accession", "kind", "primary_reads", "mapped_reads", "mapped_percent"))
stopifnot(all(d$primary_reads >= 0), all(d$mapped_reads >= 0), all(d$mapped_percent >= 0 & d$mapped_percent <= 100))
p <- ggplot(d, aes(kind, mapped_percent, colour=kind)) + geom_point(size=3) + facet_wrap(~accession) + labs(x="Read track", y="Mapped primary reads (%)", title="Raw and trimmed regional-read mapping") + theme_classic() + theme(legend.position="none")
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
