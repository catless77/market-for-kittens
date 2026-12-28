try_price33<-function(p,b,cap,sid){
 diagnosed<-function(e)grepl("M27_RETRY_(NO_STABLE_PIVOT|BASIS|UNBOUNDED|ITERATION_LIMIT|ARTIFICIAL)|M06_SIMPLEX_(PRIMAL|ITERATION)|singular",conditionMessage(e))
 run<-function(b0)tryCatch(solve_lp30(p,b0,cap,sid),error=function(e){if(!diagnosed(e))stop(e);e})
 s<-run(b);if(!inherits(s,"error"))return(list(s=s,issue=""))
 issue<-conditionMessage(s);cat("M33_PRICE_RETRY",sid,issue,"\n");flush.console()
 if(nrow(b)>1)s<-run(b[rev(seq_len(nrow(b))),,drop=FALSE])else s<-run(b)
 if(!inherits(s,"error"))return(list(s=s,issue=paste0("RETRIED: ",issue)))
 cat("M33_NUMERIC_BOUND",sid,conditionMessage(s),"\n");flush.console()
 list(s=NULL,issue=conditionMessage(s))
}
