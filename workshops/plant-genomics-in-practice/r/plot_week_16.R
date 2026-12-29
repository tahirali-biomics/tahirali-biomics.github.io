# Recreate the five evidence panels from Week 16's saved numeric synthesis table.
# Usage: Rscript plot_week_16.R week16_synthesis_values.tsv week16_integrated_evidence_R.png
args <- commandArgs(trailingOnly = TRUE) # Read the structured values table and PNG destination.
if (length(args) != 2) stop("Supply synthesis-values TSV and output PNG paths.") # Require the notebook's output file.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
if (!requireNamespace("gridExtra", quietly = TRUE)) stop("Install gridExtra with install.packages('gridExtra').") # Check the panel composition package.
d <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import the exact climate, mapping, PCA, FST and D values used by Week 16.
stopifnot(all(c("panel", "group", "value", "unit") %in% names(d))) # Confirm scientific labels and measured values.
make_panel <- function(panel_name, y_label, title) { # Build one panel using its own input rows and denominator label.
  x <- d[d$panel == panel_name, , drop=FALSE] # Select only the requested evidence category.
  ggplot2::ggplot(x, ggplot2::aes(group, value, fill=group)) + ggplot2::geom_col() + ggplot2::labs(x=NULL, y=y_label, title=title) + ggplot2::theme_classic() + ggplot2::theme(legend.position="none", axis.text.x=ggplot2::element_text(angle=20, hjust=1)) # Draw observed values and their explicit units.
}
p1 <- make_panel("Climate observation", "Mean annual temperature (°C)", "Observation: climate") # Show accession-level climate context.
p2 <- make_panel("Regional read mapping", "Reads mapped at MAPQ ≥20 (%)", "Technical check: regional reads") # Show four-sample preprocessing context.
p3 <- make_panel("PCA explained variance", "% of all eigenvalues", "Supporting evidence: structure") # Preserve the total-eigenvalue denominator.
p4 <- make_panel("Primary matched FST contrast", "Mean 10-kb window FST (unitless)", "Primary hypothesis: descriptive contrast") # Show observed means without a p-value.
p5 <- make_panel("Tajima's D summary", "Mean retained-SNP 10-kb window D", "Supporting evidence: frequency spectrum") # Keep the ascertainment-conditioned summary clearly labelled.
key <- grid::textGrob("Inference guide\nPrimary test: defence versus matched-background FST\nSupporting: structure and frequency spectrum\nExploratory: local windows and GO follow-up\nThese summaries do not establish adaptive divergence.", gp=grid::gpar(fontsize=10)) # State the role and limit of each evidence class.
figure <- gridExtra::arrangeGrob(p1, p2, p3, p4, p5, key, ncol=3, top="Spain–Sweden evidence synthesis: observation, support, and primary test") # Recreate the six-cell teaching layout with five data panels and an inference guide.
ggplot2::ggsave(args[[2]], figure, width=15, height=8, dpi=180) # Save a readable synthesis figure.
