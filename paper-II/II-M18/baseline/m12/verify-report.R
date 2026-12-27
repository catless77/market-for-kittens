options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference.R");source("tests/report-reference.R")
D<-ref_design12();d<-read_ref11("baseline/m11/config")
T<-ref_report12(D,readt(dir,"solutions"),readt(dir,"certificates"),d)
for(n in names(T)){
  a<-readt(dir,n)
  # Empty factor2 is parsed as NA by some R versions; normalize for key.
  if(n=="factorial_effects")a$factor2[is.na(a$factor2)]<-""
  check(!anyDuplicated(names(a)),paste(n,"duplicate header"))
  compare(a,T[[n]],report_keys12[[n]],paste("REF_REPORT",n))
}
cat("II-M12 independent report verification: all seven derived tables PASS\n")
