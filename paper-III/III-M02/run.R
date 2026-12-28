source("model.R")
dir.create("generated",showWarnings=FALSE)
# All three matrices are constructed witnesses, not observations.
cases<-list(complete=matrix(c(80,20,0,20,80,0,0,0,0),3,3,byrow=TRUE),
  missing=matrix(c(30,10,10,15,20,15,10,10,10),3,3,byrow=TRUE),
  equal=matrix(c(50,50,0,50,50,0,0,0,0),3,3,byrow=TRUE))
o<-do.call(rbind,lapply(names(cases),function(s){
  z<-audit_gap(cases[[s]])
  data.frame(scenario=s,N=sum(cases[[s]]),lower=z$lower,upper=z$upper,classification=z$classification)
}))
write.csv(o,"generated/constructed-gap-examples.csv",row.names=FALSE)
d<-read.csv("data/historical-audit-template.csv",stringsAsFactors=FALSE)
write.csv(analyze_audit(d),"generated/empirical-audit-status.csv",row.names=FALSE)
cat("Empirical rows:",nrow(d)," (no data collected)\n")
# Selected II-M38 results read from frozen CSVs; no predecessor replay here.
w<-read.csv("evidence/fresh-witnesses.csv")
out<-w[,c("query_id","worlds","J","E","K","FRESH")]
write.csv(out,"generated/II-M38-opening-metrics.csv",row.names=FALSE)
