options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
r<-read.csv(file.path(dir,"refined.csv"),stringsAsFactors=FALSE);w<-read.csv("baseline/m18/expected/full_frontiers.csv",stringsAsFactors=FALSE)
# Preserve M18 negative-regret convention in the combined report. The M19
# refined table uses positive regret throughout for readers.
j<-which(w$objective=="regret");i<-match(w$context_id[j],r$context_id)
stopifnot(length(j)==6&&!anyNA(i)&&!anyDuplicated(i))
w$lower[j]<- -r$upper[i];w$upper[j]<- -r$lower[i];w$gap[j]<-r$gap[i];w$status[j]<-r$status[i];w$source[j]<-"M19"
write.csv(w,file.path(dir,"full_frontiers.csv"),row.names=FALSE,na="NA")
