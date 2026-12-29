# Plot the PLINK LD-pruned PCA points and their checked population assignments.
# Usage: Rscript plot_week_08.R week08_pca_points.tsv week08_pca.png
args <- commandArgs(trailingOnly = TRUE) # Read the PCA point table and output path.
if (length(args) != 2) stop("Supply PCA-points TSV and output PNG paths.") # Require explicit table and output.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import PLINK eigenvectors joined to the 40/40 population key.
stopifnot(all(c("sample", "PC1", "PC2", "population") %in% names(d))) # Confirm axes and sample groups.
p <- ggplot2::ggplot(d, ggplot2::aes(PC1, PC2, colour=population)) + ggplot2::geom_point(size=2.4, alpha=.85) + ggplot2::labs(x="PC1", y="PC2", colour="Population", title="LD-pruned population-genotype PCA") + ggplot2::theme_classic() # Display structure without interpreting it as selection.
ggplot2::ggsave(args[[2]], p, width=7, height=5, dpi=180) # Save the PCA figure.
