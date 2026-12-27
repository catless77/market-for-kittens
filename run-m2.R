#!/usr/bin/env Rscript
args <- commandArgs(trailingOnly=TRUE)
if (length(args)>1L) stop("Usage: Rscript --vanilla run-m2.R [output-directory]",call.=FALSE)
source("R/model.R",encoding="UTF-8")
source("R/pipeline.R",encoding="UTF-8")
source("R/m2.R",encoding="UTF-8")
out <- if(length(args)) args[1] else "results-m2"
write_m2(".",out)
cat("Completed M2 conditional public-evidence calculations:",out,"\n")
