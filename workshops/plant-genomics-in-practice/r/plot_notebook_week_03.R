#!/usr/bin/env Rscript
# Companion for Week 03: plot the revised Python notebook's trimming_sensitivity.csv.
# This does not replace the original plot_week_03.R worked example.
# Usage: Rscript plot_notebook_week_03.R trimming_sensitivity.csv week_03_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply trimming_sensitivity.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("accession", "Q", "raw_pairs", "retained_pairs", "retained_percent"))
stopifnot(all(d$raw_pairs > 0), all(d$retained_pairs >= 0), all(d$retained_percent >= 0 & d$retained_percent <= 100))
p <- ggplot(d, aes(Q, retained_percent, colour=accession, group=accession)) + geom_line() + geom_point() + labs(x="Sliding-window quality threshold (Q)", y="Retained read pairs (%)", title="Paired-read retention across trimming thresholds") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
