#!/usr/bin/env Rscript
# Five-panel synthesis using actual exports from redesigned Python notebooks.
# Usage: Rscript plot_notebook_synthesis_week_16.R climate_values.csv mapping_summary.csv pca_ld_pruned.csv five_window_statistics.csv current_primary_contrast.csv week16_synthesis_R.png
args <- commandArgs(trailingOnly=TRUE)
if (length(args) != 6) stop("Supply five notebook CSVs in Week 1, 4, 8, 10, 16 order, then an output PNG")
for (pkg in c("ggplot2", "gridExtra")) if (!requireNamespace(pkg, quietly=TRUE)) stop("Install ", pkg, " first")
suppressPackageStartupMessages(library(ggplot2))
read_checked <- function(path, required) {
  d <- read.csv(path, stringsAsFactors=FALSE, check.names=FALSE)
  if (!nrow(d) || !all(required %in% names(d))) stop("Empty or incompatible notebook CSV: ", path)
  d
}
climate <- read_checked(args[[1]], c("sample", "pop", "Annual_Temp_C"))
mapping <- read_checked(args[[2]], c("accession", "kind", "mapped_percent"))
mapping$accession <- factor(mapping$accession) # Keep the four accessions equally spaced.
pca <- read_checked(args[[3]], c("sample", "pop", "PC1", "PC2"))
windows <- read_checked(args[[4]], c("class", "ESP_D", "SWE_D"))
primary <- read_checked(args[[5]], c("class", "count", "mean"))
stopifnot(nrow(climate)==80, all(is.finite(climate$Annual_Temp_C)), all(primary$count>0))
temperature <- aggregate(Annual_Temp_C ~ pop, climate, median)
p1 <- ggplot(temperature, aes(pop, Annual_Temp_C, fill=pop)) + geom_col() + labs(title="1. Climate context", x=NULL, y="Median annual °C") + theme_classic() + theme(legend.position="none")
p2 <- ggplot(mapping, aes(accession, mapped_percent, fill=kind)) + geom_col(position="dodge") + labs(title="2. Read mapping", x="Accession", y="Mapped primary reads (%)") + theme_classic()
p3 <- ggplot(pca, aes(PC1, PC2, colour=pop)) + geom_point() + labs(title="3. Structure after LD pruning") + theme_classic()
d <- rbind(data.frame(class=windows$class, population="ESP", Tajima_D=windows$ESP_D), data.frame(class=windows$class, population="SWE", Tajima_D=windows$SWE_D))
d <- d[is.finite(d$Tajima_D),,drop=FALSE]
if (!nrow(d)) stop("No finite Tajima D values in Week 10 export")
p4 <- ggplot(d, aes(class, Tajima_D, fill=population)) + geom_boxplot(outlier.shape=NA) + labs(title="4. Retained-site Tajima D", x=NULL, y="Tajima D (unitless)") + theme_classic()
p5 <- ggplot(primary, aes(class, mean, fill=class)) + geom_col() + labs(title="5. Primary FST contrast", x=NULL, y="Mean window SNP FST") + theme_classic() + theme(legend.position="none")
png(args[[6]], width=2100, height=1800, res=180)
gridExtra::grid.arrange(p1,p2,p3,p4,p5,ncol=2)
dev.off()
cat("Saved synthesis from", nrow(climate), "climate accessions,", nrow(mapping), "mapping rows,", nrow(pca), "PCA accessions,", nrow(d), "finite D values and", nrow(primary), "FST classes\n")
