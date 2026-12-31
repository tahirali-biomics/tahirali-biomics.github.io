#!/usr/bin/env Rscript
# Companion for Week 02: plot the revised Python notebook's per_base_quality.csv.
# This does not replace the original plot_week_02.R worked example.
# Usage: Rscript plot_notebook_week_02.R per_base_quality.csv week_02_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply per_base_quality.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("position", "Mean", "file", "mate"))
stopifnot(is.numeric(d$Mean), is.numeric(d$position))
p <- ggplot(d, aes(position, Mean, colour=file, linetype=mate, group=interaction(file,mate))) + geom_line() + geom_hline(yintercept=20, linetype="dotted") + labs(x="Read position (base)", y="Mean Phred quality score (Q)", title="FastQC raw-read quality profiles") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
