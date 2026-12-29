# Show how many population-VCF records remain after the site QUAL threshold.
# Usage: Rscript plot_week_06.R week06_filter_summary.tsv week06_filter_counts.png
args <- commandArgs(trailingOnly = TRUE) # Read the notebook summary and output image paths.
if (length(args) != 2) stop("Supply filter-summary TSV and output PNG paths.") # Require both inputs.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import counts from the independent 80-accession population VCF.
stopifnot(all(c("dataset", "input_records", "retained_records") %in% names(d))) # Confirm the record-count fields.
l <- rbind(data.frame(stage="Before filter", records=d$input_records), data.frame(stage="After site QUAL ≥30", records=d$retained_records)) # Compare input and retained record counts.
p <- ggplot2::ggplot(l, ggplot2::aes(stage, records, fill=stage)) + ggplot2::geom_col() + ggplot2::labs(x=NULL, y="Variant records (records)", title="Population-VCF site-quality filter") + ggplot2::theme_classic() + ggplot2::theme(legend.position="none") # Report records, not genotype-level missingness.
ggplot2::ggsave(args[[2]], p, width=7, height=5, dpi=180) # Save the filter comparison.
