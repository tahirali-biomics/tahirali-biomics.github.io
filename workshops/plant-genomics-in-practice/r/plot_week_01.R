# Plot the measured climate context for each sampled accession.
# Usage: Rscript plot_week_01.R week01_climate_rows.csv week01_climate.png
args <- commandArgs(trailingOnly = TRUE) # Read the input table and output image supplied on the command line.
if (length(args) != 2) stop("Supply climate CSV and output PNG paths.") # Require explicit files so the script works from any directory.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2 with install.packages('ggplot2').") # Check the only external plotting dependency.
d <- read.csv(args[[1]], stringsAsFactors = FALSE) # Import the notebook's one-row-per-accession climate table.
stopifnot(all(c("sample", "pop", "Annual_Temp_C", "Annual_Precip_mm") %in% names(d))) # Confirm the plotted measures and group labels exist.
p <- ggplot2::ggplot(d, ggplot2::aes(Annual_Temp_C, Annual_Precip_mm, colour = pop)) + ggplot2::geom_point(size = 2.4, alpha = .8) + ggplot2::labs(x = "Annual mean temperature (°C)", y = "Annual precipitation (mm)", colour = "Population", title = "Climate at sampled accessions") + ggplot2::theme_classic() # Map each accession to its two climate values and population.
ggplot2::ggsave(args[[2]], p, width = 7, height = 5, dpi = 180) # Save a portable PNG for the research note.
