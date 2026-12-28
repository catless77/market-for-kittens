solve30<-function(x,dest,panel=NULL,context=NULL){
 y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design27();O<-pref28();A0<-anchors28();reg<-regimes23()
 prior<-lapply(c("m27","m28","m29"),function(m){a<-paste0("baseline/",m,"/expected");if(m=="m29")list(q=rd11(a,"full_evaluation"),r=rd11(a,"policy_rules"))else list(q=rd11(a,"queries"),r=rd11(a,"rules"),s=rd11(a,"support"))});names(prior)<-c("M27","M28","M29")
 priorM<-rd11("baseline/m29/expected","master")
 if(!is.null(panel))gate9(panel%in%D$panel,"M30_PANEL")
 if(!is.null(context))gate9(context%in%D$context_id,"M30_CONTEXT")
 Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 for(n in c("design","preference_design","vertex_design","question_design","cell_design","budget","regimes","coverage"))put(n,switch(n,design=D,preference_design=O,vertex_design=vertices30(),question_design=questions30(),cell_design=cells30(),budget=budget30(),regimes=reg,coverage=data.frame(finite=sum(!startsWith(original$ids,"closure:")),closure=sum(startsWith(original$ids,"closure:")),total=length(original$ids),groups=nrow(y$B$worlds))))
 for(di in which((is.null(panel)|D$panel%in%panel)&(is.null(context)|D$context_id%in%context))){
  ca<-D[di,];id<-ca$context_id;sp<-ca$support;rs<-regset23(sp,reg);B<-bank26(original,ca);seed<-unique(priorM$environment[priorM$context_id==id]);master<-NULL
  for(e in seed){
   r<-sub("[|].*$","",e);world<-sub("^[^|]+[|]","",e);z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
   if(is.null(master))master<-z else{master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels)}
  }
  put("master",data.frame(context_id=id,environment=seed))
  m0<-list(worlds=master$worlds[1:2,],kernels=master$kernels[master$kernels$environment%in%master$worlds$environment[1:2],],demand=master$demand)
  tpl<-graph27(d,m0,ca,y$ids,"hidden");g<-graph27(d,master,ca,y$ids,"hidden")
  gate9(identical(g$env,seed)&&identical(lapply(g$N,function(n)sort(n$path)),lapply(tpl$N,function(n)sort(n$path))),"M30_TREE")
  put("tree",data.frame(context_id=id,t=0:ca$H,histories=vapply(g$N,nrow,1L)))
  p<-policybank29(g);f<-candidatebank30(p);binding<-list()
  for(src in names(prior)){
   a<-prior[[src]];q0<-a$q[a$q$context_id==id,];if(src=="M29")q0<-q0[q0$feasible,]
   for(i in seq_len(nrow(q0))){
    q<-q0[i,]
    if(src=="M29"){ref<-sid<-q$policy_id;r<-a$r[a$r$context_id==id&a$r$policy_id==sid,];ids<-register29(p,rule29(g,r),src);m<-mix30(ids,1)}
    else{ref<-q$witness_run;sid<-q$query_id;s<-a$s[a$s$run_id==ref,];ids<-vapply(s$column,function(k)register29(p,rule29(g,a$r[a$r$run_id==ref&a$r$column==k,]),src),"");m<-mix30(ids,s$lambda)}
    k<-registermix30(f,m,setNames(as.numeric(q[metrics27]),metrics27),"PRIOR",paste(src,sid,sep=":"))
    binding[[length(binding)+1L]]<-data.frame(context_id=id,source=src,source_id=sid,witness_ref=ref,candidate_id=k)
   }
  }
  binding<-bind9(binding);put("prior_bindings",binding)
  lookup<-function(src,sid){k<-binding$candidate_id[binding$source==src&binding$source_id==sid];gate9(length(k)==1,"M30_BINDING");k}
  finite<-unique(binding$candidate_id[binding$source=="M29"]);gate9(length(finite)>0,"M30_FINITE")
  rootQ<-prior$M28$q[prior$M28$q$context_id==id,];getroot<-function(pid)rootQ[rootQ$preference_id==pid,]
  replay<-function(s,stage,source){
   m<-mix30(s$ids,s$lambda);j<-match(mixkey30(m),f$key);if(!is.na(j))return(list(id=names(f$G)[j],new=FALSE))
   rules<-bind9(lapply(m$policy_id,function(k)cbind(column=k,p$rules[[k]])));sup<-data.frame(column=m$policy_id,lambda=m$lambda);exall<-list();masterv<-matrix11(as.numeric(crossprod(m$lambda,p$V[m$policy_id,,drop=FALSE])),g);sep<-list()
   for(r in rs){
    v<-eval27(tpl,B,reg[match(r,reg$regime),],rules,sup,y$B$worlds$train_success,d$retain,d$dyn$recovery_success,ca$rho)
    ix<-vapply(metrics27,function(k)if(k%in%min27)which.min(v$v[,k])else which.max(v$v[,k]),1L)
    ex<-setNames(v$v[cbind(ix,seq_along(metrics27))],metrics27);exall[[r]]<-ex
    i0<-which(startsWith(g$env,paste0(r,"|")));ix0<-match(sub("^[^|]+[|]","",g$env[i0]),B$ids)
    gate9(!anyNA(ix0)&&max(abs(masterv[i0,metrics27,drop=FALSE]-v$v[ix0,,drop=FALSE]))<1e-9,"M30_MASTER_REPLAY")
    sep[[r]]<-data.frame(regime=r,metric=metrics27,value=unname(ex),world=B$ids[ix],mass_error=v$error,worlds=length(B$ids))
   }
   ex<-bounds27(do.call(rbind,exall));k<-registermix30(f,m,ex,stage,source);put("separation",tag11(data.frame(context_id=id,candidate_id=k),bind9(sep)))
   cat("replay",source,k,"D",sprintf("%.5f",ex["D"]),"\n");flush.console();list(id=k,new=TRUE)
  }
  save_solve<-function(s,kind,target,rp){
   sid<-paste(id,kind,target,sep=":");key<-data.frame(context_id=id,solve_id=sid)
   put("solves",cbind(key,data.frame(kind=kind,target=target,cap=s$spec$cap,payoff_primal=s$primal,payoff_upper=s$dual,price=s$price,pricing_gap=s$gap,iterations=s$it,phase_status=s$phase,replay_candidate=rp$id,replayed=rp$new),as.data.frame(as.list(s$G))))
   put("solve_support",tag11(key,data.frame(policy_id=s$ids,lambda=s$lambda)))
   put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
  }
  A<-vertices30();A$lower<-A$upper<-A$lp_upper<-A$convex_upper<-NA_real_;A$lower_candidate<-""
  for(i in 1:8){a<-A0[A0$context_id==id&A0$objective_id==A$objective_id[i],];A$lower[i]<-a$lower;A$upper[i]<-a$upper;A$lower_candidate[i]<-lookup("M27",a$query_id)}
  for(i in 9:16){
   a<-A[i,];b<-a;b$lower<-b$upper<-0;sid<-paste(id,"ANCHOR",a$objective_id,sep=":")
   s<-solve_lp30(p,b,ca$cap,sid);A$lp_upper[i]<-s$dual-K28;A$convex_upper[i]<-mean(A$upper[match(c(a$parent1,a$parent2),A$objective_id)]);A$upper[i]<-min(A$lp_upper[i],A$convex_upper[i])
   best<-best_anchor30(f,weights30(a),ca$cap);rp<-list(id="",new=FALSE)
   if(A$upper[i]-best$score>TOL24)rp<-replay(s,"ANCHOR",sid)
   save_solve(s,"ANCHOR",a$objective_id,rp)
  }
  for(i in 9:16){best<-best_anchor30(f,weights30(A[i,]),ca$cap,c("PRIOR","ANCHOR"));A$lower[i]<-best$score;A$lower_candidate[i]<-best$id}
  A$gap<-A$upper-A$lower;gate9(all(A$gap>=-TOL24)&&max(A$upper)+20/7<K28,"M30_ANCHOR_INTERVAL");A$status<-ifelse(A$gap<=TOL24,"CLOSED_NUMERIC","BOUNDED")
  put("anchors",tag11(data.frame(context_id=id),A))
  cells<-unique(cells30()[c("preference_id","question_id","answer","cell_id")]);S<-list()
  for(i in seq_len(nrow(cells))){
   c0<-cells[i,];b<-celltarget30(c0$cell_id,A);sid<-paste(id,"CELL",c0$cell_id,sep=":")
   s<-solve_lp30(p,b,ca$cap,sid);lo<-max(0,K28-s$dual);root<-getroot(c0$preference_id);best<-best_cell30(f,b,ca$cap);rp<-list(id="",new=FALSE)
   if(min(root$upper,best$upper)-lo>TOL24)rp<-replay(s,"POSTERIOR",sid)
   save_solve(s,"CELL",c0$cell_id,rp);S[[c0$cell_id]]<-lo
  }
  P<-list()
  for(i in seq_len(nrow(cells))){
   c0<-cells[i,];b<-celltarget30(c0$cell_id,A);root<-getroot(c0$preference_id);rb<-root_target30(c0$preference_id,A)
   best<-best_cell30(f,b,ca$cap);lo<-S[[c0$cell_id]];hi<-min(root$upper,best$upper);ign<-root$upper<best$upper;w<-if(ign)lookup("M28",root$query_id)else best$id
   fr<-best_cell30(f,rb,ca$cap,finite);fc<-best_cell30(f,b,ca$cap,finite);fi<-fr$upper<fc$upper
   gate9(lo<=hi+TOL24&&fc$lower<=min(fr$upper,fc$upper)+TOL24,"M30_POSTERIOR_INTERVAL")
   z<-cbind(data.frame(context_id=id,query_id=paste(id,c0$cell_id,sep=":")),c0,data.frame(root_lower=root$lower,root_upper=root$upper,lower=lo,upper=hi,gap=hi-lo,witness_candidate=w,upper_source=if(ign)"IGNORE"else"CANDIDATE",candidate_upper=best$upper,status=if(hi-lo<=TOL24)"CLOSED_NUMERIC"else"BOUNDED",finite_root_lower=fr$lower,finite_root_upper=fr$upper,finite_lower=fc$lower,finite_upper=min(fr$upper,fc$upper),finite_witness=if(fi)fr$id else fc$id,finite_upper_source=if(fi)"IGNORE"else"CANDIDATE"),as.data.frame(as.list(f$G[[w]])))
   P[[i]]<-z;put("posteriors",z)
   m<-f$mix[[w]];acts<-vapply(m$policy_id,function(k)p$rules[[k]]$action[1],"");for(act in sort(unique(acts)))put("first_actions",data.frame(context_id=id,query_id=z$query_id,action=act,probability=sum(m$lambda[acts==act])))
  }
  reports<-reports30(bind9(P));put("questions",reports$questions);put("best_question",reports$best)
  for(k in names(p$rules)){
   put("policy_catalog",cbind(data.frame(context_id=id,policy_id=k,source=p$source[match(k,names(p$rules))],first_action=p$rules[[k]]$action[1],rule_count=nrow(p$rules[[k]])),as.data.frame(as.list(p$G[[k]]))))
   put("policy_rules",tag11(data.frame(context_id=id,policy_id=k),p$rules[[k]]))
  }
  for(k in names(f$G)){
   G<-f$G[[k]];j<-match(k,names(f$G));put("candidate_catalog",cbind(data.frame(context_id=id,candidate_id=k,stage=f$stage[j],source=f$source[j],feasible=unname(G["D"])<=ca$cap+EPS22),as.data.frame(as.list(G))))
   put("candidate_support",tag11(data.frame(context_id=id,candidate_id=k),f$mix[[k]]))
  }
  cat("context",id,"anchors",sum(A$status=="CLOSED_NUMERIC"),"/ 16","posteriors",sum(vapply(P,function(h)h$status=="CLOSED_NUMERIC",TRUE)),"/ 10","candidates",length(f$G),"\n");flush.console()
  rm(g,tpl,p,f,master);invisible(gc())
 }
 if(is.null(Z$separation))put("separation",data.frame(context_id=character(),candidate_id=character(),regime=character(),metric=character(),value=numeric(),world=character(),mass_error=numeric(),worlds=integer()))
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
reports30<-function(P){
 Q<-list();groups<-unique(P[c("context_id","preference_id","question_id")])
 for(i in seq_len(nrow(groups))){
  k<-groups[i,];z<-P[P$context_id==k$context_id&P$preference_id==k$preference_id&P$question_id==k$question_id,];gate9(identical(z$answer,c("Y","N")),"M30_QUESTION_PAIR")
  rL<-z$root_lower[1];rU<-z$root_upper[1];l<-max(z$lower);u<-max(z$upper);fL<-z$finite_root_lower[1];fU<-z$finite_root_upper[1];fl<-max(z$finite_lower);fu<-max(z$finite_upper)
  Q[[i]]<-cbind(k,data.frame(root_lower=rL,root_upper=rU,worst_lower=l,worst_upper=u,gain_lower=max(0,rL-u),gain_upper=max(0,rU-l),fraction_lower=if(rU>0)max(0,rL-u)/rU else NA_real_,fraction_upper=if(rL>0)min(1,max(0,rU-l)/rL)else NA_real_,finite_root_lower=fL,finite_root_upper=fU,finite_worst_lower=fl,finite_worst_upper=fu,finite_gain_lower=max(0,fL-fu),finite_gain_upper=max(0,fU-fl),worst_upper_answer=z$answer[which.max(z$upper)]))
 }
 Q<-bind9(Q);B<-list();groups<-unique(Q[c("context_id","preference_id")])
 for(i in seq_len(nrow(groups))){
  k<-groups[i,];z<-Q[Q$context_id==k$context_id&Q$preference_id==k$preference_id,];j<-which.min(z$worst_upper);l<-min(z$worst_lower);u<-z$worst_upper[j];L<-z$root_lower[1];U<-z$root_upper[1]
  B[[i]]<-cbind(k,data.frame(selected_question=z$question_id[j],eligible_questions=paste(z$question_id[z$worst_lower<=u+MARGIN30],collapse="|"),certified_unique=u+MARGIN30<min(z$worst_lower[-j]),root_lower=L,root_upper=U,worst_lower=l,worst_upper=u,gain_lower=max(0,L-u),gain_upper=max(0,U-l),positive_gain=L-u>MARGIN30))
 }
 list(questions=Q,best=bind9(B))
}
