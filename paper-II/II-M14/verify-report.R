options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/report-reference14.R")
D<-ref_design13()$D;n<-c("solutions","feasibility","dual");T<-setNames(lapply(n,function(k)readt(dir,k)),n)
R<-ref_report14(T,D)
for(n in names(R))compare(readt(dir,n),R[[n]],report_keys14[[n]],paste("M14 derived",n))
cat("II-M14 independent report verification: all seven derived tables PASS\n")
