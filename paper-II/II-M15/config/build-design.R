# Fixed independently of M13 outcomes: public contexts from the complete M12
# factorial projection plus baseline public contexts at cash 4/6 in the anchors.
A<-read.csv("baseline/m12/config/design.csv",stringsAsFactors=FALSE)
fields<-c("scenario","cash","H","outside_reward","train_tokens","signal_accuracy","probe_fee")
f<-unique(A[A$panel=="factorial",fields])
b<-A[A$panel=="benchmark"&A$scenario%in%f$scenario&A$cash%in%c(4,6),fields]
D<-rbind(cbind(panel="factorial",f),cbind(panel="central",b))
D<-cbind(context_id=sprintf("j%03d",seq_len(nrow(D))),D);rownames(D)<-NULL
P<-expand.grid(train_success=c(.35,.65,.90),pass_scale=c(.75,1),stringsAsFactors=FALSE)
P<-cbind(parameter_id=sprintf("p%02d",seq_len(nrow(P))),P)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"config";dir.create(dest,recursive=TRUE,showWarnings=FALSE)
write.csv(D,file.path(dest,"contexts.csv"),row.names=FALSE);write.csv(P,file.path(dest,"parameters.csv"),row.names=FALSE)
cat("II-M13 design:",nrow(D),"contexts;",nrow(P),"parameter pairs\n")
