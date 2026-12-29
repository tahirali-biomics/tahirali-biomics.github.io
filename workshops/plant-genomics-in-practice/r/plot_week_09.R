# Replot Week 9's two SNP-conditioned summaries from exported notebook tables.
# Usage: Rscript plot_week_09.R week09_observed_heterozygosity.tsv week09_maf_by_population.tsv week09_diversity.png
args <- commandArgs(trailingOnly = TRUE) # Read heterozygosity, MAF tables, and one output filename.
if (length(args) != 3) stop("Supply heterozygosity TSV, MAF TSV, and output PNG paths.") # Require all data used in both panels.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check the plotting package.
if (!requireNamespace("gridExtra", quietly = TRUE)) stop("Install gridExtra with install.packages('gridExtra').") # Check the panel-layout package.
h <- read.delim(args[[1]], stringsAsFactors = FALSE) # Import called-genotype heterozygosity for each accession.
m <- read.delim(args[[2]], stringsAsFactors = FALSE) # Import minor-allele frequencies for retained variable SNP records.
stopifnot(all(c("INDV", "population", "observed_heterozygosity") %in% names(h)), all(c("population", "MAF") %in% names(m))) # Check population labels and plotted measures.
p1 <- ggplot2::ggplot(m, ggplot2::aes(MAF, colour=population)) + ggplot2::geom_histogram(breaks=seq(0,.5,length.out=26), ggplot2::aes(y=ggplot2::after_stat(density)), fill=NA, linewidth=.6) + ggplot2::labs(x="Minor allele frequency (proportion; 0–0.5)", y="Density among retained variable records", colour="Population", title="Population-specific SNP frequencies") + ggplot2::theme_classic() # Show SNP frequencies only at records variable within each population.
p2 <- ggplot2::ggplot(h, ggplot2::aes(population, observed_heterozygosity, colour=population)) + ggplot2::geom_jitter(width=.12, height=0, alpha=.65) + ggplot2::labs(x="Population", y="Observed heterozygous genotypes / called sites", colour="Population", title="Observed heterozygosity at retained SNP calls") + ggplot2::coord_cartesian(ylim=c(0,.01)) + ggplot2::theme_classic() # Keep accessions visible; interpret zero values with the genotype audit and mating system.
figure <- gridExtra::arrangeGrob(p1, p2, ncol=2, top="Statistics conditional on the filtered SNP VCF") # Recreate the two-panel diversity display from saved values.
ggplot2::ggsave(args[[3]], figure, width=10, height=4, dpi=180) # Save the two-panel figure at readable resolution.
