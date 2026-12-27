options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("baseline/m17/tests/reference17.R")
F<-readt(dir,"full_frontiers");M<-readt("baseline/m18/expected","full_frontiers");R<-readt(dir,"refined")
key<-c("context_id","objective")
check(nrow(F)==30&&!anyDuplicated(keys(F,key))&&setequal(keys(F,key),keys(M,key)),"REF19_REPORT_SCOPE")
i<-F$objective!="regret";compare(F[i,],M[M$objective!="regret",],key,"REF19 inherited nonregret")
for(j in which(!i)){
 a<-F[j,];b<-R[R$context_id==a$context_id,];m<-M[M$context_id==a$context_id&M$objective=="regret",]
 check(nrow(b)==1&&a$cap==m$cap&&a$floor==m$floor&&a$scenario==m$scenario&&a$cash==m$cash&&a$source=="M19"&&a$status==b$status&&near_ref(c(a$lower,a$upper,a$gap),c(-b$upper,-b$lower,b$gap),1e-12),"REF19_REPORT_SIGN")
}
check(sum(F$status%in%c("CLOSED_NUMERIC","CLOSED_M17","CLOSED_STOP_SANDWICH"))==25&&sum(F$status=="INFEASIBLE_M17")==5,"REF19_REPORT_DISPOSITION")
cat("II-M19 combined 30-cell report: 25 numerically closed, 5 infeasible, zero unresolved; nonregret rows unchanged\n")
