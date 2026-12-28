# Matched finer-unit participation diagnostics: H3 or H5-hold cash 3, E target; same 2,457,504 worlds.
# First row is exact rescaling; second varies all three key ledger primitives. Rewards and kernels held fixed.
args<-commandArgs(TRUE);stopifnot(length(args)%in%c(2,3));context<-if(length(args)==3)args[3]else"d02";stopifnot(context%in%c("d02","d14"));orig<-normalizePath(args[1]);out<-normalizePath(args[2],mustWork=FALSE);dir.create(out,recursive=TRUE,showWarnings=FALSE)
setwd(orig);source("R/design27.R")
x<-read20();y<-subset22(x,SC23,"full");original<-bank23(y);base_d<-x$X$d;D<-design27();base_ca<-D[D$context_id==context,];stopifnot(base_ca$H==if(context=="d02")3 else 5,base_ca$cash==3,base_ca$support=="joint")
B<-bank26(original,base_ca);reg<-regimes23();rs<-regset23(base_ca$support,reg)
# Row 1 changes only the units. Row 2 jointly alters key cash primitives; not one-factor identification.
design<-data.frame(case=c("rescaled","half_wait_apply_bridge"),lambda=6,beta=.85,terminal=1.15,cap=.1,scale=2,training=2,wait=c(1,.5),basic=c(1,.5),bridge=c(1,.5),bridge_gate=c(1,.5))
write.csv(design,file.path(out,"ledger-design.csv"),row.names=FALSE)
# Exact integer unit rescaling: every literal one-token wait/eligibility gate
# is changed together with all configured cash deltas; no time/reward change.
src<-readLines("R/graph27.R")
a1<-grep('add\\(U\\[n\\$cash\\[U\\]>=1\\],"wait"',src)
a2<-grep('add\\(U\\[n\\$cash\\[U\\]>=1\\],"bridge"',src)
stopifnot(length(a1)==1,length(a2)==1)
src[a1]<-sub(">=1",">=ca$wait_units",src[a1],fixed=TRUE)
src[a1]<-sub("delta=-1","delta=-ca$wait_units",src[a1],fixed=TRUE)
src[a2]<-sub(">=1",">=ca$bridge_gate_units",src[a2],fixed=TRUE)
a3<-grep('add\\(U\\[n\\$cash\\[U\\]==0\\],"default"',src);stopifnot(length(a3)==1)
# At fractional residual cash below one original token, no voluntary action can be funded; default applies.
src[a3]<-sub("==0","<ca$default_gate_units",src[a3],fixed=TRUE)
env<-new.env(parent=.GlobalEnv);eval(parse(text=src),env);graph_scaled<-env$graph27
res<-list();rounds<-list();audit<-list()
for(i in seq_len(nrow(design))){
 z<-design[i,];ca<-base_ca;d<-base_d;ca$cap<-z$cap;ca$scale<-z$scale
 d$dyn$discount<-z$beta;d$dyn$terminal_job<-z$terminal
 ca$cash<-base_ca$cash*z$scale;ca$train_tokens<-z$training*z$scale;ca$bridge_net<-z$bridge*z$scale;ca$wait_units<-z$wait*z$scale;ca$bridge_gate_units<-z$bridge_gate*z$scale;ca$default_gate_units<-min(ca$wait_units,ca$bridge_gate_units,z$basic*z$scale,z$scale)
 for(k in c("build_tokens","basic_tokens","evidence_tokens","work_net","stop_tokens","outside_net","recovery_grant"))d$dyn[[k]]<-d$dyn[[k]]*z$scale
 d$dyn$basic_tokens<-z$basic*z$scale
 a<-setNames(c(z$lambda/(1+z$lambda),0,0,0,1/(1+z$lambda)),c("E","J","C","T","U"))
 master<-NULL;append<-function(env){
  r<-sub("[|].*$","",env);world<-sub("^[^|]+[|]","",env)
  m<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
  if(is.null(master))master<<-m else{master$worlds<<-rbind(master$worlds,m$worlds);master$kernels<<-rbind(master$kernels,m$kernels)}
 }
 seed<-seed27("joint");for(e in seed)append(e)
 m0<-list(worlds=master$worlds[1:2,],kernels=master$kernels[master$kernels$environment%in%master$worlds$environment[1:2],],demand=master$demand)
 tpl<-graph_scaled(d,m0,ca,y$ids,"hidden")
 # Independent graph-level ledger correspondence across every actionable public history.
 # No scope change to rewards, probabilities, horizon or other cash costs.
 for(t in seq_len(tpl$H)) {
   n<-tpl$N[[t]];nn<-tpl$N[[t+1]];gg<-tpl$G[[t]];u<-which(n$status=="U")
   gates<-c(wait=ca$wait_units,basic=z$basic*z$scale,bridge=ca$bridge_gate_units)
   deltas<-c(wait=-ca$wait_units,basic=-z$basic*z$scale,bridge=ca$bridge_net)
   for(ac in names(gates)) {
      ix<-which(gg$a$action==ac);eligible<-u[n$cash[u]>=gates[ac]]
      stopifnot(setequal(gg$a$node[ix],eligible),!anyDuplicated(gg$a$node[ix]))
      e<-gg$e[gg$e$a%in%ix,];before<-n$cash[gg$a$node[e$a]];after<-nn$cash[e$target]
      stopifnot(all(after-before==deltas[ac]))
      audit[[length(audit)+1]]<-data.frame(case=z$case,t=t,action=ac,gate=gates[ac],delta=deltas[ac],eligible=length(eligible),branches=nrow(e),half_token_nodes=sum(before%%2==1))
   }
   ix<-which(gg$a$action=="default");stopifnot(setequal(gg$a$node[ix],u[n$cash[u]<ca$default_gate_units]))
   stopifnot(all(n$cash>=0),all(nn$cash>=0),all(u%in%gg$a$node))
 }

 lo<--Inf;hi<-Inf;best<-NULL
 for(round in seq_len(10)){
  g<-graph_scaled(d,master,ca,y$ids,"hidden");stopifnot(identical(lapply(g$N,function(n)sort(n$path)),lapply(tpl$N,function(n)sort(n$path))))
  p<-seed11(g,"flex");s<-phase27(p,spec27(g,a,ca$cap));sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
  rows<-list();exall<-list();v0<-matrix11(s$v,g)
  for(r in rs){
   m<-eval27(tpl,B,reg[reg$regime==r,],rules,sup,y$B$worlds$train_success,d$retain,d$dyn$recovery_success,ca$rho)
   ix<-vapply(metrics27,function(k)if(k%in%min27)which.min(m$v[,k])else which.max(m$v[,k]),1L)
   exall[[r]]<-setNames(m$v[cbind(ix,seq_along(metrics27))],metrics27)
   rows[[r]]<-data.frame(regime=r,metric=metrics27,world=B$ids[ix],value=unname(exall[[r]]),mass_error=m$error)
   kk<-which(startsWith(g$env,paste0(r,"|")));jj<-match(sub("^[^|]+[|]","",g$env[kk]),B$ids)
   stopifnot(!anyNA(jj),max(abs(v0[kk,metrics27,drop=FALSE]-m$v[jj,,drop=FALSE]))<1e-8)
  }
  ex<-bounds27(do.call(rbind,exall));sep<-do.call(rbind,rows);score<-score27(ex,a)
  if(ex["D"]<=ca$cap+1e-8&&score>lo){
    lo<-score;best<-ex;write.csv(rules,file.path(out,paste0(z$case,"-rules.csv")),row.names=FALSE)
    write.csv(sup,file.path(out,paste0(z$case,"-support.csv")),row.names=FALSE)
    write.csv(sep,file.path(out,paste0(z$case,"-extrema.csv")),row.names=FALSE)
  }
  hi<-min(hi,s$upper);stopifnot(lo<=hi+2e-7)
  rounds[[length(rounds)+1]]<-data.frame(case=z$case,round=round,master_worlds=g$W,candidate=score,D=ex["D"],lower=lo,upper=hi,gap=hi-lo)
  cat(z$case,round,"score",lo,hi,"D",ex["D"],"\n");flush.console()
  if(hi-lo<=2e-7)break
  ne<-character()
  for(k in c(names(a[a>0]),"D")){
    v<-sep[sep$metric==k,];j<-if(k=="D")which.max(v$value)else which.min(v$value)
    if((k=="D"&&v$value[j]>ca$cap+1e-8)||(k!="D"&&v$value[j]<s$G[k]-1e-8))ne<-c(ne,paste(v$regime[j],v$world[j],sep="|"))
  }
  ne<-setdiff(unique(ne),g$env);if(!length(ne))break
  for(e in ne)append(e)
 }
 stopifnot(!is.null(best))
 st<-stop26(d,ca);adv<-c((1+z$lambda)*lo-st,(1+z$lambda)*hi-st)
 res[[i]]<-cbind(z,as.data.frame(as.list(best)),lower=lo,upper=hi,gap=hi-lo,stop=st,adv_lower=adv[1],adv_upper=adv[2],classification=if(adv[1]>.001)"MATERIAL"else if(adv[2]<=.001)"WITHIN_MARGIN"else"OPEN",worlds=length(B$ids)*length(rs),status=if(hi-lo<=2e-7)"CLOSED_NUMERIC"else"BOUNDED")
 write.csv(do.call(rbind,res),file.path(out,"ledger-results.csv"),row.names=FALSE);write.csv(do.call(rbind,rounds),file.path(out,"ledger-rounds.csv"),row.names=FALSE)
}
r<-do.call(rbind,res);aa<-do.call(rbind,audit)
write.csv(aa,file.path(out,"ledger-graph-audit.csv"),row.names=FALSE)
b<-r[r$case=="rescaled",];stopifnot(abs(b$lower-if(context=="d02").071496855568017 else .0875126701314826)<2e-7,all(r$gap<=2e-7),all(r$worlds==2457504),sum(aa$half_token_nodes[aa$case=="rescaled"])==0,sum(aa$half_token_nodes[aa$case=="half_wait_apply_bridge"])>0)
print(r[,c("case","lower","upper","D","adv_lower","adv_upper","classification")]);print(aa);cat("PASS matched full-support finer-ledger experiment and graph gates/deltas.\n")
