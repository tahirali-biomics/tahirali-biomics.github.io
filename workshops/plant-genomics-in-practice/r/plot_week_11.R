# Replot genome-wide windowed FST and the matched-site estimator comparison.
# Usage: Rscript plot_week_11.R week11_10kb.windowed.weir.fst week11_stacks_vcftools_matched_sites.tsv week11_window_fst.png week11_estimators.png
args <- commandArgs(trailingOnly = TRUE) # Read window table, matched SNP table, and two output image paths.
if (length(args) != 4) stop("Supply windowed-FST TSV, matched-site TSV, and two output PNG paths.") # Require both exact result tables.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
w <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import 10-kb VCFtools Weir-Cockerham FST values.
d <- read.delim(args[[2]], stringsAsFactors = FALSE) # Import the exact chromosome-position matches with finite values from both tools.
stopifnot("MEAN_FST" %in% names(w), all(c("STACKS_AMOVA_FST", "VCFTOOLS_WC_FST") %in% names(d))) # Verify the window and site estimator fields.
p1 <- ggplot2::ggplot(w, ggplot2::aes(MEAN_FST)) + ggplot2::geom_histogram(bins=40, fill="#537f9e", colour="white") + ggplot2::labs(x="Mean Weir–Cockerham FST per 10-kb window (unitless)", y="Windows (count)", title="Genome-wide windowed differentiation") + ggplot2::theme_classic() # Summarize the observed window distribution.
ggplot2::ggsave(args[[3]], p1, width=7, height=5, dpi=180) # Save the supporting genome-wide FST context.
p2 <- ggplot2::ggplot(d, ggplot2::aes(VCFTOOLS_WC_FST, STACKS_AMOVA_FST)) + ggplot2::geom_point(alpha=.15, size=.5) + ggplot2::geom_abline(slope=1, intercept=0, linetype="dashed") + ggplot2::labs(x="VCFtools Weir–Cockerham FST", y="STACKS AMOVA FST", title="Different estimators at matched SNPs") + ggplot2::theme_classic() # Compare estimates without treating distinct estimators as interchangeable.
ggplot2::ggsave(args[[4]], p2, width=7, height=5, dpi=180) # Save the estimator concordance plot.
