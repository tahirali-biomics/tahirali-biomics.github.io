#!/usr/bin/env Rscript
# Companion for Week 12: plot the revised Python notebook's matched_windows.csv.
# This does not replace the original plot_week_12.R worked example.
# Usage: Rscript plot_notebook_week_12.R matched_windows.csv week_12_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply matched_windows.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("CHROM", "candidate_start", "control_start", "candidate_FST", "control_FST", "difference"))
stopifnot(all(abs(d$difference-(d$candidate_FST-d$control_FST)) < 1e-8))
long <- rbind(data.frame(pair=seq_len(nrow(d)), class="Candidate", FST=d$candidate_FST), data.frame(pair=seq_len(nrow(d)), class="Matched background", FST=d$control_FST))
p <- ggplot(long, aes(class, FST, group=pair)) + geom_line(alpha=.12, colour="grey45") + geom_boxplot(aes(fill=class, group=class), width=.5, outlier.size=.35, alpha=.75) + labs(x=NULL, y="Mean window SNP AMOVA FST (unitless)", title="Candidate windows and matched background") + theme_classic() + theme(legend.position="none")
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
