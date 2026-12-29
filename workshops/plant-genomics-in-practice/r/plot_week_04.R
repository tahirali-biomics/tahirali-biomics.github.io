# Compare raw and quality-trimmed paired mapping from Week 4's saved result table.
# Usage: Rscript plot_week_04.R mapping_comparison.tsv week04_mapping_comparison.png
args <- commandArgs(trailingOnly = TRUE) # Accept the notebook output table and image path.
if (length(args) != 2) stop("Supply mapping-comparison TSV and output PNG paths.") # Require both files explicitly.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.delim(args[[1]]) # Import per-accession raw and trimmed mapping summaries.
stopifnot(all(c("accession", "track", "mapped_MAPQ20_percent", "mean_depth_BQ20_MAPQ20") %in% names(d))) # Confirm mapped-read and depth measures.
l <- rbind(data.frame(accession=d$accession, track=d$track, measure="Mapped reads (%)", value=d$mapped_MAPQ20_percent), data.frame(accession=d$accession, track=d$track, measure="Mean depth (reads)", value=d$mean_depth_BQ20_MAPQ20)) # Put unlike measures in a panel-ready long table.
p <- ggplot2::ggplot(l, ggplot2::aes(track, value, colour=track)) + ggplot2::geom_point(size=2.5) + ggplot2::facet_grid(measure ~ accession, scales="free_y") + ggplot2::labs(x=NULL, y="Observed value", colour="Read track", title="Raw versus quality-trimmed paired reads") + ggplot2::theme_classic() # Keep the four accessions separate because they have different read yields.
ggplot2::ggsave(args[[2]], p, width=9, height=5, dpi=180) # Save a plot of the verified mapping summary.
