# Map the 80 VCF accessions after the VCF-key-to-climate-table join.
# Usage: Rscript plot_week_07.R week07_join_audit.csv week07_accession_map.png
args <- commandArgs(trailingOnly = TRUE) # Read joined metadata and output image paths.
if (length(args) != 2) stop("Supply joined metadata CSV and output PNG paths.") # Require exact source table.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check plotting dependency.
d <- read.csv(args[[1]], stringsAsFactors = FALSE) # Import one row per joined VCF accession.
stopifnot(all(c("sample", "pop", "lon", "lat") %in% names(d)), nrow(d)==80) # Verify coordinates, labels and the expected 80 rows.
p <- ggplot2::ggplot(d, ggplot2::aes(lon, lat, colour=pop)) + ggplot2::geom_point(size=2.2, alpha=.85) + ggplot2::labs(x="Longitude (degrees)", y="Latitude (degrees)", colour="Population", title="Locations of the 80 population-VCF accessions") + ggplot2::theme_classic() # Plot joined coordinates and the population-key label.
ggplot2::ggsave(args[[2]], p, width=7, height=5, dpi=180) # Save the location map.
