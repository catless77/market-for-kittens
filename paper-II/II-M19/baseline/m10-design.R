source("R/design-m09.R")
source("R/queue-m09.R")
I10<-c(4,8);E10<-c(3,7);B10<-c(2,6)
INC10<-ACT9[ACTIVE9]=="inaccurate";EV10<-ACT9[ACTIVE9]=="evidence"
rd10<-function(conf="config"){
  d<-read9(conf);d$worlds<-rd9(conf,"worlds");d$lambda<-rd9(conf,"retention_scale")$lambda;f<-rd9(conf,"frontier");gate9(nrow(f)==1&&identical(names(f),c("cost_min","cost_max")),"M10_FRONTIER");d$domain<-as.numeric(f[1,]);d$samples<-rd9(conf,"samples")$cost
  flags<-c("priority_neutral","exposure_equal","intake_equal","strict_fast","strict_cheap","screen_parity")
  gate9(identical(names(d$worlds),c("world",flags))&&nrow(d$worlds)>0&&!anyDuplicated(d$worlds$world)&&all(as.matrix(d$worlds[flags])%in%0:1)&&all(nzchar(d$worlds$world))&&sum(d$worlds$world=="baseline")==1&&all(as.matrix(d$worlds[d$worlds$world=="baseline",flags])==0),"M10_WORLD")
  gate9(length(d$lambda)>0&&nonneg9(d$lambda)&&!anyDuplicated(d$lambda)&&all(diff(d$lambda)>0),"M10_LAMBDA")
  gate9(length(d$domain)==2&&nonneg9(d$domain)&&d$domain[1]<d$domain[2]&&all(round(d$domain,10)==d$domain)&&length(d$samples)>0&&all(diff(d$samples)>0)&&all(d$samples>=d$domain[1]&d$samples<=d$domain[2]),"M10_COST")
  gate9(length(unique(d$g$eval_tokens[d$g$technology=="light"]))==1&&length(unique(d$g$eval_cost[d$g$technology=="light"]))==1,"M10_LIGHT_REFERENCE")
  gate9(all(retain10(d,1)[INC10]<=retain10(d,1)[EV10]),"M10_BASE_RETENTION_ORDER")
  for(l in d$lambda)gate9(prob9(retain10(d,l)),"M10_RETENTION")
  d
}
retain10<-function(d,l){
  z<-d$r$retention[match(AC9,paste(d$r$type,d$r$action,sep="_"))]
  z[INC10]<-z[EV10]-l*(z[EV10]-z[INC10]);z
}
# One perturbation at a time; weights, submissions, intake workload and strict
# per-assessment cost/time are distinct primitives. All worlds keep E/I weight parity.
term10<-function(d,w,g){
  r<-g
  if(w$priority_neutral)r$priority<-1
  if(w$strict_fast&&r$technology=="strict")r$eval_tokens<-unique(d$g$eval_tokens[d$g$technology=="light"])[1]
  if(w$strict_cheap&&r$technology=="strict")r$eval_cost<-unique(d$g$eval_cost[d$g$technology=="light"])[1]
  t<-terms9(d,r);t$intake<-if(w$intake_equal)rep(1,6)else t$tickets
  exposure<-if(w$exposure_equal)rep(1,6)else t$tickets
  t$weight<-exposure*ifelse(EV10|INC10,r$priority,1)
  if(w$screen_parity){t$pass[INC10]<-t$pass[EV10];t$flag[INC10]<-t$flag[EV10]}
  t$effort[EV10]<-0
  t$eval_tokens<-r$eval_tokens;t$eval_cost<-r$eval_cost
  t$prod<-d$t$productivity[match(TYPE9[ACTIVE9],d$t$type)]
  t
}
# Canonical decimal convention: report bounds snapped to 1e-10 cost units
# (half step <=5e-11). Do not merge or discard small positive-length cells.
snap10<-function(x)round(x,10)
# Independent cost axis is continuous. All unilateral inequalities are affine
# with slope -1, 0 or +1. Outside and basic costs are kept fixed.
edges10<-function(M){
  key<-apply(M,1,paste,collapse=",");map<-setNames(seq_len(nrow(M)),key)
  z<-list()
  for(i in seq_len(nrow(M)))for(a in which(M[i,]>0))for(b in setdiff(if(a<=4)1:4 else 5:8,a)){
    x<-M[i,];x[a]<-x[a]-1;x[b]<-x[b]+1
    j<-unname(map[paste(x,collapse=",")]);gate9(!is.na(j),"M10_EDGE")
    z[[length(z)+1L]]<-c(i,j,a,b)
  }
  e<-as.data.frame(do.call(rbind,z));names(e)<-c("i","j","from","to")
  e$slope<-as.integer(e$from%in%E10)-as.integer(e$to%in%E10)
  e
}
