# Replot the FastQC per-base mean Phred scores from this week's verified report output.
# Usage: Rscript plot_week_02.R week02_fastqc_quality.tsv week02_fastqc_quality.png
args <- commandArgs(trailingOnly = TRUE) # Read explicit input and output filenames.
if (length(args) != 2) stop("Supply quality TSV and output PNG paths.") # Stop early if a file was not named.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check the plotting package.
d <- read.delim(args[[1]], check.names = FALSE) # Import the long table exported from each FastQC archive.
stopifnot(all(c("fastq_report", "mate", "position", "mean_phred") %in% names(d))) # Require report, mate, base and score fields.
p <- ggplot2::ggplot(d, ggplot2::aes(position, mean_phred, colour = fastq_report, linetype = mate, group = interaction(fastq_report, mate))) + ggplot2::geom_line() + ggplot2::geom_hline(yintercept = 20, linetype = "dotted") + ggplot2::labs(x = "Read position (base)", y = "Mean Phred quality score (Q)", colour = "FASTQ", linetype = "Mate", title = "FastQC raw-read quality profiles") + ggplot2::theme_classic() # Show sample-specific quality and distinguish R1/R2.
ggplot2::ggsave(args[[2]], p, width = 10, height = 6, dpi = 180) # Save the plot without changing quality values.
