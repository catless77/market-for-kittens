options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference.R");source("tests/report-reference.R")
X<-ref_design13();r<-function(n)readt(dir,n)
T<-ref_report13(X$D,X$P,r("solutions"),r("certificates"),r("transfers"),r("policy_metrics"),r("oracle"),r("worlds"))
for(n in names(T)){
  a<-r(n);check(!anyDuplicated(names(a)),paste(n,"duplicate header"))
  compare(a,T[[n]],report_keys13[[n]],paste("REF_REPORT",n))
}
cat("II-M13 independent report verification: all five derived tables PASS\n")
