#!/usr/bin/env Rscript
# Explore a CSV exported by a revised Python notebook. Original week-specific
# R exercises are preserved separately and expect their worked-example tables.
# Usage: Rscript plot_python_csv.R input.csv output.png [x_column] [y_column]
args <- commandArgs(trailingOnly=TRUE)
if (length(args) < 2) stop("Usage: Rscript plot_python_csv.R input.csv output.png [x_column] [y_column]")
d <- read.csv(args[[1]], stringsAsFactors=FALSE, check.names=FALSE)
if (nrow(d) == 0 || ncol(d) == 0) stop("The CSV has no rows or columns")
cols <- names(d)
num <- cols[vapply(d, is.numeric, logical(1))]
cat <- cols[!vapply(d, is.numeric, logical(1))]
x <- if (length(args) >= 3) args[[3]] else if (length(cat)) cat[[1]] else if (length(num)) num[[1]] else cols[[1]]
y <- if (length(args) >= 4) args[[4]] else if (length(num)) num[[1]] else NA_character_
if (!(x %in% cols)) stop("Unknown x column: ", x)
if (!is.na(y) && !(y %in% cols)) stop("Unknown y column: ", y)
png(args[[2]], width=1200, height=800, res=150)
if (!is.na(y) && is.numeric(d[[y]]) && x != y && is.numeric(d[[x]])) {
  plot(d[[x]], d[[y]], xlab=x, ylab=y, pch=19, col="#2676B8", main=basename(args[[1]]))
} else if (!is.na(y) && is.numeric(d[[y]]) && x != y) {
  boxplot(d[[y]] ~ as.factor(d[[x]]), xlab=x, ylab=y, col="#9fcbe4", las=2, main=basename(args[[1]]))
} else if (is.numeric(d[[x]])) {
  hist(d[[x]], xlab=x, col="#9fcbe4", main=basename(args[[1]]))
} else {
  barplot(table(d[[x]]), xlab=x, ylab="Rows", col="#9fcbe4", las=2, main=basename(args[[1]]))
}
dev.off()
cat("Saved", args[[2]], "from", nrow(d), "rows; x=", x, "; y=", y, "\n")
