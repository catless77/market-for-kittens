solve23<-function(x,dest){
 y<-subset22(x,SC23,"full");bank<-bank23(y);d<-x$X$d;D<-contexts23();reg<-regimes23()
 Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",D);put("regimes",reg);put("coverage",data.frame(finite=sum(!startsWith(bank$ids,"closure:")),closure=sum(startsWith(bank$ids,"closure:")),total=length(bank$ids),groups=nrow(y$B$worlds)))
 anchor<-y$A$worlds$environment[y$A$worlds$path_id=="flat"&y$A$worlds$feedback_id=="frozen"][1:2]
 for(cash in c(2,6)){
  C<-D[D$cash==cash,];ca<-C[1,];S<-stop19(d,ca)
  outer<-setNames(lapply(seq_len(nrow(reg)),function(j)graph23(d,transform23(y$B,reg[j,]),ca,y$ids,"hidden")),reg$regime)
  for(di in seq_len(nrow(C))){
   ca<-C[di,];id<-ca$context_id;rs<-regset23(ca$support,reg)
   master<-NULL;g<-p<-NULL
   append<-function(r,world){
    z<-world23(y,bank,reg[match(r,reg$regime),],world)
    if(is.null(master))master<<-z else{
     master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels)
    }
   }
   rebuild<-function(){
    g<<-graph23(d,master,ca,y$ids,"hidden");gate9(identical(g$env,master$worlds$environment),"M23_MASTER_ORDER")
    p<<-seed11(g,"flex")
   }
   for(r in rs)for(a in anchor)append(r,a)
   rebuild()
   for(qi in seq_along(LAM23)){
    lam<-LAM23[qi];w<-if(is.infinite(lam))1 else lam/(1+lam);qid<-sprintf("%s:%02d",id,qi)
    lo<--Inf;hi<-Inf;best<-NULL;upperid<-NA_character_
    for(round in seq_len(LIMIT23)){
     key<-data.frame(context_id=id,query_id=qid,round=round,run_id=sprintf("%s:%02d",qid,round))
     s<-phase20(p,spec20(g,w,ca$cap,Inf,rep(0,g$W)),rep(0,g$W))
     sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
     put("master",tag11(key,data.frame(environment=g$env)))
     put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
     E<-D0<-U<-numeric(length(rs));seps<-list()
     for(j in seq_along(rs)){
      r<-rs[j];v<-eval23(outer[[r]],bank,reg[match(r,reg$regime),],rules,sup);z<-ext23(v$v);E[j]<-z$ex["E"];D0[j]<-z$ex["D"];U[j]<-z$ex["U"]
      # Exact equality at every currently materialized master row.
      m<-matrix11(s$v,g);i<-which(startsWith(g$env,paste0(r,"|")));ix<-match(sub("^[^|]+[|]","",g$env[i]),bank$ids)
      gate9(!anyNA(ix)&&max(abs(m[i,c("E","D","U"),drop=FALSE]-v$v[ix,,drop=FALSE]))<1e-9,"M23_MASTER_REPLAY")
      seps[[j]]<-tag11(key,data.frame(regime=r,metric=c("E","D","U"),value=unname(z$ex),world=bank$ids[z$ix],mass_error=v$error,worlds=length(bank$ids)))
     }
     ex<-c(E=min(E),D=max(D0),U=min(U));feasible<-ex["D"]<=ca$cap+EPS22;score<-unname(w*ex["E"]+(1-w)*ex["U"])
     if(feasible&&score>lo){lo<-score;best<-cbind(key,E=ex["E"],D=ex["D"],U=ex["U"])}
     if(s$upper<hi){hi<-s$upper;upperid<-key$run_id}
     gate9(lo<=hi+TOL23,"M23_NESTING")
     done<-is.finite(lo)&&hi-lo<=TOL23
     status<-if(done)"CLOSED_NUMERIC"else if(round==LIMIT23)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
     sep<-bind9(seps);sep$violation<-ifelse(sep$metric=="D",sep$value-ca$cap,ifelse(sep$metric=="E",if(w>0)s$G["E"]-sep$value else NA,if(w<1)s$G["U"]-sep$value else NA))
     add<-character();sep$added<-FALSE
     # Admit the worst real row for each active violation (not one world
     # assembled from incompatible extremizers). On ties use regime order.
     for(metric in c("E","D","U")){
      j<-which(sep$metric==metric&!is.na(sep$violation));if(!length(j))next
      j<-j[which.max(sep$violation[j])];env<-paste(sep$regime[j],sep$world[j],sep="|")
      if(status=="CONTINUE"&&sep$violation[j]>EPS22&&!env%in%c(g$env,add)){
       sep$added[j]<-TRUE;append(sep$regime[j],sep$world[j]);add<-c(add,env)
      }
     }
     put("separation",sep)
     put("rounds",cbind(key,lambda=lam,w=w,cap=ca$cap,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,restricted_E=unname(s$G["E"]),restricted_D=unname(-s$G["safe"]),restricted_U=unname(s$G["U"]),full_E=ex["E"],full_D=ex["D"],full_U=ex["U"],candidate_score=score,feasible=feasible,incumbent_lower=if(is.finite(lo))lo else NA_real_,incumbent_upper=hi,gap=if(is.finite(lo))hi-lo else NA_real_,price=s$price,iterations=s$iterations,columns=s$columns,status=status))
     cat(key$run_id,"cash",cash,ca$support,"lambda",lam,"E D U",sprintf("%.7f",ex),"gap",sprintf("%.4g",hi-lo),"add",length(add),status,"\n");flush.console()
     if(status!="CONTINUE")break
     gate9(length(add)>0,"M23_NO_PROGRESS");rebuild()
    }
    gate9(!is.null(best),"M23_NO_FEASIBLE_WITNESS")
    put("queries",data.frame(context_id=id,query_id=qid,lambda=lam,w=w,E=best$E,D=best$D,U=best$U,lower=lo,upper=hi,gap=hi-lo,witness_run=best$run_id,upper_run=upperid,rounds=round,status=status))
   }
  }
  rm(outer,g,p);invisible(gc())
 }
 dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(Z)
}
