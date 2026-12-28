# Read-only extraction and replay of selected *saved* deterministic II-M27 columns.
# No solver, no replay of all worlds, no new policy generation.
args<-commandArgs(TRUE);stopifnot(length(args)==2)
repo<-normalizePath(args[1]);out<-normalizePath(args[2],mustWork=FALSE)
dir.create(out,recursive=TRUE,showWarnings=FALSE)
setwd(file.path(repo,"paper-II","II-M27"))
options(warn=2,digits=17)
source("R/design27.R")
x<-read20()
d<-x$X$d
src<-x$A
D<-read.csv("expected/design.csv");Q<-read.csv("expected/queries.csv")
R<-read.csv("expected/rules.csv");S<-read.csv("expected/support.csv")
# Predeclared action coverage: stop/outside; training/wait; build/evidence/bridge;
# hold-duration recovery; rebound-duration recovery. Columns may belong to a mixture,
# not individually satisfy the archived risk cap.
select<-data.frame(run=c("d02:o03:01","d09:o08:01","d08:o02:01","d25:o08:01","d31:o08:01"),
  column=c("c0008","c0011","c0005","c0010","c0014"))
worlds<-data.frame(regime=c("r000","r111"),world=c("frozen:flat:p01:w001","worker_first:middle:p05:w003"))
parts<-list(cases=list(),kernels=list(),rules=list(),paths=list(),totals=list())
put<-function(n,z){parts[[n]][[length(parts[[n]])+1L]]<<-z}
for(i in seq_len(nrow(select))){
 rid<-select$run[i];col<-select$column[i]
 q<-Q[Q$witness_run==rid,];stopifnot(nrow(q)==1)
 ca<-D[D$context_id==q$context_id,];stopifnot(nrow(ca)==1,ca$support=="joint")
 rule<-R[R$run_id==rid&R$column==col,]
 support<-S[S$run_id==rid&S$column==col,]
 stopifnot(nrow(rule)>0,nrow(support)==1,support$lambda>0)
 # The predecessor graph constructor expects >=2 worlds (sapply shape).
 # Both named environments are materialized once in the same graph.
 selected<-lapply(seq_len(nrow(worlds)),function(j){
  w<-worlds$world[j];rg<-worlds$regime[j]
  W<-src$worlds[src$worlds$scenario==ca$scenario&src$worlds$environment==w,]
  K<-src$kernels[src$kernels$scenario==ca$scenario&src$kernels$environment==w,]
  stopifnot(nrow(W)==1,nrow(K)==16,W$feedback_id!="closure")
  extend26(transform23(list(worlds=W,kernels=K,demand=src$demand),regimes23()[regimes23()$regime==rg,],TRUE),ca)
 })
 A<-list(worlds=do.call(rbind,lapply(selected,`[[`,"worlds")),
         kernels=do.call(rbind,lapply(selected,`[[`,"kernels")),demand=selected[[1]]$demand)
 g<-graph27(d,A,ca,A$worlds$path_id,"hidden")
 C<-context16(d,A,ca,A$worlds$path_id)
 for(j in seq_len(nrow(worlds))){
  id<-sprintf("b%02d",2*(i-1)+j)
  w<-worlds$world[j];rg<-worlds$regime[j]
  wi<-match(paste(rg,w,sep="|"),g$env);stopifnot(!is.na(wi))
  put("cases",data.frame(case=id,context=ca$context_id,run=rid,column=col,mixture_weight=support$lambda,
    regime=rg,world=w,H=ca$H,cash=ca$cash,rho=ca$rho,tail=ca$tail,
    train=C$a$train_success[wi],ret_L=d$retain[1]*C$w$retention_factor[wi],ret_H=d$retain[2]*C$w$retention_factor[wi],
    recovery=C$a$recovery_success))
  k<-A$kernels[A$kernels$t<=ca$H& A$kernels$environment==g$env[wi], c("t","skill","action","hire","flag","reject")]
  put("kernels",cbind(case=id,k))
  put("rules",cbind(case=id,rule[,c("t","path","status","skill","ready","node_cash","ever","used","probed","spell","first_hire","career_periods","action")]))
  active<-1L;cum<-0
  for(t in seq_len(g$H)){
    n<-g$N[[t]];s<-g$G[[t]];rr<-rule[rule$t==t,]
    stopifnot(setequal(rr$path,n$path[active]))
    rr<-rr[match(n$path[active],rr$path),]
    stopifnot(all(rr$status==n$status[active]),all(rr$skill==n$skill[active]),
      all(rr$node_cash==n$cash[active]),all(rr$ready==n$ready[active]),
      all(rr$ever==n$ever[active]),all(rr$used==n$used[active]),
      all(rr$spell==n$spell[active]),all(rr$first_hire==n$first_hire[active]),
      all(rr$career_periods==n$career_periods[active]))
    ac<-s$lookup[cbind(active,match(rr$action,ACTION11))];stopifnot(all(ac>0))
    edges<-s$e[s$e$a%in%ac,]
    cum<-cum[match(s$a$node[edges$a],active)]+edges$reward
    active<-edges$target
    z<-g$N[[t+1]][active,]
    put("paths",data.frame(case=id,t=t,path=z$path,status=z$status,skill=z$skill,
      ready=z$ready,cash=z$cash,ever=z$ever,used=z$used,spell=z$spell,
      first_hire=z$first_hire,career_periods=z$career_periods,
      mass=g$M[[t+1]][active,wi],discounted_flow=cum))
  }
  F<-g$F[active,,drop=FALSE];M<-g$M[[g$H+1]][active,wi];stopifnot(abs(sum(M)-1)<1e-10)
  v<-colSums(F*M);names(v)<-MET11;v["U"]<-v["U"]+sum(cum*M)
  put("totals",data.frame(case=id,as.list(v[c("E","J","C","T","D","U","X","R","L")])))
  cat("PASS frozen column",id,rid,col,rg,w,"terminal paths",length(active),"\n")
 }
}
for(n in names(parts))write.csv(do.call(rbind,parts[[n]]),file.path(out,paste0(n,".csv")),row.names=FALSE)
# Freeze exact economic primitives from the actual source values.
a<-d$dyn
p<-data.frame(key=c("discount","wait_reward","train_reward","build_reward","basic_cost","evidence_cost","worker_flag","wage","worker_separation","stop_reward","default_loss","distress_loss","recovery_loss","terminal_distress","terminal_outside","terminal_job","terminal_skill","terminal_evidence","train_tokens","build_tokens","basic_tokens","evidence_tokens","stop_tokens","work_net","outside_net","recovery_grant"),
 value=c(a$discount,a$wait_reward,a$train_reward,a$build_reward,d$a$effort[d$a$action=="basic"],d$slices$cost[1],d$p$worker_flag,d$p$wage,d$p$worker_separation,a$stop_reward,a$default_loss,a$distress_loss,a$recovery_loss,a$terminal_distress,a$terminal_outside,a$terminal_job,a$terminal_skill,a$terminal_evidence,2,a$build_tokens,a$basic_tokens,a$evidence_tokens,a$stop_tokens,a$work_net,a$outside_net,a$recovery_grant))
write.csv(p,file.path(out,"primitives.csv"),row.names=FALSE)
