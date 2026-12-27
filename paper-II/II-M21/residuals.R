options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"refinement"
a<-read.csv("baseline/m20/expected/floor_frontiers.csv");a<-a[a$status=="BOUNDED",]
Q<-read.csv(file.path(dir,"queries.csv"))
out<-list()
for(i in seq_len(nrow(a))){
 r<-a[i,];q<-Q[Q$context_id==r$context_id&Q$slice==r$slice,];f<-r$floor
 best<- -Inf;id1<-id2<-NA_character_;wt<-NA_real_
 for(j in seq_len(nrow(q)))for(k in seq_len(nrow(q))){
  if(q$E[j]>=f){t<-0}else if(q$E[k]>=f&&q$E[k]>q$E[j]){t<-(f-q$E[j])/(q$E[k]-q$E[j])}else next
  v<-(1-t)*q$U[j]+t*q$U[k]
  if(v>best){best<-v;id1<-q$query_id[j];id2<-q$query_id[k];wt<-t}
 }
 j<-which(q$w<1);u<-(q$upper[j]-q$w[j]*f)/(1-q$w[j]);k<-j[which.min(u)]
 lower<-max(best,r$utility_lower);upper<-min(min(u),r$utility_upper)
 stopifnot(is.finite(lower),lower<=upper+1e-8)
 out[[i]]<-data.frame(context_id=r$context_id,slice=r$slice,floor_id=r$floor_id,floor=f,old_lower=r$utility_lower,old_upper=r$utility_upper,old_gap=r$gap,new_lower=lower,new_upper=upper,new_gap=upper-lower,new_witness_lower=best,new_support_upper=min(u),left_query=id1,right_query=id2,right_weight=wt,upper_query=q$query_id[k],status=if(upper-lower<=2e-4)"CERTIFIED_RESOLUTION"else"BOUNDED")
}
write.csv(do.call(rbind,out),file.path(dir,"residuals.csv"),row.names=FALSE)
