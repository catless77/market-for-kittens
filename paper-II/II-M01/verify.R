#!/usr/bin/env Rscript
# Independent frozen fixture verifier. It never imports generator code.
a<-commandArgs(trailingOnly=TRUE)
if(length(a)>2) stop("Usage: Rscript --vanilla verify.R [output-dir] [config-dir]")
out<-if(length(a))a[1] else "results"
conf<-if(length(a)>1)a[2] else "config"
source("tests/oracle.R")
ni<-verify_config(conf)
oracle<-ref_build()
n<-verify_artifacts(out,oracle)
cat("PASS: ",ni," frozen input cells; ",sum(n)," output cells across ",length(n)," tables.\n",sep="")
cat("PASS: independent integer enumeration of 10 x 1,000,000 artificial lattice paths (6 funnels + 4 factorial cells).\n")
cat("PASS: exact scenario keys, numeric roles, NA roles, tie flags, utility and regret.\n")
print(n)
