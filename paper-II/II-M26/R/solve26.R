solve26<-function(x,dest){
 y<-subset22(x,SC23,"full");original<-bank23(y);d<-x$X$d;D<-design26();reg<-regimes23();focus<-focus26(D)
 oldF<-rd11("baseline/m25/expected","frontiers");oldT<-rd11("baseline/m25/expected","refinement")
 Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",D);put("focus_design",focus);put("regimes",reg);put("coverage",data.frame(finite=sum(!startsWith(original$ids,"closure:")),closure=sum(startsWith(original$ids,"closure:")),total=length(original$ids),groups=nrow(y$B$worlds)))
 for(di in seq_len(nrow(D))){
  ca<-D[di,];id<-ca$context_id;sp<-ca$support;rs<-regset23(sp,reg);S<-stop26(d,ca);B<-bank26(original,ca)
  F<-data.frame()
  if(ca$panel=="base4"){
   z<-oldF[oldF$cash==ca$cash&oldF$support==sp&oldF$class=="flex",]
   F<-data.frame(context_id=id,class="flex",lambda=z$lambda,w=z$w,E=z$E,D=z$D,U=z$U,X=NA_real_,R=NA_real_,lower=z$lower,upper=z$upper,query_id=z$query_id,status=z$status,origin="M25_INHERITED")
   r<-oldT[oldT$cash==ca$cash&oldT$support==sp,];th<-c(r$threshold_final_lower,r$threshold_final_upper);gap<-family25(F,"flex")$gap
   put("anchors",F[vapply(W26,function(w)which.min(abs(F$w-w)),1L),]);put("frontiers",F);put("refinement",data.frame(context_id=id,initial_lower=th[1],initial_upper=th[2],final_lower=th[1],final_upper=th[2],steps=0L,status="M25_INHERITED",initial_gap=gap,final_gap=gap,stop_value=S))
   next
  }
  master<-NULL;g<-p<-NULL;menu<-NULL
  append<-function(r,world){
   z<-extend26(world23(y,original,reg[match(r,reg$regime),],world),ca)
   if(is.null(master))master<<-z else{master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)}
  }
  seed<-seed26(sp);for(e in seed)append(sub("[|].*$","",e),sub("^[^|]+[|]","",e))
  put("warm_seed",data.frame(context_id=id,environment=seed))
  # One compact topology from two actual worlds, avoiding H5 x 360 x 8
  # retained probability arrays. All actual event probabilities positive.
  m0<-list(worlds=master$worlds[1:2,],kernels=master$kernels[master$kernels$environment%in%master$worlds$environment[1:2],],demand=master$demand)
  tpl<-graph26(d,m0,ca,y$ids,"hidden")
  put("tree",data.frame(context_id=id,t=0:ca$H,histories=vapply(tpl$N,nrow,1L)))
  rebuild<-function(k){
   menu<<-menu25(k);g<<-graph26(d,master,ca,y$ids,"hidden")
   gate9(identical(g$env,master$worlds$environment)&&identical(lapply(g$N,function(n)sort(n$path)),lapply(tpl$N,function(n)sort(n$path))),"M26_UNIVERSAL_TREE")
   p<<-seed11(g,menu)
  }
  certify_risk<-function(k){
   rebuild(k);z<-risk25(g,menu);ok<-z$upper<=ca$cap+EPS22
   put("feasibility",data.frame(context_id=id,class=k,lower=z$lower,upper=z$upper,terminal_paths=z$terminal_count,witness_leaves=z$witness_leaves,status=if(ok)"FEASIBLE"else"INFEASIBLE_PROVED"))
   put("risk_rules",cbind(context_id=id,class=k,z$rules));ok
  }
  optimize<-function(k,w,phase,i){
   lam<-lambda25(w);qid<-sprintf("%s:%s:%s%02d",id,k,phase,i)
   if(is.null(p)||menu!=menu25(k))rebuild(k)
   lo<--Inf;hi<-Inf;best<-NULL;uid<-NA_character_
   for(round in seq_len(LIMIT23)){
    key<-data.frame(context_id=id,query_id=qid,round=round,run_id=sprintf("%s:%02d",qid,round))
    s<-phase20(p,spec20(g,w,ca$cap,Inf,rep(0,g$W)),rep(0,g$W))
    sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
    gate9(k=="flex"||all(rules$action[rules$t==1]==k),"M26_ROOT_POLICY")
    put("master",tag11(key,data.frame(environment=g$env)));put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
    exall<-list();seps<-list();m<-matrix11(s$v,g);metrics<-c("E","D","U","X","R")
    for(j in seq_along(rs)){
     r<-rs[j];v<-eval26(tpl,B,reg[match(r,reg$regime),],rules,sup,y$B$worlds$train_success,d$retain,d$dyn$recovery_success)
     ix<-c(which.min(v$v[,"E"]),which.max(v$v[,"D"]),which.min(v$v[,"U"]),which.max(v$v[,"X"]),which.max(v$v[,"R"]))
     exall[[j]]<-setNames(v$v[cbind(ix,seq_along(metrics))],metrics)
     i0<-which(startsWith(g$env,paste0(r,"|")));ix0<-match(sub("^[^|]+[|]","",g$env[i0]),B$ids)
     gate9(!anyNA(ix0)&&max(abs(m[i0,metrics,drop=FALSE]-v$v[ix0,,drop=FALSE]))<1e-9,"M26_MASTER_REPLAY")
     seps[[j]]<-tag11(key,data.frame(regime=r,metric=metrics,value=unname(exall[[j]]),world=B$ids[ix],mass_error=v$error,worlds=length(B$ids)))
    }
    V<-do.call(rbind,exall);ex<-c(E=min(V[,"E"]),D=max(V[,"D"]),U=min(V[,"U"]),X=max(V[,"X"]),R=max(V[,"R"]))
    ok<-ex["D"]<=ca$cap+EPS22;score<-unname(w*ex["E"]+(1-w)*ex["U"])
    if(ok&&score>lo){lo<-score;best<-cbind(key,as.data.frame(as.list(ex)))};if(s$upper<hi){hi<-s$upper;uid<-key$run_id}
    gate9(lo<=hi+TOL24,"M26_NESTING")
    status<-if(is.finite(lo)&&hi-lo<=TOL24)"CLOSED_NUMERIC"else if(round==LIMIT23)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
    sep<-bind9(seps);sep$violation<-NA_real_;sep$violation[sep$metric=="D"]<-sep$value[sep$metric=="D"]-ca$cap
    if(w>0)sep$violation[sep$metric=="E"]<-s$G["E"]-sep$value[sep$metric=="E"]
    if(w<1)sep$violation[sep$metric=="U"]<-s$G["U"]-sep$value[sep$metric=="U"]
    add<-character();sep$added<-FALSE
    for(metric in c("E","D","U")){
     j<-which(sep$metric==metric&!is.na(sep$violation));if(!length(j))next
     j<-j[which.max(sep$violation[j])];env<-paste(sep$regime[j],sep$world[j],sep="|")
     if(status=="CONTINUE"&&sep$violation[j]>EPS22&&!env%in%c(g$env,add)){sep$added[j]<-TRUE;append(sep$regime[j],sep$world[j]);add<-c(add,env)}
    }
    put("separation",sep);put("rounds",cbind(key,class=k,lambda=lam,w=w,cap=ca$cap,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,restricted_E=unname(s$G["E"]),restricted_D=unname(-s$G["safe"]),restricted_U=unname(s$G["U"]),full_E=ex["E"],full_D=ex["D"],full_U=ex["U"],full_X=ex["X"],full_R=ex["R"],candidate_score=score,feasible=ok,incumbent_lower=if(is.finite(lo))lo else NA_real_,incumbent_upper=hi,gap=if(is.finite(lo))hi-lo else NA_real_,price=s$price,iterations=s$iterations,columns=s$columns,status=status))
    cat(key$run_id,ca$panel,ca$cash,sp,"lambda",sprintf("%.7g",lam),"E D U X R",sprintf("%.7f",ex),"gap",sprintf("%.4g",hi-lo),"add",length(add),status,"\n");flush.console()
    if(status!="CONTINUE")break
    gate9(length(add)>0,"M26_NO_PROGRESS");rebuild(k)
   }
   gate9(!is.null(best),"M26_NO_WITNESS")
   q<-data.frame(context_id=id,class=k,query_id=qid,phase=phase,seq=i,lambda=lam,w=w,E=best$E,D=best$D,U=best$U,X=best$X,R=best$R,lower=lo,upper=hi,gap=hi-lo,witness_run=best$run_id,upper_run=uid,rounds=round,status=status)
   put("queries",q);cbind(q[c("context_id","class","lambda","w","E","D","U","X","R","lower","upper","query_id","status")],origin=paste0("M26_",phase))
  }
  gate9(certify_risk("flex"),"M26_FLEX_FEASIBLE")
  for(i in seq_along(W26))F<-rbind(F,optimize("flex",W26[i],"base",i))
  put("anchors",F)
  th0<-threshold25(F,S);gap0<-family25(F,"flex")$gap;nth<-0L
  for(i in seq_len(TB26)){
   a<-threshold25(F,S);if(!all(is.finite(a))||diff(a)<=TARGET26)break
   lam<-mean(a);w<-lam/(1+lam);gate9(!any(abs(F$w-w)<1e-12),"M26_NEW_WEIGHT")
   q<-optimize("flex",w,"threshold",i);F<-rbind(F,q);b<-threshold25(F,S)
   gate9(b[1]>=a[1]-1e-7&&b[2]<=a[2]+1e-7,"M26_REFINEMENT")
   put("adaptive",data.frame(context_id=id,step=i,lambda=lam,w=w,query_id=q$query_id,pre_lower=a[1],pre_upper=a[2],post_lower=b[1],post_upper=b[2]));nth<-i
  }
  th<-threshold25(F,S);gap<-family25(F,"flex")$gap
  put("frontiers",F);put("refinement",data.frame(context_id=id,initial_lower=th0[1],initial_upper=th0[2],final_lower=th[1],final_upper=th[2],steps=nth,status=if(diff(th)<=TARGET26)"TARGET_MET"else if(nth==TB26)"BUDGET_BOUNDED"else"UNBOUNDED",initial_gap=gap0,final_gap=gap,stop_value=S))
  # An exact first-action challenge for the two predeclared M25 boundaries.
  C<-focus[focus$context_id==id,]
  if(nrow(C))for(i in seq_len(nrow(C))){
   k<-C$class[i];lam<-C$lambda[i];w<-lam/(1+lam);ok<-certify_risk(k)
   if(!ok){q<-data.frame(context_id=id,class=k,lambda=lam,w=w,E=NA,D=NA,U=NA,X=NA,R=NA,lower=NA,upper=NA,query_id=NA_character_,status="INFEASIBLE_PROVED",origin="RISK")}
   else if(k=="stop"){q<-data.frame(context_id=id,class=k,lambda=lam,w=w,E=0,D=0,U=S,X=0,R=0,lower=(1-w)*S,upper=(1-w)*S,query_id=NA_character_,status="ANALYTIC_STOP",origin="M26_STOP")}
   else q<-optimize(k,w,"focus",1)
   put("pure_focus",q)
  }
  rm(g,p,tpl,master);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
