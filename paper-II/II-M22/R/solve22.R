solve22<-function(x,D,dest){
 X<-x$X;d<-X$d;Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",D)
 cache<-new.env(parent=emptyenv())
 for(di in seq_len(nrow(D))){
  ca<-D[di,];context<-ca$context_id;ps<-ca$path_set;sc<-ca$scenario;k<-paste(sc,ps)
  y<-get0(k,cache,inherits=FALSE)
  if(is.null(y)){
   y<-subset22(x,sc,ps);assign(k,y,cache)
   put("coverage",cbind(scenario=sc,path_set=ps,y$L$counts))
  }
  A<-y$A;B<-y$B;L<-y$L
  master<-A[c("worlds","kernels","demand")];S<-stop19(d,ca)
  outer<-graph16(d,B,ca,y$ids,"hidden")
  g<-p<-NULL
  rebuild<-function(){
   g<<-graph16(d,master,ca,y$ids,"hidden");gate9(identical(g$env,master$worlds$environment),"M22_MASTER_ORDER")
   p<<-seed11(g,"flex")
  };rebuild()
  put("contexts",data.frame(context_id=context,stop_utility=S,initial_worlds=g$W,finite_worlds=sum(A$worlds$feedback_id!="closure"),panel_closure=sum(A$worlds$feedback_id=="closure"),full_closure=sum(L$counts$trajectories),groups=nrow(L$counts)))
  for(qi in seq_along(LAM22)){
   lam<-LAM22[qi];w<-if(is.infinite(lam))1 else lam/(1+lam)
   query_id<-sprintf("%s:%02d",context,qi)
   lower<--Inf;upper<-Inf;best<-NULL;uid<-NA_character_
   for(round in seq_len(LIMIT20)){
    key<-data.frame(context_id=context,query_id=query_id,round=round,run_id=sprintf("%s:%02d",query_id,round))
    # No regret objective or constraint in M22: zero is only the unused
    # compatibility argument to the inherited E/U sparse support master.
    s<-phase20(p,spec20(g,w,ca$cap,Inf,rep(0,g$W)),rep(0,g$W))
    sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
    poly<-poly18(outer,rules,sup);m<-matrix11(s$v,g);q<-separate21(B,L,poly,m,master,S);ex<-q$ex
    feasible<-ex["D"]<=ca$cap+EPS22;score<-unname(w*ex["E"]+(1-w)*ex["U"])
    if(feasible&&score>lower){lower<-score;best<-cbind(key,E=unname(ex["E"]),D=unname(ex["D"]),U=unname(ex["U"]))}
    if(s$upper<upper){upper<-s$upper;uid<-key$run_id}
    gate9(lower<=upper+GAP22,"M22_NESTING")
    done<-is.finite(lower)&&upper-lower<=GAP22
    status<-if(done)"CLOSED_NUMERIC"else if(round==LIMIT20)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
    viol<-c(E=if(w>0)unname(s$G["E"]-ex["E"])else -Inf,D=unname(ex["D"]-ca$cap),U=if(w<1)unname(s$G["U"]-ex["U"])else -Inf)
    n_exact<-sum(q$groups$trajectories[q$groups$method=="EXACT_GROUP"])
    put("rounds",cbind(key,lambda=lam,w=w,cap=ca$cap,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,restricted_E=unname(s$G["E"]),restricted_D=unname(-s$G["safe"]),restricted_U=unname(s$G["U"]),full_E=unname(ex["E"]),full_D=unname(ex["D"]),full_U=unname(ex["U"]),candidate_score=score,feasible=feasible,incumbent_lower=if(is.finite(lower))lower else NA_real_,incumbent_upper=upper,gap=if(is.finite(lower))upper-lower else NA_real_,price=s$price,iterations=s$iterations,columns=s$columns,terms=q$terms,completion_nodes=q$completed,expanded_trajectories=n_exact,pruned_trajectories=sum(L$counts$trajectories)-n_exact,status=status))
    put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))));put("group_bounds",tag11(key,q$groups))
    add<-character()
    for(metric in c("E","D","U")){
     k<-match(metric,c("E","D","U"));env<-q$env[k];sq<-q$seq[k,];i<-q$group[k]
     new<-status=="CONTINUE"&&viol[metric]>EPS22&&!env%in%c(g$env,add)
     put("separation",cbind(key,metric=metric,bound=unname(ex[metric]),attained=q$attained[k],environment=env,base_environment=if(is.na(i))NA_character_ else B$worlds$base_environment[i],path_id=if(is.na(i))NA_character_ else B$worlds$path_id[i],s1=sq[1],s2=sq[2],s3=sq[3],s4=sq[4],violation=if(is.finite(viol[metric]))unname(viol[metric])else NA_real_,added=new))
     if(new){gate9(!is.na(i),"M22_ADMISSION");z<-addworld18(A,B,i,sq);master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels);add<-c(add,env)}
    }
    cat(key$run_id,ca$J,ca$axis,"cash",ca$cash,"lambda",lam,"E D U",sprintf("%.7f",ex),"expanded",n_exact,"gap",sprintf("%.3g",upper-lower),"added",length(add),status,"\n");flush.console()
    if(status!="CONTINUE")break
    gate9(length(add)>0,"M22_NO_PROGRESS");rebuild()
   }
   gate9(!is.null(best),"M22_NO_FULL_FEASIBLE_WITNESS")
   put("queries",data.frame(context_id=context,query_id=query_id,lambda=lam,w=w,E=best$E,D=best$D,U=best$U,lower=lower,upper=upper,gap=upper-lower,witness_run=best$run_id,upper_run=uid,rounds=round,status=if(done)"CLOSED_NUMERIC"else"ROUND_LIMIT_BOUNDED"))
  }
  rm(g,p,outer);invisible(gc())
 }
 T<-lapply(Z,bind9);dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(T)
}
