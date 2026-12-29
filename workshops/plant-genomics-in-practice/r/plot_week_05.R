# Display genotype and read support for the verified four-sample regional VCF record.
# Usage: Rscript plot_week_05.R week05_gt_dp_ad_example.tsv week05_read_support.png
args <- commandArgs(trailingOnly = TRUE) # Read input and output paths from the command line.
if (length(args) != 2) stop("Supply GT/DP/AD TSV and output PNG paths.") # Require the notebook's record table.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import the regional record's GT, DP and AD fields.
stopifnot(all(c("sample", "GT", "DP", "AD") %in% names(d))) # Verify genotype and read-depth columns.
ad <- do.call(rbind, strsplit(d$AD, ",", fixed=TRUE)) # Split REF,ALT read counts into two numeric columns.
d$REF_reads <- as.numeric(ad[,1]); d$ALT_reads <- as.numeric(ad[,2]) # Convert allele depths for plotting.
l <- rbind(data.frame(sample=d$sample, allele="REF", reads=d$REF_reads), data.frame(sample=d$sample, allele="ALT", reads=d$ALT_reads)) # Reshape counts while preserving sample and allele identity.
p <- ggplot2::ggplot(l, ggplot2::aes(sample, reads, fill=allele)) + ggplot2::geom_col() + ggplot2::labs(x="Accession", y="Read depth (reads)", fill="Allele", title="Read support at one regional variant") + ggplot2::theme_classic() # Show read support; GT remains available in the table for interpretation.
ggplot2::ggsave(args[[2]], p, width=7, height=5, dpi=180) # Save the labelled read-support plot.
