# Plot the top exploratory windows and their verified gene-overlap summary.
# Usage: Rscript plot_week_14.R week14_top100_windows_exploratory.tsv week14_gene_overlap_summary.tsv week14_top_windows.png week14_gene_overlap.png
args <- commandArgs(trailingOnly = TRUE) # Read ranked windows, overlap summary, and two image filenames.
if (length(args) != 4) stop("Supply top-window TSV, overlap-summary TSV, and two output PNG paths.") # Require both source tables.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
w <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import the saved Week 11 window ranking.
s <- read.delim(args[[2]], stringsAsFactors = FALSE) # Import the BEDTools overlap counts and assembly/method summary.
stopifnot(all(c("CHROM", "BIN_START", "BIN_END", "MEAN_FST") %in% names(w)), nrow(s)==1) # Confirm genomic coordinates, FST and one audit summary.
top <- head(w[order(w$MEAN_FST, decreasing=TRUE),], 10) # Select the ten rows used for the compact ranked display.
top$region <- paste0("Chr", top$CHROM, ":", top$BIN_START, "–", top$BIN_END) # Show chromosome and 1-based coordinate interval.
top$region <- factor(top$region, levels=rev(top$region)) # Place the highest-ranked window at the top.
p1 <- ggplot2::ggplot(top, ggplot2::aes(MEAN_FST, region)) + ggplot2::geom_col(fill="#537f9e") + ggplot2::labs(x="Mean FST per 10-kb window (unitless)", y="Chromosome and coordinates (bp)", title="Top-ranked exploratory windows") + ggplot2::theme_classic() # Rank regions for follow-up without adding significance labels.
ggplot2::ggsave(args[[3]], p1, width=8, height=5, dpi=180) # Save the ranking panel.
counts <- data.frame(category=c("Windows with gene overlap", "Windows without overlap", "Unique genes", "Window–gene pairs"), count=c(s$windows_overlapping_gene, s$windows_without_gene_overlap, s$unique_overlapping_genes, s$window_gene_overlaps)) # Keep unique genes distinct from repeated overlaps.
p2 <- ggplot2::ggplot(counts, ggplot2::aes(category, count, fill=category)) + ggplot2::geom_col() + ggplot2::labs(x=NULL, y="Count", title=paste0("TAIR10 overlap among ",s$top_windows," top windows")) + ggplot2::theme_classic() + ggplot2::theme(legend.position="none", axis.text.x=ggplot2::element_text(angle=25, hjust=1)) # Display overlap counts without implying biological causation.
ggplot2::ggsave(args[[4]], p2, width=8, height=5, dpi=180) # Save the annotation-coverage panel.
