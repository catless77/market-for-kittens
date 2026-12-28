solve24<-function(x,dest){
 y<-subset22(x,SC23,"full");bank<-bank23(y);d<-x$X$d;D<-design24();reg<-regimes23()
 Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",D);put("regimes",reg);put("coverage",data.frame(finite=sum(!startsWith(bank$ids,"closure:")),closure=sum(startsWith(bank$ids,"closure:")),total=length(bank$ids),groups=nrow(y$B$worlds)))
 for(cash in c(2,6)){
  C<-D[D$cash==cash,];ca<-C[1,];S<-stop19(d,ca)
  outer<-setNames(lapply(seq_len(nrow(reg)),function(j)graph23(d,transform23(y$B,reg[j,]),ca,y$ids,"hidden")),reg$regime)
  for(sp in c("nominal","joint")){
   C0<-C[C$support==sp,];rs<-regset23(sp,reg)
   master<-NULL;g<-p<-NULL
   append<-function(r,world){
    z<-world23(y,bank,reg[match(r,reg$regime),],world)
    if(is.null(master))master<<-z else{
     master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)
    }
   }
   seed<-seed24(C0[1,])
   for(e in seed){r<-sub("[|].*$","",e);gate9(r%in%rs,"M24_SEED_REGIME");append(r,sub("^[^|]+[|]","",e))}
   put("warm_seed",data.frame(cash=cash,support=sp,environment=seed))
   for(di in seq_len(nrow(C0))){
    ca<-C0[di,];id<-ca$context_id;menu<-paste0("root_",ca$class)
    # Share real admitted worlds across classes in the same context.
    rebuild<-function(){
     g<<-graph23(d,master,ca,y$ids,"hidden");gate9(identical(g$env,master$worlds$environment),"M24_MASTER_ORDER")
     p<<-seed11(g,menu)
    }
    rebuild()
    # Full pathwise proof using one universal history tree, independent
    # of probability weights. All regimes have the same possible histories.
    risk<-risk24(g,menu)
    for(r in rs)gate9(identical(lapply(g$N,function(n)sort(n$path)),lapply(outer[[r]]$N,function(n)sort(n$path))),"M24_UNIVERSAL_TREE")
    riskok<-risk$upper<=ca$cap+EPS22
    put("feasibility",data.frame(context_id=id,class=ca$class,cash=cash,support=sp,lower=risk$lower,upper=risk$upper,terminal_paths=risk$terminal_count,witness_leaves=risk$witness_leaves,status=if(riskok)"FEASIBLE"else"INFEASIBLE_PROVED"))
    put("risk_rules",cbind(context_id=id,risk$rules))
    for(qi in seq_along(LAM24)){
     lam<-LAM24[qi];w<-if(is.infinite(lam))1 else lam/(1+lam);qid<-sprintf("%s:%02d",id,qi)
     if(!riskok){
      put("queries",data.frame(context_id=id,query_id=qid,lambda=lam,w=w,E=NA_real_,D=NA_real_,U=NA_real_,lower=NA_real_,upper=NA_real_,gap=NA_real_,witness_run=NA_character_,upper_run=NA_character_,rounds=0L,status="INFEASIBLE_PROVED"));next
     }
     if(ca$class=="stop"){
      # Once outside, only the deterministic outside action is available;
      # verified by the universal-tree risk path check and reference.
      v<-unname((1-w)*S)
      put("queries",data.frame(context_id=id,query_id=qid,lambda=lam,w=w,E=0,D=0,U=S,lower=v,upper=v,gap=0,witness_run=NA_character_,upper_run=NA_character_,rounds=0L,status="ANALYTIC_STOP"));next
     }
     lo<--Inf;hi<-Inf;best<-NULL;upperid<-NA_character_
     for(round in seq_len(LIMIT23)){
      key<-data.frame(context_id=id,query_id=qid,round=round,run_id=sprintf("%s:%02d",qid,round))
      s<-phase20(p,spec20(g,w,ca$cap,Inf,rep(0,g$W)),rep(0,g$W))
      sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
      gate9(all(rules$action[rules$t==1]==ca$class),"M24_ROOT_POLICY")
      put("master",tag11(key,data.frame(environment=g$env)))
      put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
      E<-D0<-U<-numeric(length(rs));seps<-list()
      m<-matrix11(s$v,g)
      for(j in seq_along(rs)){
       r<-rs[j];v<-eval23(outer[[r]],bank,reg[match(r,reg$regime),],rules,sup);z<-ext23(v$v);E[j]<-z$ex["E"];D0[j]<-z$ex["D"];U[j]<-z$ex["U"]
       i<-which(startsWith(g$env,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",g$env[i]),bank$ids)
       gate9(!anyNA(ix)&&max(abs(m[i,c("E","D","U"),drop=FALSE]-v$v[ix,,drop=FALSE]))<1e-9,"M24_MASTER_REPLAY")
       seps[[j]]<-tag11(key,data.frame(regime=r,metric=c("E","D","U"),value=unname(z$ex),world=bank$ids[z$ix],mass_error=v$error,worlds=length(bank$ids)))
      }
      ex<-c(E=min(E),D=max(D0),U=min(U));feasible<-ex["D"]<=ca$cap+EPS22;score<-unname(w*ex["E"]+(1-w)*ex["U"])
      if(feasible&&score>lo){lo<-score;best<-cbind(key,E=ex["E"],D=ex["D"],U=ex["U"])}
      if(s$upper<hi){hi<-s$upper;upperid<-key$run_id}
      gate9(lo<=hi+TOL24,"M24_NESTING")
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
      cat(key$run_id,"cash",cash,sp,ca$class,"lambda",lam,"E D U",sprintf("%.7f",ex),"gap",sprintf("%.4g",hi-lo),"add",length(add),status,"\n");flush.console()
      if(status!="CONTINUE")break
      gate9(length(add)>0,"M24_NO_PROGRESS");rebuild()
     }
     gate9(!is.null(best),"M24_NO_FEASIBLE_WITNESS")
     put("queries",data.frame(context_id=id,query_id=qid,lambda=lam,w=w,E=best$E,D=best$D,U=best$U,lower=lo,upper=hi,gap=hi-lo,witness_run=best$run_id,upper_run=upperid,rounds=round,status=status))
    }
   }
  }
  rm(outer,g,p);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
