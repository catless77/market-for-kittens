# Build an all-events public state DAG with artificial positive application
# kernels. This is purely a domain enumerator, never a scenario or estimate.
# Histories with identical sufficient states have identical action/edge lists;
# verify correspondence before collapsing them for known-world utility only.
template19<-function(d,A,ca,path_ids){
 w<-A$worlds[A$worlds$feedback_id=="frozen",][1,];w$train_success<-.5
 k<-A$kernels[A$kernels$environment==w$environment,];k$hire<-k$flag<-k$reject<-1/3
 w2<-w;w2$environment<-paste0(w$environment,":template");k2<-k;k2$environment<-w2$environment;w<-rbind(w,w2);k<-rbind(k,k2)
 g<-graph16(d,list(worlds=w,kernels=k,demand=A$demand),ca,path_ids,"hidden")
 st<-lapply(g$N,function(n)do.call(paste,c(n[setdiff(names(n),"path")],sep=":")))
 un<-lapply(st,unique);map<-Map(match,st,un);T<-vector("list",4)
 for(t in 1:4){
  z<-g$G[[t]];n<-g$N[[t]];E<-z$e;E$node<-z$a$node[E$a];E$action<-z$a$action[E$a];E$from<-map[[t]][E$node];E$to<-map[[t+1]][E$target]
  E$event<-sub("^[^:]+:","",E$label);E$skill<-n$skill[E$node]
  E$code<-match(paste(E$skill,E$action,E$event),CATS18);E$code[is.na(E$code)]<-0L
  cols<-c("from","to","action","event","skill","code","reward")
  # Each original history must possess the same edge set as its state.
  sig<-split(do.call(paste,c(E[cols],sep="|")),E$node)
  gate9(all(vapply(seq_along(sig),function(i)identical(sort(sig[[i]]),sort(sig[[match(map[[t]][i],map[[t]])]])),TRUE)),"M19_MARKOV_CORRESPONDENCE")
  e<-unique(E[cols]);T[[t]]<-lapply(seq_along(un[[t]]),function(j)split(e[e$from==j,],e$action[e$from==j]))
 }
 f<-g$F[,1];term<-f[match(un[[5]],st[[5]])];gate9(all(term[map[[5]]]==f),"M19_TERMINAL")
 list(T=T,F=term,n=lengths(un),hist=lengths(st))
}
nonapp19<-function(ac,event,skill,train,d){
 if(ac=="train")return(if(event=="success")train else 1-train)
 if(ac=="work"){r<-d$retain[match(skill,c("L","H"))];return(if(event=="stay")r else 1-r)}
 if(ac=="recover"){r<-d$dyn$recovery_success;return(if(event=="grant")r else 1-r)}
 1
}
# Utility optimal for known complete world. Each vector index is a fixed
# complete trajectory (or finite world); maximize independently at each
# sufficient state and period. In rectangular mode the single-index result
# optimistically chooses a *whole* endpoint kernel locally at each decision.
oracle19<-function(T,H,train,d,rect=FALSE){
 N<-if(rect)1L else nrow(H[[1]]);v<-lapply(T$F,function(x)rep(x,N))
 for(t in 4:1){
  nextv<-vector("list",length(T$T[[t]]))
  for(i in seq_along(nextv)){
   q<-T$T[[t]][[i]];best<-rep(-Inf,N)
   for(ac in names(q)){
    e<-q[[ac]]
    if(e$code[1]>0){
     x<-if(rect)rep(0,nrow(H[[t]]))else numeric(N)
     for(j in seq_len(nrow(e)))x<-x+H[[t]][,e$code[j]]*(e$reward[j]+v[[e$to[j]]])
     if(rect)x<-max(x)
    }else{
     x<-numeric(N)
     for(j in seq_len(nrow(e)))x<-x+nonapp19(ac,e$event[j],e$skill[j],train,d)*(e$reward[j]+v[[e$to[j]]])
    }
    best<-pmax(best,x)
   }
   nextv[[i]]<-best
  }
  v<-nextv
 }
 gate9(length(v)==1L&&all(is.finite(v[[1]])),"M19_ORACLE")
 v[[1]]
}
oracle_group19<-function(T,b,idx,train,d){
 ans<-numeric(nrow(idx))
 for(k in seq.int(1,nrow(idx),by=BLOCK19)){
  j<-k:min(nrow(idx),k+BLOCK19-1L)
  H<-lapply(1:4,function(t)b$H[[t]][idx[j,t],,drop=FALSE])
  ans[j]<-oracle19(T,H,train,d)
 };ans
}
stop19<-function(d,ca) d$dyn$stop_reward+sum(ca$outside_reward*d$dyn$discount^(1:3))+d$dyn$terminal_outside*d$dyn$discount^4
