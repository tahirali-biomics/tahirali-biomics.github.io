#!/usr/bin/env Rscript
# Companion for Week 07: plot the revised Python notebook's joined_metadata.csv.
# This does not replace the original plot_week_07.R worked example.
# Usage: Rscript plot_notebook_week_07.R joined_metadata.csv week_07_notebook_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 2) stop("Supply joined_metadata.csv and an output PNG path")
if (!requireNamespace("ggplot2", quietly=TRUE)) stop("Install ggplot2 with install.packages('ggplot2')")
suppressPackageStartupMessages(library(ggplot2))
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d)==0) stop("The notebook CSV has no rows")
need <- function(columns) if (!all(columns %in% names(d))) stop("Missing required notebook columns: ", paste(setdiff(columns,names(d)),collapse=", "))
need(c("sample", "pop_key", "pop_climate", "lon", "lat"))
stopifnot(nrow(d)==80, !anyDuplicated(d$sample), all(d$pop_key == d$pop_climate))
p <- ggplot(d, aes(lon, lat, colour=pop_key)) + geom_point(size=2.2, alpha=.85) + labs(x="Longitude (degrees)", y="Latitude (degrees)", colour="Population", title="Locations of the 80 matched accessions") + theme_classic()
ggsave(args[[2]], p, width=8, height=5, dpi=180)
cat("Saved", args[[2]], "from", nrow(d), "actual notebook rows\n")
