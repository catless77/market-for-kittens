args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"config"
x<-read.csv("config/timing.csv",stringsAsFactors=FALSE)
write.csv(x[x$panel=="base"&x$cash%in%c(2,6),],file.path(dest,"feedback-contexts.csv"),row.names=FALSE)
write.csv(data.frame(feedback_id=c("frozen","worker_first","firm_first"),order=c("none","worker_then_firm","firm_then_worker"),trigger=c("never","first_vacancy_change","first_vacancy_change"),worker_moves=c(0L,1L,1L),firm_moves=c(0L,1L,1L)),file.path(dest,"feedback.csv"),row.names=FALSE)
