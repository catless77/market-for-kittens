source("baseline/m22/tests/reference22.R")
# Use independent fixed-world expansion (relational joins) and normalized
# forward histories. No M23 production sources are imported.
ref_reg23<-function(){
 z<-expand.grid(screen=c(1,.65),retention=c(1,.8),training=c(1,.6))
 z$regime<-paste0("r",1L*(z$screen!=1),1L*(z$retention!=1),1L*(z$training!=1))
 z[c("regime","screen","retention","training")]
}
ref_transform23<-function(A,r,tag=FALSE){
 w<-A$worlds;k<-A$kernels
 w$train_success<-r$training*w$train_success
 k$hire<-r$screen*k$hire;k$reject<-1-k$hire-k$flag;k$retain<-r$retention*k$retain
 if(tag){w$environment<-paste(r$regime,w$environment,sep="|");k$environment<-paste(r$regime,k$environment,sep="|")}
 check(all(k$hire>0&k$reject>0&k$flag>0&k$retain>0&k$retain<1)&all(w$train_success>0&w$train_success<1),"REF23_DOMAIN")
 list(worlds=w,kernels=k,demand=A$demand)
}
ref_bank23<-function(A,B){
 b<-ref_bank20(A,B)
 f<-A$worlds[A$worlds$feedback_id!="closure",];K<-A$kernels[A$kernels$environment%in%f$environment,]
 p<-ref_kernel19(K,f$environment);group<-match(keys(f,c("base_environment","path_id")),keys(B$worlds,c("base_environment","path_id")))
 id<-c(f$environment,with(b$seq,paste("closure",B$worlds$path_id[group],B$worlds$base_environment[group],paste(s1,s2,s3,s4,sep="."),sep=":")))
 P<-lapply(1:4,function(t)Map(c,p[[t]],b$P[[t]][names(p[[t]])]))
 sf<-data.frame(group=group,s1=NA_integer_,s2=NA_integer_,s3=NA_integer_,s4=NA_integer_)
 q<-rbind(sf,b$seq)
 check(length(id)==307188&&!anyDuplicated(id)&&!anyNA(group)&&all(A$worlds$environment%in%id),"REF23_FULL_SUPPORT")
 list(ids=id,P=P,seq=q)
}
ref_shockbank23<-function(b,r){
 b$P<-lapply(b$P,function(p){
  for(s in c("L","H"))for(a in c("basic","evidence")){
   h<-paste(s,a,"hire");f<-paste(s,a,"flag");q<-paste(s,a,"reject")
   p[[h]]<-r$screen*p[[h]];p[[q]]<-1-p[[h]]-p[[f]]
  };p
 })
 b
}
ref_world23<-function(A,B,bank,r,id){
 i<-match(id,bank$ids);check(!is.na(i),"REF23_ADMITTED_MEMBERSHIP")
 if(startsWith(id,"closure:")){
  g<-bank$seq$group[i];q<-bank$seq[i,paste0("s",1:4)]
  sep<-cbind(environment=id,base_environment=B$worlds$base_environment[g],path_id=B$worlds$path_id[g],q)
  z<-ref_add18(A,B,sep)
 }else z<-list(worlds=A$worlds[A$worlds$environment==id,],kernels=A$kernels[A$kernels$environment==id,])
 z$demand<-A$demand
 check(nrow(z$worlds)==1&&nrow(z$kernels)==16,"REF23_ROW")
 ref_transform23(z,r,TRUE)
}
ref_full23<-function(g,b,rules,sup){
 # ref_full18 independently propagates the actual vector of probabilities
 # for every reachable observation history, then sums terminal metrics.
 v<-ref_full18(g,b,rules,sup)
 v[,c("E","D","U"),drop=FALSE]
}
ref_ext23<-function(v)c(E=min(v[,"E"]),D=max(v[,"D"]),U=min(v[,"U"]))
