# Replot the distinct Fisher and full-ranking KS GO result tables from Week 15.
# Usage: Rscript plot_week_15.R week15_go_bp_terms.tsv week15_go_ks_terms.tsv week15_fisher.png week15_ks.png
args <- commandArgs(trailingOnly = TRUE) # Read the two complete test tables and two output paths.
if (length(args) != 4) stop("Supply Fisher TSV, KS TSV, Fisher PNG path, and KS PNG path.") # Keep each test's result table separate.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
f <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import the top-5-percent foreground Fisher results.
k <- read.delim(args[[2]], stringsAsFactors = FALSE) # Import the full-ranked-list KS results.
stopifnot(all(c("term", "fisher_elim_p", "BH_q", "enrichment_ratio", "selected_gene_count") %in% names(f)), all(c("term", "ks_p", "BH_q", "annotated_gene_count") %in% names(k))) # Verify test-specific values and denominators.
f <- head(f[order(f$fisher_elim_p),], 10) # Select ten nominal Fisher leads for display, not a significance threshold.
f$label <- factor(f$term, levels=rev(f$term)) # Order terms for readable y-axis labels.
pf <- ggplot2::ggplot(f, ggplot2::aes(enrichment_ratio, label, colour=BH_q < .05, size=selected_gene_count)) + ggplot2::geom_point() + ggplot2::labs(x="Observed / expected foreground genes (fold)", y="GO biological-process term", colour="BH q < 0.05", size="Selected genes", title="TopGO Fisher elim: top-5% foreground") + ggplot2::theme_classic() # Preserve the selected-set test and show its corrected significance separately.
ggplot2::ggsave(args[[3]], pf, width=10, height=6, dpi=180) # Save the Fisher result figure.
k <- head(k[order(k$ks_p),], 10) # Select ten nominal KS leads for display, not a significance threshold.
k$label <- factor(k$term, levels=rev(k$term)) # Order full-ranking terms for the y-axis.
pk <- ggplot2::ggplot(k, ggplot2::aes(-log10(pmax(ks_p,.Machine$double.xmin)), label, colour=BH_q < .05, size=annotated_gene_count)) + ggplot2::geom_point() + ggplot2::labs(x="−log10(raw KS P) (unitless)", y="GO biological-process term", colour="BH q < 0.05", size="Annotated genes", title="TopGO KS: full gene ranking") + ggplot2::theme_classic() # Preserve the full-ranked-list test and its multiple-testing result.
ggplot2::ggsave(args[[4]], pk, width=10, height=6, dpi=180) # Save the KS result figure.
