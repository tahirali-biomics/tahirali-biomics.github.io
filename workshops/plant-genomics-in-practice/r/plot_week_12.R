# Display matched candidate and background window FST values for the primary hypothesis.
# Usage: Rscript plot_week_12.R week12_matching_pairs.tsv week12_matched_fst.png
args <- commandArgs(trailingOnly = TRUE) # Read the matched-pair table and image path.
if (length(args) != 2) stop("Supply matching-pairs TSV and output PNG paths.") # Require both files.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import the actual matched candidate/background pairs.
stopifnot(all(c("candidate_MEAN_FST", "background_MEAN_FST", "candidate_key") %in% names(d))) # Confirm both estimates and pair key.
l <- rbind(data.frame(pair=d$candidate_key, class="Candidate", FST=d$candidate_MEAN_FST), data.frame(pair=d$candidate_key, class="Matched background", FST=d$background_MEAN_FST)) # Preserve within-pair linkage while reshaping.
p <- ggplot2::ggplot(l, ggplot2::aes(class, FST, group=pair)) + ggplot2::geom_line(alpha=.12, colour="grey45") + ggplot2::geom_boxplot(ggplot2::aes(fill=class), width=.5, outlier.size=.35, alpha=.75) + ggplot2::labs(x=NULL, y="Mean window FST (unitless; 10-kb windows)", title="Prespecified defence windows and matched background") + ggplot2::theme_classic() + ggplot2::theme(legend.position="none") # Show descriptive paired distributions; do not attach an unvalidated p-value.
ggplot2::ggsave(args[[2]], p, width=7, height=5, dpi=180) # Save the primary descriptive contrast.
