# Plot synthetic null calibration and known-effect checks, not Arabidopsis inference.
# Usage: Rscript plot_week_13.R week13_circular_shift_simulation_validation.tsv week13_synthetic_check.png
args <- commandArgs(trailingOnly = TRUE) # Read the simulation summary and requested output image.
if (length(args) != 2) stop("Supply simulation TSV and output PNG paths.") # Require both files.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import synthetic calibration summaries with their replicate design.
stopifnot(all(c("scenario", "one_sided_p_or_summary", "seed", "valid_replicates") %in% names(d))) # Require labels, statistic, seed and replicate count.
p <- ggplot2::ggplot(d, ggplot2::aes(scenario, one_sided_p_or_summary, fill=scenario)) + ggplot2::geom_col() + ggplot2::geom_hline(yintercept=.05, linetype="dashed") + ggplot2::labs(x="Synthetic scenario", y="Summary or one-sided empirical P", title="Synthetic circular-shift method checks") + ggplot2::theme_classic() + ggplot2::theme(legend.position="none") # Keep synthetic calibration distinct from the real-data contrast.
ggplot2::ggsave(args[[2]], p, width=8, height=5, dpi=180) # Save the method-validation figure.
