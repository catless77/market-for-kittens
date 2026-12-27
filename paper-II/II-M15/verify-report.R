options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/report-reference15.R")
D<-ref_design15()$D;n<-c("solutions","transfers","path_metrics");T<-setNames(lapply(n,function(k)readt(dir,k)),n)
R<-ref_report15(T,D)
for(n in names(R))compare(readt(dir,n),R[[n]],REPORT_KEYS15[[n]],paste("M15 derived",n))
cat("II-M15 independent report verification: all six derived tables PASS\n")
