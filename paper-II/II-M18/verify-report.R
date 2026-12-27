options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("baseline/m17/tests/reference17.R")
F<-readt(dir,"full_frontiers");M<-readt("baseline/m17/expected","full_bounds");r<-readt(dir,"refined");X<-ref_design17()
check(nrow(F)==30&&!anyDuplicated(keys(F,c("context_id","objective")))&&setequal(keys(F,c("context_id","objective")),keys(M,c("context_id","objective"))),"REF18_FRONTIER_SCOPE")
for(i in seq_len(nrow(F))){
 x<-F[i,];q<-M[M$context_id==x$context_id&M$objective==x$objective,];ca<-X$D[X$D$context_id==x$context_id,]
 check(nrow(q)==1&&x$scenario==ca$scenario&&x$cash==ca$cash&&x$cap==q$cap&&x$floor==q$floor,"REF18_FRONTIER_CONTEXT")
 s<-r[r$context_id==x$context_id&r$objective==x$objective,]
 if(nrow(s)){
  check(x$source=="M18"&&x$status==s$status&&near_ref(as.numeric(x[c("lower","upper","gap")]),as.numeric(s[c("lower","upper","gap")]),1e-12),"REF18_FRONTIER_NEW")
 }else{
  status<-if(q$status=="FULL_INFEASIBLE_CERTIFIED")"INFEASIBLE_M17"else if(q$gap<=2e-7)"CLOSED_M17"else"BOUNDED_M17"
  check(x$source=="M17"&&x$status==status,"REF18_FRONTIER_OLD_STATUS")
  for(k in c("lower","upper","gap")){v<-q[[switch(k,lower="witness_lower",upper="panel_upper",gap="gap")]];check((is.na(v)&&is.na(x[[k]]))||near_ref(v,x[[k]],1e-12),"REF18_FRONTIER_OLD_VALUE")}
 }
}
check(sum(F$source=="M18")==5&&sum(F$status=="INFEASIBLE_M17")==5&&sum(F$status=="BOUNDED_M17")==6&&sum(F$status%in%c("CLOSED_NUMERIC","CLOSED_M17"))==19,"REF18_FRONTIER_DISPOSITION")
cat("II-M18 30-cell report: 19 closed, 5 infeasible, 6 retained bounded regret cells; M17 inherited rows unchanged\n")
