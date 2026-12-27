# Frozen M12 queue and M11 dynamic solvers; no predecessor modification.
source("baseline/m12/R/design.R")
read13<-function(){
  d<-read11("baseline/m11/config")
  D<-read.csv("config/contexts.csv",stringsAsFactors=FALSE);P<-read.csv("config/parameters.csv",stringsAsFactors=FALSE)
  gate9(identical(names(D),c("context_id","panel","scenario","cash","H","outside_reward","train_tokens","signal_accuracy","probe_fee"))&&identical(names(P),c("parameter_id","train_success","pass_scale")),"M13_DESIGN_SCHEMA")
  gate9(nrow(D)==30&&!anyDuplicated(D$context_id)&&!anyDuplicated(key9(D,setdiff(names(D),"context_id")))&&all(D$scenario%in%d$sc$scenario)&&all(D$H==4)&&all(D$cash%in%c(4,6))&&all(D$train_tokens%in%1:3)&&all(D$signal_accuracy==.8)&all(D$probe_fee==.03),"M13_CONTEXT")
  gate9(nrow(P)==6&&!anyDuplicated(P$parameter_id)&&!anyDuplicated(key9(P,c("train_success","pass_scale")))&&all(P$train_success%in%c(.35,.65,.9))&&all(P$pass_scale%in%c(.75,1)),"M13_PARAMETERS")
  list(d=d,D=D,P=P)
}
# Reconstruct the frozen stressed bank via M12's exact queue, then cross
# each original strategic environment with each persistent hidden parameter pair.
augment13<-function(d,B,P){
  world<-ker<-list()
  for(i in seq_len(nrow(P))){
    p<-P[i,];w<-B$base$worlds;w$base_environment<-w$environment;w$environment<-paste(p$parameter_id,w$environment,sep=":")
    world[[i]]<-cbind(w,parameter_id=p$parameter_id,train_success=p$train_success,pass_scale=p$pass_scale)
    k<-B$by_scale[[as.character(p$pass_scale)]];k$base_environment<-k$environment;k$environment<-paste(p$parameter_id,k$environment,sep=":")
    ker[[i]]<-cbind(k,parameter_id=p$parameter_id,train_success=p$train_success,pass_scale=p$pass_scale)
  }
  W<-bind9(world);K<-bind9(ker)
  gate9(nrow(W)==nrow(B$base$worlds)*nrow(P)&&nrow(K)==4*nrow(W)&&!anyDuplicated(key9(W,c("scenario","environment"))),"M13_AUGMENT")
  # Single predeclared opportunity-class cut per original market across the
  # ENTIRE joint bank, unchanged across every disclosure partition.
  cut<-bind9(lapply(unique(W$scenario),function(sc){h<-K$hire[K$scenario==sc&K$skill=="L"&K$action=="basic"];data.frame(scenario=sc,threshold=(min(h)+max(h))/2,min_hire=min(h),max_hire=max(h))}))
  list(worlds=W,kernels=K,thresholds=cut)
}
groups13<-function(P){
  z<-list(hidden=as.character(P$parameter_id))
  for(k in sort(unique(P$train_success)))z[[paste0("train_",formatC(k,format="f",digits=2))]]<-P$parameter_id[P$train_success==k]
  for(k in sort(unique(P$pass_scale)))z[[paste0("screen_",formatC(k,format="f",digits=2))]]<-P$parameter_id[P$pass_scale==k]
  for(k in P$parameter_id)z[[paste0("both_",k)]]<-k
  z
}
disclosure13<-function(g)if(g=="hidden")"hidden"else sub("_.*$","",g)
modes13<-function(g)if(g=="hidden")c("none","probe","free")else"none"
menus13<-function(g,mode)if(g=="hidden"&&mode=="none")MENUS11 else c("full","full_no_exit")
prefix13<-function(ca,group,mode=NULL,menu=NULL){
  p<-cbind(ca[c("context_id","scenario","cash")],group=group,disclosure=disclosure13(group))
  if(!is.null(mode))p$information<-mode
  if(!is.null(menu))p$menu<-menu
  p
}
graph13<-function(d,A,ca,params,mode){
  sc<-ca$scenario;w<-A$worlds[A$worlds$scenario==sc&A$worlds$parameter_id%in%params,]
  k<-A$kernels[A$kernels$scenario==sc&A$kernels$parameter_id%in%params,]
  # Discrete probabilities vary by hidden environment; rewards, costs,
  # horizon and all state transitions following a named event are public.
  # M11 event vectors already accept one probability per environment.
  d$dyn<-as.list(d$dyn)
  for(n in c("H","outside_reward","train_tokens","signal_accuracy","probe_fee"))d$dyn[[n]]<-ca[[n]]
  d$dyn$train_success<-w$train_success
  d$dyn$high_threshold<-A$thresholds$threshold[match(sc,A$thresholds$scenario)]
  gate9(length(d$dyn$train_success)==nrow(w)&&all(d$dyn$train_success>0&d$dyn$train_success<1),"M13_HIDDEN_TRANSITION")
  make_graph11(d,list(worlds=w,kernels=k),sc,ca$cash,mode)
}
membership13<-function(A,P){
  Z<-groups13(P)
  bind9(lapply(names(Z),function(g){
    w<-A$worlds[A$worlds$parameter_id%in%Z[[g]],c("scenario","environment","parameter_id")]
    cbind(w,group=g,disclosure=disclosure13(g))
  }))
}
# Exact restricted master via row generation. Keep the frozen dense simplex
# as solver for every relaxation, and lift the dual by zero on omitted rows.
# The predecessor outer column generation still certifies the full policy space.
small_lp_dense13<-small_lp
LP13stats<-new.env(parent=emptyenv());LP13stats$calls<-0L;LP13stats$rounds<-0L;LP13stats$max_active<-0L
small_lp<-function(A0,b0,c0){
  m<-nrow(A0);LP13stats$calls<-LP13stats$calls+1L
  if(m<=30){LP13stats$rounds<-LP13stats$rounds+1L;LP13stats$max_active<-max(LP13stats$max_active,m);return(small_lp_dense13(A0,b0,c0))}
  # Ensure any positive-objective auxiliary has at least one upper row.
  pos<-which(c0>0);start<-1L
  for(j in pos){i<-which(A0[-1,j]>0);gate9(length(i)>0,"M13_MASTER_BOUNDED");start<-union(start,i[1]+1L)}
  active<-sort(unique(c(start,2L)))
  for(it in seq_len(m)){
    z<-small_lp_dense13(A0[active,,drop=FALSE],b0[active],c0)
    LP13stats$rounds<-LP13stats$rounds+1L;LP13stats$max_active<-max(LP13stats$max_active,length(active))
    gate9(z$status=="OPTIMAL","M13_RELAXATION")
    r<-as.vector(A0%*%z$x)-b0
    bad<-setdiff(which(r>1e-10),active)
    if(length(bad)){active<-sort(union(active,head(bad[order(-r[bad],bad)],4)));next}
    y<-numeric(m);y[active]<-z$y
    gap<-sum(y*b0)-sum(z$x*c0);rc<-c0-as.vector(crossprod(y,A0))
    gate9(abs(r[1])<=1e-7&&all(r[-1]<=1e-7)&&all(y[-1]>=-1e-7)&&all(z$x>=-1e-7)&&max(rc)<=1e-7&&abs(gap)<=1e-7,"M13_FULL_MASTER_CERT")
    z$y<-y;z$dual<-sum(y*b0);z$gap<-gap;z$max_primal<-max(c(abs(r[1]),r[-1],0));z$max_rc<-max(rc)
    return(z)
  }
  stop("M13_MASTER_ROW_LIMIT",call.=FALSE)
}
# Replay a previously optimized group's policy rules over the full joint
# graph. No invented off-support continuation; fail if a reached history has
# no rule. Reject duplicate rules, state mismatch, or unavailable action.
transfer13<-function(g,r,menu){
  gate9(!anyDuplicated(key9(r,c("t","path"))),"M13_TRANSFER_DUP")
  active<-seq_len(nrow(g$N[[1]]));ch<-vector("list",g$H)
  for(t in seq_len(g$H)){
    z<-g$G[[t]];n<-g$N[[t]];q<-r[r$t==t,];idx<-match(n$path[active],q$path)
    gate9(!anyNA(idx)&&setequal(n$path[active],q$path),"M13_TRANSFER_COVERAGE")
    q<-q[idx,,drop=FALSE];state<-n[active,];names(state)[names(state)=="cash"]<-"node_cash"
    gate9(all(vapply(names(state),function(k)all(state[[k]]==q[[k]]),logical(1))),"M13_TRANSFER_STATE")
    a<-z$lookup[cbind(active,match(q$action,ACTION11))]
    gate9(!anyNA(a)&&all(a>0)&&all(mask11(q$action,menu)),"M13_TRANSFER_ACTION")
    ch[[t]]<-integer(nrow(n));ch[[t]][active]<-a
    active<-z$e$target[z$e$a%in%a]
  }
  eval11(g,ch,menu)
}
