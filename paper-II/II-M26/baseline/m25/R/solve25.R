solve25<-function(x,dest){
 y<-subset22(x,SC23,"full");bank<-bank23(y);d<-x$X$d;D<-design25();reg<-regimes23()
 prior<-rd11("baseline/m24/expected","frontiers");priorF<-rd11("baseline/m24/expected","feasibility")
 Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",D);put("regimes",reg);put("coverage",data.frame(finite=sum(!startsWith(bank$ids,"closure:")),closure=sum(startsWith(bank$ids,"closure:")),total=length(bank$ids),groups=nrow(y$B$worlds)))
 for(cash in 2:6){
  C<-D[D$cash==cash,];ca<-C[1,];S<-stop19(d,ca)
  outer<-setNames(lapply(seq_len(nrow(reg)),function(j)graph23(d,transform23(y$B,reg[j,]),ca,y$ids,"hidden")),reg$regime)
  for(sp in c("nominal","joint")){
   C0<-C[C$support==sp,];rs<-regset23(sp,reg);F<-data.frame()
   master<-NULL;g<-p<-NULL;menu<-NULL
   append<-function(r,world){
    z<-world23(y,bank,reg[match(r,reg$regime),],world)
    if(is.null(master))master<<-z else{
     master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)
    }
   }
   seed<-seed25(sp)
   for(e in seed){r<-sub("[|].*$","",e);append(r,sub("^[^|]+[|]","",e))}
   put("warm_seed",data.frame(cash=cash,support=sp,environment=seed))
   # The common master is carried across classes and adaptive queries.
   rebuild<-function(k){
    menu<<-menu25(k);ca0<-C0[C0$class==k,]
    g<<-graph23(d,master,ca0,y$ids,"hidden")
    gate9(identical(g$env,master$worlds$environment),"M25_MASTER_ORDER")
    p<<-seed11(g,menu)
   }
   # Exact support query on a specified class. Each row has an independent
   # dual, full-world separation, and realized witness.
   optimize<-function(ca,w,phase,seqid){
    id<-ca$context_id;lam<-lambda25(w);qid<-sprintf("%s:%s%02d",id,phase,seqid)
    if(is.null(p)||menu!=menu25(ca$class))rebuild(ca$class)
    lo<--Inf;hi<-Inf;best<-NULL;upperid<-NA_character_
    for(round in seq_len(LIMIT23)){
     key<-data.frame(context_id=id,query_id=qid,round=round,run_id=sprintf("%s:%02d",qid,round))
     s<-phase20(p,spec20(g,w,ca$cap,Inf,rep(0,g$W)),rep(0,g$W))
     sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
     gate9(ca$class=="flex"||all(rules$action[rules$t==1]==ca$class),"M25_ROOT_POLICY")
     put("master",tag11(key,data.frame(environment=g$env)))
     put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
     E<-D0<-U<-numeric(length(rs));seps<-list();m<-matrix11(s$v,g)
     for(j in seq_along(rs)){
      r<-rs[j];v<-eval23(outer[[r]],bank,reg[match(r,reg$regime),],rules,sup);z<-ext23(v$v);E[j]<-z$ex["E"];D0[j]<-z$ex["D"];U[j]<-z$ex["U"]
      i<-which(startsWith(g$env,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",g$env[i]),bank$ids)
      gate9(!anyNA(ix)&&max(abs(m[i,c("E","D","U"),drop=FALSE]-v$v[ix,,drop=FALSE]))<1e-9,"M25_MASTER_REPLAY")
      seps[[j]]<-tag11(key,data.frame(regime=r,metric=c("E","D","U"),value=unname(z$ex),world=bank$ids[z$ix],mass_error=v$error,worlds=length(bank$ids)))
     }
     ex<-c(E=min(E),D=max(D0),U=min(U));feasible<-ex["D"]<=ca$cap+EPS22;score<-unname(w*ex["E"]+(1-w)*ex["U"])
     if(feasible&&score>lo){lo<-score;best<-cbind(key,E=ex["E"],D=ex["D"],U=ex["U"])}
     if(s$upper<hi){hi<-s$upper;upperid<-key$run_id}
     gate9(lo<=hi+TOL24,"M25_NESTING")
     done<-is.finite(lo)&&hi-lo<=TOL24
     status<-if(done)"CLOSED_NUMERIC"else if(round==LIMIT23)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
     sep<-bind9(seps);sep$violation<-ifelse(sep$metric=="D",sep$value-ca$cap,ifelse(sep$metric=="E",if(w>0)s$G["E"]-sep$value else NA,if(w<1)s$G["U"]-sep$value else NA))
     add<-character();sep$added<-FALSE
     for(metric in c("E","D","U")){
      j<-which(sep$metric==metric&!is.na(sep$violation));if(!length(j))next
      j<-j[which.max(sep$violation[j])];env<-paste(sep$regime[j],sep$world[j],sep="|")
      if(status=="CONTINUE"&&sep$violation[j]>EPS22&&!env%in%c(g$env,add)){
       sep$added[j]<-TRUE;append(sep$regime[j],sep$world[j]);add<-c(add,env)
      }
     }
     put("separation",sep)
     put("rounds",cbind(key,lambda=lam,w=w,cap=ca$cap,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,restricted_E=unname(s$G["E"]),restricted_D=unname(-s$G["safe"]),restricted_U=unname(s$G["U"]),full_E=ex["E"],full_D=ex["D"],full_U=ex["U"],candidate_score=score,feasible=feasible,incumbent_lower=if(is.finite(lo))lo else NA_real_,incumbent_upper=hi,gap=if(is.finite(lo))hi-lo else NA_real_,price=s$price,iterations=s$iterations,columns=s$columns,status=status))
     cat(key$run_id,"cash",cash,sp,ca$class,"lambda",sprintf("%.7g",lam),"E D U",sprintf("%.7f",ex),"gap",sprintf("%.4g",hi-lo),"add",length(add),status,"\n");flush.console()
     if(status!="CONTINUE")break
     gate9(length(add)>0,"M25_NO_PROGRESS");rebuild(ca$class)
    }
    gate9(!is.null(best),"M25_NO_FEASIBLE_WITNESS")
    q<-data.frame(context_id=id,query_id=qid,phase=phase,seq=seqid,lambda=lam,w=w,E=best$E,D=best$D,U=best$U,lower=lo,upper=hi,gap=hi-lo,witness_run=best$run_id,upper_run=upperid,rounds=round,status=status)
    put("queries",q)
    cbind(cash=cash,support=sp,class=ca$class,context_id=id,q[c("lambda","w","E","D","U","lower","upper","query_id","status")],origin=paste0("M25_",phase))
   }
   for(di in seq_len(nrow(C0))){
    ca<-C0[di,];id<-ca$context_id;rebuild(ca$class)
    risk<-risk25(g,menu)
    for(r in rs)gate9(identical(lapply(g$N,function(n)sort(n$path)),lapply(outer[[r]]$N,function(n)sort(n$path))),"M25_UNIVERSAL_TREE")
    ok<-risk$upper<=ca$cap+EPS22
    put("feasibility",data.frame(context_id=id,class=ca$class,cash=cash,support=sp,lower=risk$lower,upper=risk$upper,terminal_paths=risk$terminal_count,witness_leaves=risk$witness_leaves,status=if(ok)"FEASIBLE"else"INFEASIBLE_PROVED"))
    put("risk_rules",cbind(context_id=id,risk$rules))
    if(!ok)next
    if(cash%in%c(2,6)){
     z<-prior[prior$cash==cash&prior$support==sp&prior$class==ca$class,]
     gate9(nrow(z)==4&&near9(z$w,W25,1e-12),"M25_INHERITED_ANCHOR")
     z$context_id<-id;z$origin<-"M24_INHERITED";F<-rbind(F,z[c("cash","support","class","context_id","lambda","w","E","D","U","lower","upper","query_id","status","origin")])
    }else if(ca$class=="stop"){
     for(i in seq_along(W25)){
      w<-W25[i];v<-(1-w)*S
      F<-rbind(F,data.frame(cash=cash,support=sp,class=ca$class,context_id=id,lambda=lambda25(w),w=w,E=0,D=0,U=S,lower=v,upper=v,query_id=sprintf("%s:stop%02d",id,i),status="ANALYTIC_STOP",origin="M25_STOP"))
     }
    }else for(i in seq_along(W25))F<-rbind(F,optimize(ca,W25[i],"base",i))
   }
   put("base_frontiers",F);old<-old_threshold25(cash,sp)
   th0<-threshold25(F[F$class=="flex",],S,old);u0<-family25(F,"pure");v0<-family25(F,"flex")
   # Phase 1: directly refine the material participation bracket for
   # the flexible policy, with a bounded deterministic midpoint budget.
   nth<-0L
   for(i in seq_len(TH_BUDGET25)){
    a<-threshold25(F[F$class=="flex",],S,old)
    if(!all(is.finite(a))||diff(a)<=TH_TARGET25)break
    lam<-mean(a);w<-lam/(1+lam)
    gate9(!any(abs(F$w[F$class=="flex"]-w)<1e-12),"M25_THRESHOLD_NEW_WEIGHT")
    q<-optimize(C0[C0$class=="flex",],w,"threshold",i);F<-rbind(F,q)
    b<-threshold25(F[F$class=="flex",],S,old)
    gate9(b[1]>=a[1]-1e-7&&b[2]<=a[2]+1e-7,"M25_THRESHOLD_REFINEMENT")
    put("adaptive",data.frame(cash=cash,support=sp,phase="threshold",step=i,class="flex",family="flex",w=w,lambda=lam,query_id=q$query_id,pre_lower=a[1],pre_upper=a[2],post_lower=b[1],post_upper=b[2],pre_gap=diff(a),post_gap=diff(b),left=NA_real_,right=NA_real_))
    nth<-i
   }
   thstop<-threshold25(F[F$class=="flex",],S,old)
   # Phase 2: refine the largest width of the flexible or best pure-class
   # envelope (not every individually inferior class's width).
   nfr<-0L
   for(i in seq_len(FR_BUDGET25)){
    a<-select25(F)
    if(a$gap<=FR_TARGET25)break
    gate9(!any(abs(F$w[F$class==a$class]-a$w)<1e-12),"M25_FRONTIER_NEW_WEIGHT")
    q<-optimize(C0[C0$class==a$class,],a$w,"frontier",i);F<-rbind(F,q)
    b<-select25(F)
    gate9(b$gap<=a$gap+1e-7,"M25_FRONTIER_REFINEMENT")
    put("adaptive",data.frame(cash=cash,support=sp,phase="frontier",step=i,class=a$class,family=a$family,w=a$w,lambda=lambda25(a$w),query_id=q$query_id,pre_lower=NA_real_,pre_upper=NA_real_,post_lower=NA_real_,post_upper=NA_real_,pre_gap=a$gap,post_gap=b$gap,left=a$left,right=a$right))
    nfr<-i
   }
   th1<-threshold25(F[F$class=="flex",],S,old);u1<-family25(F,"pure");v1<-family25(F,"flex")
   put("frontiers",F)
   put("refinement",data.frame(cash=cash,support=sp,prior_lower=old[1],prior_upper=old[2],threshold_initial_lower=th0[1],threshold_initial_upper=th0[2],threshold_phase_lower=thstop[1],threshold_phase_upper=thstop[2],threshold_final_lower=th1[1],threshold_final_upper=th1[2],threshold_steps=nth,threshold_status=if(diff(thstop)<=TH_TARGET25)"TARGET_MET"else if(nth==TH_BUDGET25)"BUDGET_BOUNDED"else"UNBOUNDED",pure_initial_gap=u0$gap,pure_final_gap=u1$gap,flex_initial_gap=v0$gap,flex_final_gap=v1$gap,frontier_steps=nfr,frontier_status=if(max(u1$gap,v1$gap)<=FR_TARGET25)"TARGET_MET"else"BUDGET_BOUNDED"))
  }
  rm(outer,g,p);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
