# Compare window-level Tajima's D while retaining the SNP-panel ascertainment context.
# Usage: Rscript plot_week_10.R week10_tajimasD_windows.tsv week10_tajimasD.png
args <- commandArgs(trailingOnly = TRUE) # Read the saved window table and output path.
if (length(args) != 2) stop("Supply Tajima-D windows TSV and output PNG paths.") # Require both files.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import VCFtools window estimates for each population.
stopifnot(all(c("population", "TajimaD") %in% names(d))) # Verify population and statistic fields.
p <- ggplot2::ggplot(d, ggplot2::aes(population, TajimaD, fill=population)) + ggplot2::geom_violin(trim=TRUE, alpha=.55) + ggplot2::geom_boxplot(width=.15, outlier.size=.5) + ggplot2::labs(x="Population", y="Tajima's D (unitless; 10-kb windows)", title="Windowed Tajima's D in the retained SNP panel") + ggplot2::theme_classic() + ggplot2::theme(legend.position="none") # Compare distributions without assigning selection as their cause.
ggplot2::ggsave(args[[2]], p, width=7, height=5, dpi=180) # Save the distribution plot.
