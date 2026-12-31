#!/usr/bin/env Rscript
# Companion for Week 06: plot the revised Python notebook's filter_sensitivity.csv.
# This does not replace the original plot_week_06.R worked example.
# Usage: Rscript plot_notebook_week_06.R filter_sensitivity.csv week_06_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply filter_sensitivity.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("missing_limit", "QUAL_min", "retained", "percent"))
stopifnot(all(d$retained >= 0), all(d$percent >= 0 & d$percent <= 100))
p <- ggplot(d, aes(factor(QUAL_min), factor(missing_limit), fill=percent)) + geom_tile() + geom_text(aes(label=sprintf("%.1f",percent)), size=3) + scale_fill_viridis_c(limits=c(0,100)) + labs(x="Minimum site QUAL", y="Maximum missing fraction", fill="Retained (%)", title="Population-VCF filter sensitivity") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
