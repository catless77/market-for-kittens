# The frozen M12/M11 independently implemented forward-prefix queue,
# reference-probability history tree and global pricing auditor.
source("baseline/m12/tests/reference.R")
ref_design13<-function(){
  E<-readt("config","contexts");P<-readt("config","parameters")
  a<-c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26")
  make<-function(panel,o,t){z<-expand.grid(scenario=a,cash=c(4,6),H=4,outside_reward=o,train_tokens=t,signal_accuracy=.8,probe_fee=.03,stringsAsFactors=FALSE);cbind(panel=panel,z)}
  d<-bnd(list(make("factorial",c(0,.36),c(1,3)),make("central",.18,2)))
  check(identical(names(E),c("context_id",names(d)))&&identical(E$context_id,sprintf("j%03d",seq_len(nrow(E)))),"REF_M13_CONTEXT_SCHEMA")
  compare(E[names(d)],d,names(d),"REF_M13_CONTEXT_COVERAGE")
  q<-expand.grid(train_success=c(.35,.65,.90),pass_scale=c(.75,1),stringsAsFactors=FALSE)
  q<-cbind(parameter_id=sprintf("p%02d",seq_len(nrow(q))),q)
  compare(P,q,"parameter_id","REF_M13_PARAM_COVERAGE")
  list(D=E,P=P)
}
ref_augment13<-function(B,P){
  # Cartesian join; preserve full base key rather than recomputing or
  # selecting environments using the new parameters.
  w<-merge(P,transform(B$base$worlds,base_environment=environment),by=NULL)
  w$environment<-paste(w$parameter_id,w$base_environment,sep=":")
  w<-w[order(match(w$parameter_id,P$parameter_id),match(keys(w,c("scenario","base_environment")),keys(transform(B$base$worlds,base_environment=environment),c("scenario","base_environment")))),]
  k<-merge(P,transform(B$kernels,base_environment=environment),by="pass_scale")
  k$environment<-paste(k$parameter_id,k$base_environment,sep=":")
  cut<-bnd(lapply(unique(w$scenario),function(s){h<-range(k$hire[k$scenario==s&k$skill=="L"&k$action=="basic"]);data.frame(scenario=s,threshold=mean(h),min_hire=h[1],max_hire=h[2])}))
  list(worlds=w,kernels=k,thresholds=cut)
}
ref_groups13<-function(P){
  z<-list(hidden=P$parameter_id)
  t<-split(P$parameter_id,sprintf("train_%.2f",P$train_success));s<-split(P$parameter_id,sprintf("screen_%.2f",P$pass_scale))
  q<-setNames(as.list(P$parameter_id),paste0("both_",P$parameter_id))
  c(z,t,s,q)
}
ref_disclosure13<-function(g)if(g=="hidden")"hidden"else substr(g,1,regexpr("_",g)-1)
ref_modes13<-function(g)if(g=="hidden")c("none","probe","free")else"none"
ref_menus13<-function(g,m)if(g=="hidden"&&m=="none")c("basic","evidence","full","full_no_exit")else c("full","full_no_exit")
ref_prefix13<-function(c,g,m=NULL,menu=NULL){
  p<-cbind(c[c("context_id","scenario","cash")],group=g,disclosure=ref_disclosure13(g))
  if(!is.null(m))p$information<-m
  if(!is.null(menu))p$menu<-menu
  p
}
ref_membership13<-function(A,P){
  w<-A$worlds;g<-ref_groups13(P)
  bnd(lapply(names(g),function(n){
    x<-w[w$parameter_id%in%g[[n]],c("scenario","environment","parameter_id")]
    cbind(x,group=n,disclosure=ref_disclosure13(n))
  }))
}
ref_graph13<-function(d,A,ca,params,mode){
  sc<-ca$scenario;w<-A$worlds[A$worlds$scenario==sc&A$worlds$parameter_id%in%params,]
  k<-A$kernels[A$kernels$scenario==sc&A$kernels$parameter_id%in%params,]
  dyn<-as.list(d$dyn)
  dyn$H<-ca$H;dyn$outside_reward<-ca$outside_reward;dyn$train_tokens<-ca$train_tokens
  dyn$signal_accuracy<-ca$signal_accuracy;dyn$probe_fee<-ca$probe_fee
  dyn$train_success<-w$train_success;dyn$high_threshold<-A$thresholds$threshold[match(sc,A$thresholds$scenario)]
  d$dyn<-dyn
  C<-ref_context(d,list(worlds=w,kernels=k),sc)
  # A single common threshold, not the group's own relative threshold.
  check(length(C$sig)==nrow(w),"REF_M13_SIGNAL_DOMAIN")
  ref_graph11(d,C,ca$cash,mode)
}
