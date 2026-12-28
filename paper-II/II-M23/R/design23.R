source("baseline/m22/R/design22.R")
source("R/graph23.R")
SC23<-SC22[3];LAM23<-c(3,6,Inf);LIMIT23<-30L;TOL23<-2e-7
regimes23<-function(){
 z<-expand.grid(screen=c(1,.65),retention=c(1,.8),training=c(1,.6))
 z$regime<-sprintf("r%d%d%d",as.integer(z$screen<1),as.integer(z$retention<1),as.integer(z$training<1))
 z[c("regime","screen","retention","training")]
}
contexts23<-function(){
 z<-expand.grid(cash=c(2,6),support=c("nominal","corner","joint"),stringsAsFactors=FALSE)
 z$context_id<-sprintf("t%02d",seq_len(nrow(z)));z$scenario<-SC23;z$H<-4;z$outside_reward<-.18;z$train_tokens<-2;z$bridge_net<-1;z$bridge_reward<-.12;z$cap<-.1
 z
}
regset23<-function(s,r)if(s=="nominal")"r000"else if(s=="corner")"r111"else if(s=="joint")r$regime else stop("unknown support")
transform23<-function(A,r,prefix=FALSE){
 W<-A$worlds;K<-A$kernels
 W$train_success<-W$train_success*r$training
 W$retention_factor<-rep(r$retention,nrow(W))
 K$reject<-K$reject+(1-r$screen)*K$hire;K$hire<-K$hire*r$screen;K$retain<-K$retain*r$retention
 if(prefix){W$environment<-paste(r$regime,W$environment,sep="|");K$environment<-paste(r$regime,K$environment,sep="|")}
 gate9(all(K$hire>0&K$flag>0&K$reject>0&K$retain>0&K$retain<1)&&max(abs(K$hire+K$flag+K$reject-1))<1e-12&&all(W$train_success>0&W$train_success<1),"M23_PROBABILITY_DOMAIN")
 list(worlds=W,kernels=K,demand=A$demand)
}
# Full, deduplicated support: all non-closure finite protocols + every actual
# fixed closure path. The sampled closure panel is already contained.
bank23<-function(y){
 A<-y$A;B<-y$B;L<-y$L
 f<-A$worlds[A$worlds$feedback_id!="closure",];k<-A$kernels[A$kernels$environment%in%f$environment,]
 fk<-kernel19(list(worlds=f,kernels=k))
 group<-match(KEY18(f$base_environment,f$path_id),KEY18(B$worlds$base_environment,B$worlds$path_id))
 ids<-f$environment;H<-lapply(fk,list);G<-list(group);seqs<-list(matrix(NA_integer_,nrow(f),4))
 for(i in seq_along(L$groups)){
  b<-L$groups[[i]];q<-seq19(b);s<-matrix(sapply(1:4,function(t)b$S[[t]][q[,t]]),nrow(q),4)
  ids<-c(ids,paste("closure",B$worlds$path_id[i],B$worlds$base_environment[i],apply(s,1,paste,collapse="."),sep=":"))
  G[[i+1]]<-rep(i,nrow(q));seqs[[i+1]]<-s
  for(t in 1:4)H[[t]][[i+1]]<-b$H[[t]][q[,t],,drop=FALSE]
 }
 G<-unlist(G,use.names=FALSE);seqs<-do.call(rbind,seqs)
 H<-lapply(H,function(x)do.call(rbind,x))
 gate9(length(ids)==307188&&!anyDuplicated(ids)&&all(A$worlds$environment%in%ids)&&all(G>=1&G<=nrow(B$worlds))&&all(vapply(H,function(x)all(x>0&x<1)&&max(abs(x[,1:4]+x[,5:8]+x[,9:12]-1))<1e-12,TRUE)),"M23_FULL_BANK")
 list(ids=ids,group=G,seq=seqs,H=H)
}
# Materialization uses the original (unshocked) exact trajectory data,
# then applies one shock once. Regime remains fixed over all four periods.
world23<-function(y,bank,r,id){
 i<-match(id,bank$ids);gate9(!is.na(i),"M23_WORLD_MEMBERSHIP")
 if(startsWith(id,"closure:"))z<-addworld18(y$A,y$B,bank$group[i],bank$seq[i,])else
  z<-list(worlds=y$A$worlds[y$A$worlds$environment==id,],kernels=y$A$kernels[y$A$kernels$environment==id,])
 z$demand<-y$A$demand
 gate9(nrow(z$worlds)==1&&nrow(z$kernels)==16&&z$worlds$environment==id,"M23_ROW_MATERIAL")
 transform23(z,r,TRUE)
}
