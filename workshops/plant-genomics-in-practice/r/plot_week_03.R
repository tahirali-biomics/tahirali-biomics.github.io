# Compare paired-read retention after documented quality-only trimming.
# Usage: Rscript plot_week_03.R week03_retention.tsv week03_retention.png
args <- commandArgs(trailingOnly = TRUE) # Read the notebook's retention table and requested output path.
if (length(args) != 2) stop("Supply retention TSV and output PNG paths.") # Require explicit paths.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.delim(args[[1]]) # Import observed paired and all-read retention percentages.
stopifnot(all(c("sample", "paired_pair_retention_percent", "all_read_retention_percent") %in% names(d))) # Verify the exact denominators are represented.
l <- rbind(data.frame(sample=d$sample, retention=d$paired_pair_retention_percent, type="Paired pairs"), data.frame(sample=d$sample, retention=d$all_read_retention_percent, type="All read records")) # Reshape both retention definitions without combining their denominators.
p <- ggplot2::ggplot(l, ggplot2::aes(sample, retention, fill=type)) + ggplot2::geom_col(position="dodge") + ggplot2::coord_cartesian(ylim=c(0,100)) + ggplot2::labs(x="Sample", y="Retained input (%)", fill="Record definition", title="Quality-only trimming retention") + ggplot2::theme_classic() # Compare the documented Q20/minimum-length settings across samples.
ggplot2::ggsave(args[[2]], p, width=8, height=5, dpi=180) # Save the retention comparison.
