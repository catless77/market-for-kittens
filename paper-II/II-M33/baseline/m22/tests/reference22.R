source("baseline/m21/tests/reference21.R")
# Construct the reference filtered support without production helpers.
ref_input22<-function(raw,sc,ps){
 ids<-switch(ps,full=c("flat","early","late_deep","middle","pulse"),mild=c("flat","middle","pulse"),flat="flat")
 x<-ref_input19(raw,sc);A<-x$A;B<-x$B
 for(n in c("worlds","demand","reach","layers","marginal","trajectory_summary"))A[[n]]<-A[[n]][A[[n]]$scenario==sc&A[[n]]$path_id%in%ids,]
 A$kernels<-A$kernels[A$kernels$environment%in%A$worlds$environment,]
 B$worlds<-B$worlds[B$worlds$path_id%in%ids,];B$kernels<-B$kernels[B$kernels$environment%in%B$worlds$environment,];B$demand<-A$demand
 list(A=A,B=B,ids=ids)
}
# Rebuild independent marginal range lookup once per group. No production
# layer arrays or polynomial generator used.
ref_marginal22<-function(A,B){
 M<-A$marginal
 key<-paste(M$base_environment,M$path_id,M$t,M$skill,M$action,sep="|")
 by<-split(seq_len(nrow(M)),key)
 groups<-keys(B$worlds,c("base_environment","path_id"))
 p<-lapply(1:4,function(t){
  v<-list()
  for(skill in c("L","H"))for(ac in c("basic","evidence")){
   ix<-by[paste(B$worlds$base_environment,B$worlds$path_id,t,skill,ac,sep="|")]
   for(ev in c("hire","flag","reject"))v[[paste(skill,ac,ev)]]<-t(vapply(ix,function(j)range(M[[ev]][j]),numeric(2)))
  }
  v
 })
 p
}
ref_intervals22<-function(poly,P,S){
 n<-nrow(poly$pattern);G<-ncol(poly$coef[[1]])
 l<-h<-matrix(1,n,G)
 for(t in 1:4)for(k in unique(poly$pattern[,t])){
  if(k=="-")next
  ix<-which(poly$pattern[,t]==k);lo<-P[[t]][[k]][,1];hi<-P[[t]][[k]][,2]
  l[ix,]<-sweep(l[ix,,drop=FALSE],2,lo,"*");h[ix,]<-sweep(h[ix,,drop=FALSE],2,hi,"*")
 }
 a<-l*poly$coef[[1]];b<-h*poly$coef[[2]]
 u<-pmin(l*poly$coef[[3]],h*poly$coef[[3]])
 cbind(E=colSums(a),D=colSums(b),U=S+colSums(u))
}
# Reuse the independent normalized-history pricing verifier with its
# inactive no-regret compatibility fields supplied algebraically.
# There is no oracle claim for perturbed M22 contexts.
ref_master22<-function(g,s,sup,rule,du,first){
 s$regret_cap<-Inf;s$restricted_R<- -s$restricted_U
 ref_master20(g,s,sup,rule,du,first,rep(0,g$W))
}
