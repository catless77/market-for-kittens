solve29<-function(x,dest,panel=NULL,context=NULL){
 y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();O<-pref28();anchors<-anchors28();reg<-regimes23()
 priorQ<-rd11("baseline/m28/expected","queries");priorR<-rd11("baseline/m28/expected","rules");priorS<-rd11("baseline/m28/expected","support");priorM<-rd11("baseline/m28/expected","master")
 if(!is.null(panel))gate9(length(panel)==1&&panel%in%D$panel,"M29_PANEL")
 if(!is.null(context))gate9(length(context)==1&&context%in%D$context_id,"M29_CONTEXT")
 Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",D);put("preference_design",O);put("anchors",anchors);put("budget",budget29());put("regimes",reg);put("coverage",data.frame(finite=sum(!startsWith(original$ids,"closure:")),closure=sum(startsWith(original$ids,"closure:")),total=length(original$ids),groups=nrow(y$B$worlds)))
 for(di in which((is.null(panel)|D$panel%in%panel)&(is.null(context)|D$context_id%in%context))){
  ca<-D[di,];id<-ca$context_id;sp<-ca$support;rs<-regset23(sp,reg);B<-bank26(original,ca)
  master<-NULL
  append<-function(r,world){
   z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
   if(is.null(master))master<<-z else{master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)}
  }
  seed<-unique(priorM$environment[priorM$context_id==id]);for(e in seed)append(sub("[|].*$","",e),sub("^[^|]+[|]","",e))
  put("master",data.frame(context_id=id,environment=seed))
  m0<-list(worlds=master$worlds[1:2,],kernels=master$kernels[master$kernels$environment%in%master$worlds$environment[1:2],],demand=master$demand)
  tpl<-graph27(d,m0,ca,y$ids,"hidden");g<-graph27(d,master,ca,y$ids,"hidden")
  gate9(identical(g$env,seed)&&identical(lapply(g$N,function(n)sort(n$path)),lapply(tpl$N,function(n)sort(n$path))),"M29_TREE")
  put("tree",data.frame(context_id=id,t=0:ca$H,histories=vapply(g$N,nrow,1L)))
  p<-policybank29(g);bs<-finite<-searches<-list()
  q0<-priorQ[priorQ$context_id==id,];gate9(identical(q0$preference_id,O$preference_id),"M29_PRIOR_SCOPE")
  # Freeze every deterministic constituent of each selected M28 witness.
  for(i in seq_len(nrow(q0))){
   q<-q0[i,];s<-priorS[priorS$run_id==q$witness_run,];ids<-character()
   for(j in seq_len(nrow(s))){
    r<-priorR[priorR$run_id==q$witness_run&priorR$column==s$column[j],];k<-register29(p,rule29(g,r),"M28_CONSTITUENT");ids<-c(ids,k)
    put("prior_constituents",data.frame(context_id=id,query_id=q$query_id,witness_run=q$witness_run,column=s$column[j],lambda=s$lambda[j],policy_id=k))
   }
   finite[[q$preference_id]]<-unique(ids);bs[[q$preference_id]]<-target28(id,q$preference_id,anchors)
  }
  stopid<-newprice29(p,numeric(ncol(p$V)),list(root="stop"),"STOP_SEED")$id
  for(i in seq_len(nrow(q0))){
   q<-q0[i,];s<-search29(p,bs[[q$preference_id]],ca$cap,q$lower,q$query_id);searches[[q$preference_id]]<-s
   key<-data.frame(context_id=id,query_id=q$query_id)
   put("nodes",tag11(key,s$nodes));if(nrow(s$support))put("node_support",tag11(key,s$support));if(nrow(s$dual))put("node_dual",tag11(key,s$dual))
   cat("search",q$query_id,ca$panel,ca$cash,sp,"solved",sum(s$nodes$processed_order>0),"leaves",sum(s$nodes$status!="BRANCHED"),"lower",sprintf("%.8g",s$lower),"policies",nrow(p$V),"numeric",sum(s$nodes$status=="NUMERIC_OPEN"),"\n");flush.console()
  }
  full<-list()
  replay<-function(k,source){
   if(k%in%names(full))return(invisible(NULL))
   rules<-cbind(column=k,p$rules[[k]]);sup<-data.frame(column=k,lambda=1);exall<-list();m<-matrix11(p$V[k,],g)
   for(j in seq_along(rs)){
    r<-rs[j];v<-eval27(tpl,B,reg[match(r,reg$regime),],rules,sup,y$B$worlds$train_success,d$retain,d$dyn$recovery_success,ca$rho)
    ix<-vapply(metrics27,function(k)if(k%in%min27)which.min(v$v[,k])else which.max(v$v[,k]),1L)
    exall[[j]]<-setNames(v$v[cbind(ix,seq_along(metrics27))],metrics27)
    i0<-which(startsWith(g$env,paste0(r,"|")));ix0<-match(sub("^[^|]+[|]","",g$env[i0]),B$ids)
    gate9(!anyNA(ix0)&&max(abs(m[i0,metrics27,drop=FALSE]-v$v[ix0,,drop=FALSE]))<1e-9,"M29_MASTER_REPLAY")
    put("separation",data.frame(context_id=id,policy_id=k,regime=r,metric=metrics27,value=unname(exall[[j]]),world=B$ids[ix],mass_error=v$error,worlds=length(B$ids)))
   }
   ex<-bounds27(do.call(rbind,exall));full[[k]]<<-ex
   put("full_evaluation",cbind(data.frame(context_id=id,policy_id=k,replay_order=length(full),source=source,feasible=unname(ex["D"])<=ca$cap+EPS22),as.data.frame(as.list(ex))))
   cat("replay",id,k,source,"D",sprintf("%.5f",ex["D"]),"\n");flush.console()
  }
  # The restricted metric minima give a candidate lower bound; a cap
  # violation on any master world excludes it. Full replay tightens it.
  screen<-function(ids,b){
   bind9(lapply(ids,function(k){
    checked<-k%in%names(full);G<-if(checked)full[[k]]else p$G[[k]];ok<-unname(G["D"])<=ca$cap+EPS22;loss<-regret28(G,b)
    data.frame(policy_id=k,checked_full=checked,eligible=ok,lower=unname(loss["lower"]),upper=if(checked&&ok)unname(loss["upper"])else NA_real_)
   }))
  }
  improve<-function(ids,b,limit,source){
   for(i in seq_len(limit)){
    z<-screen(ids,b);pending<-z[z$eligible&!z$checked_full,];known<-z[z$eligible&z$checked_full,]
    if(!nrow(pending))break
    hi<-if(nrow(known))min(known$upper)else Inf
    j<-which.min(pending$lower)
    if(pending$lower[j]>=hi-TOL24)break
    replay(pending$policy_id[j],source)
   }
  }
  for(pid in O$preference_id){
   improve(finite[[pid]],bs[[pid]],length(finite[[pid]]),paste(pid,"FINITE",sep=":"))
   z<-screen(finite[[pid]],bs[[pid]]);gate9(any(z$eligible&z$checked_full),"M29_FINITE_WITNESS")
  }
  for(pid in O$preference_id)improve(names(p$rules),bs[[pid]],REPLAY29,paste(pid,"SEARCH",sep=":"))
  # A feasibility fallback is unnecessary if the verified prior pure
  # constituents were feasible, but the explicit stop rule stays in the pool.
  for(i in seq_len(nrow(q0))){
   q<-q0[i,];pid<-q$preference_id;b<-bs[[pid]];s<-searches[[pid]];z<-screen(names(p$rules),b);z$finite_constituent<-z$policy_id%in%finite[[pid]]
   good<-z[z$eligible&z$checked_full,];f<-z[z$finite_constituent&z$eligible,];fg<-f[f$checked_full,]
   gate9(nrow(good)>0&&nrow(fg)>0,"M29_FEASIBLE_WITNESS")
   w<-good[which.min(good$upper),];fw<-fg[which.min(fg$upper),];fl<-min(f$lower);lo<-s$lower;hi<-w$upper;fu<-fw$upper
   gate9(lo<=hi+TOL24&&fl<=fu+TOL24&&hi<=fu+TOL24,"M29_NESTING")
   gap<-hi-lo;status<-if(gap<=TOL24)"CLOSED_NUMERIC"else"BOUNDED"
   G<-full[[w$policy_id]];put("candidate_screen",tag11(data.frame(context_id=id,query_id=q$query_id),z))
   put("queries",cbind(data.frame(context_id=id,query_id=q$query_id,preference_id=pid,mixed_lower=q$lower,mixed_upper=q$upper,det_lower=lo,det_upper=hi,det_gap=gap,randomization_cost_lower=max(0,lo-q$upper),randomization_cost_upper=max(0,hi-q$lower),finite_lower=fl,finite_upper=fu,finite_gap=fu-fl,finite_gain_lower=max(0,fl-hi),finite_gain_upper=max(0,fu-lo),witness_policy=w$policy_id,finite_witness=fw$policy_id,first_action=p$rules[[w$policy_id]]$action[1],rule_count=nrow(p$rules[[w$policy_id]]),mixed_support=sum(priorS$run_id==q$witness_run),nodes_processed=sum(s$nodes$processed_order>0),nodes_total=nrow(s$nodes),open_budget=sum(s$nodes$status=="OPEN_BUDGET"),numeric_open=sum(s$nodes$status=="NUMERIC_OPEN"),phase_bounded=sum(s$nodes$phase_status%in%c("DUPLICATE_BOUND","PRICE_LIMIT_BOUND")),status=status),as.data.frame(as.list(G))))
   cat("result",q$query_id,"det",sprintf("%.8g",lo),sprintf("%.8g",hi),"finite",sprintf("%.8g",fl),sprintf("%.8g",fu),status,"\n");flush.console()
  }
  for(k in names(p$rules)){
   put("policy_catalog",cbind(data.frame(context_id=id,policy_id=k,source=p$source[match(k,names(p$rules))],first_action=p$rules[[k]]$action[1],rule_count=nrow(p$rules[[k]])),as.data.frame(as.list(p$G[[k]]))))
   put("policy_rules",tag11(data.frame(context_id=id,policy_id=k),p$rules[[k]]))
  }
  rm(g,tpl,p,master);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
