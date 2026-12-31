#!/usr/bin/env Rscript
# Companion for Week 16: plot the revised Python notebook's current_primary_contrast.csv.
# This does not replace the original plot_week_16.R worked example.
# Usage: Rscript plot_notebook_week_16.R current_primary_contrast.csv week_16_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply current_primary_contrast.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("class", "count", "mean", "median"))
stopifnot(all(d$count > 0), all(is.finite(d$mean)), all(is.finite(d$median)))
p <- ggplot(d, aes(class, mean, fill=class)) + geom_col() + geom_text(aes(label=sprintf("%.4f",mean)), vjust=-.3) + labs(x=NULL, y="Mean window SNP AMOVA FST (unitless)", title="Current primary candidate–background contrast") + theme_classic() + theme(legend.position="none")
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
