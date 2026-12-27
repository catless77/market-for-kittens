#!/usr/bin/env Rscript
# Run from repository root. One optional new/empty output directory.
args <- commandArgs(trailingOnly=TRUE)
if (length(args) > 1L) stop("Usage: Rscript --vanilla run.R [output-directory]",call.=FALSE)
source("R/model.R",encoding="UTF-8")
source("R/pipeline.R",encoding="UTF-8")
out <- if (length(args)) args[1] else "results"
write_analysis(".",out)
cat("Completed M0-M1 conditional scenario calculations:",out,"\n")
