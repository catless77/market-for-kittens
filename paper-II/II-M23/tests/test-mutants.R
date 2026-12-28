options(warn=2)
# Each mutation is a distinct semantic corruption of a copied frozen result.
# Summary-only checking is intentionally limited to the reported implication;
# exact forward replay is independently mandatory on the unmutated package.
a<-commandArgs(TRUE);src<-if(length(a))a[1]else"expected"
files<-list.files(src,full.names=TRUE);dir<-tempfile("m23-mutants-");dir.create(dir);on.exit(unlink(dir,recursive=TRUE))
stopifnot(all(file.copy(files,dir)))
mut<-function(name,file,edit,script="verify-report.R",arg="--summary-only",expect=NULL){
 p<-file.path(dir,paste0(file,".csv"));original<-readLines(p);z<-read.csv(p,stringsAsFactors=FALSE);write.csv(edit(z),p,row.names=FALSE,na="NA")
 log<-tempfile();s<-system2("Rscript",c(script,shQuote(dir),arg),stdout=log,stderr=log);out<-readLines(log);unlink(log)
 writeLines(original,p)
 if(s==0||(!is.null(expect)&&!any(grepl(expect,out,fixed=TRUE))))stop(paste("MUTANT_SURVIVED_OR_WRONG_FAILURE",name,paste(tail(out,3),collapse=" ")),call.=FALSE)
 cat("REJECTED",name,":",paste(tail(out,2),collapse=" "),"\n")
}
mut("missing-regime-transfer","transfer",function(x)x[-1,],expect="REF23_TRANSFER_SCOPE")
mut("false-transfer-feasibility","transfer",function(x){x$feasible[1]<-FALSE;x},expect="REF23_TRANSFER_SCORE")
mut("incorrect-union-employment","union_transfer",function(x){x$E[1]<-.1;x},expect="REF23_REPORT_NUMBER")
mut("risk-cap-relabel","union_transfer",function(x){x$feasible[1]<-FALSE;x},expect="REF23_UNION_FEASIBLE")
mut("false-pointwise-dominance","dominance",function(x){x$pareto[1]<-"A_PARETO_DOMINATES";x},expect="REF23_DOMINANCE_LABEL")
mut("false-ranking","dominance",function(x){x$pointwise_score[1]<-"RANK_REVERSAL";x},expect="REF23_DOMINANCE_LABEL")
mut("missing-paired-world-regime","paired",function(x)x[-1,],expect="REF23_PAIR_SCOPE")
mut("invalid-preference-bound","thresholds",function(x){x$lower[1]<-0;x},expect="REF23_REPORT_NUMBER")
mut("false-nominal-score","nominal_correspondence",function(x){x$m22_lower[1]<-0;x},expect="REF23_REPORT_NUMBER")
mut("incorrect-information-gap","information",function(x){x$corner_gap_upper[1]<-.1;x},expect="REF23_REPORT_NUMBER")
mut("world-bank-count","coverage",function(x){x$total[1]<-x$total[1]-1;x},script="verify.R",arg="t01",expect="REF23_COVERAGE")
mut("wrong-stress-factor","regimes",function(x){x$retention[1]<-.8;x},script="verify.R",arg="t01",expect="REF23 regimes")
cat("II-M23 12 semantic verifier mutants rejected\n")
