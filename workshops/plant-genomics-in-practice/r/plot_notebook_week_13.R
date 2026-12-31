#!/usr/bin/env Rscript
# Companion for Week 13: plot the revised Python notebook's conditional_rotation_reference.csv.
# This does not replace the original plot_week_13.R worked example.
# Usage: Rscript plot_notebook_week_13.R conditional_rotation_reference.csv week_13_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply conditional_rotation_reference.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("difference", "finite_candidates"))
valid <- d[is.finite(d$difference), , drop=FALSE]
stopifnot(nrow(valid)>0, all(valid$finite_candidates >= 0))
p <- ggplot(valid, aes(difference)) + geom_histogram(bins=35, fill="#789bb9", colour="white") + geom_vline(xintercept=0, linetype="dashed") + labs(x="Rotated candidate − background FST", y="Rotations (count)", title="Conditional circular-rotation reference") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
