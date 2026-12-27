#!/usr/bin/env Rscript
# Usage from package root: Rscript --vanilla run.R [output-dir] [config-dir]
args <- commandArgs(trailingOnly=TRUE)
if(length(args)>2L) stop("Usage: Rscript --vanilla run.R [output-dir] [config-dir]")
out <- if(length(args)) args[1] else "results"
config <- if(length(args)>=2) args[2] else "config"
source("R/model.R"); source("R/scenarios.R")
options(digits=17,scipen=999)
inputs <- read_inputs(config)
ans <- generate(inputs$funnel,inputs$payoffs)
# Do not leave a partial output set if validation/calculation fails before writing.
if(!dir.exists(out)) dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(n in names(ans)) write.csv(ans[[n]],file.path(out,n),row.names=FALSE,na="NA")
cat("GENERATED II-M01: ", paste(sprintf("%s=%d",names(ans),vapply(ans,nrow,integer(1))),collapse=", "), "\n", sep="")
print(ans[["decision_summary.csv"]],row.names=FALSE,digits=7)
