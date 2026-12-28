solve21<-function(x,dest){
 X<-x$X;d<-X$d;Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",x$design)
 y<-scenario19(x$A,SC21);A<-y$A;B<-y$B;L<-layers19(A,B)
 put("coverage",cbind(scenario=SC21,L$counts))
 for(context in unique(x$design$context_id)){
  ca<-X$D[X$D$context_id==context,];T<-template19(d,A,ca,X$paths$path_id);S<-stop19(d,ca)
  rect<-vapply(seq_along(L$groups),function(i)oracle19(T,L$groups[[i]]$H,B$worlds$train_success[i],d,TRUE),0.0)
  oracle0<-oracle19(T,kernel19(A),A$worlds$train_success,d)
  prev<-x$oracle[x$oracle$context_id==context,]
  gate9(all(rect<=S+1e-12)&&max(abs(oracle0-S))<1e-10&&near9(oracle0,prev$oracle[match(A$worlds$environment,prev$environment)],1e-9),"M21_ORACLE_CONSTANT")
  put("oracle_groups",cbind(context_id=context,L$counts,rectangular_upper=rect,stop_value=S))
  outer<-graph16(d,B,ca,X$paths$path_id,"hidden")
  master<-A[c("worlds","kernels","demand")]
  g<-p<-oracle<-NULL
  rebuild<-function(){
   g<<-graph16(d,master,ca,X$paths$path_id,"hidden")
   gate9(identical(g$env,master$worlds$environment),"M21_MASTER_ORDER")
   p<<-seed11(g,"flex");oracle<<-rep(S,g$W)
  };rebuild()
  for(si in which(x$design$context_id==context)){
   design<-x$design[si,];cap<-design$cap;rc<-design$regret_cap;slice<-design$slice;queries<-list()
   solveq<-function(w){
    query_id<-sprintf("%s:%s:%02d",context,slice,length(queries)+1L)
    lower<--Inf;upper<-Inf;best<-NULL;uid<-NA_character_
    for(round in seq_len(LIMIT20)){
     key<-data.frame(context_id=context,slice=slice,query_id=query_id,round=round,run_id=sprintf("%s:%02d",query_id,round))
     s<-phase20(p,spec20(g,w,cap,rc,oracle),oracle)
     sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
     poly<-poly18(outer,rules,sup)
     m<-matrix11(s$v,g);q<-separate21(B,L,poly,m,master,S)
     ex<-c(q$ex,R=S-q$ex["U"]);names(ex)<-c("E","D","U","R")
     feasible<-ex["D"]<=cap+EPS21&&ex["R"]<=rc+EPS21
     val<-unname(w*ex["E"]+(1-w)*ex["U"])
     if(feasible&&val>lower){lower<-val;best<-cbind(key,E=unname(ex["E"]),D=unname(ex["D"]),U=unname(ex["U"]),R=unname(ex["R"]))}
     if(s$upper<upper){upper<-s$upper;uid<-key$run_id}
     gate9(lower<=upper+GAP20,"M21_NESTING")
     done<-is.finite(lower)&&upper-lower<=GAP20
     status<-if(done)"CLOSED_NUMERIC"else if(round==LIMIT20)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
     viol<-c(E=if(w>0)unname(s$G["E"]-ex["E"])else -Inf,D=unname(ex["D"]-cap),U=if(w<1)unname(s$G["U"]-ex["U"])else -Inf,R=if(is.finite(rc))unname(ex["R"]-rc)else -Inf)
     n_exact<-sum(q$groups$trajectories[q$groups$method=="EXACT_GROUP"])
     put("rounds",cbind(key,w=w,cap=cap,regret_cap=rc,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,restricted_E=unname(s$G["E"]),restricted_D=unname(-s$G["safe"]),restricted_U=unname(s$G["U"]),restricted_R=unname(-s$G["R"]),full_E=unname(ex["E"]),full_D=unname(ex["D"]),full_U=unname(ex["U"]),full_R=unname(ex["R"]),candidate_score=val,feasible=feasible,incumbent_lower=if(is.finite(lower))lower else NA_real_,incumbent_upper=upper,gap=if(is.finite(lower))upper-lower else NA_real_,price=s$price,iterations=s$iterations,columns=s$columns,terms=q$terms,completion_nodes=q$completed,expanded_trajectories=n_exact,pruned_trajectories=sum(L$counts$trajectories)-n_exact,status=status))
     put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))));put("group_bounds",tag11(key,q$groups))
     add<-character()
     for(metric in c("E","D","U","R")){
      k<-match(if(metric=="R")"U"else metric,c("E","D","U"));env<-q$env[k];sq<-q$seq[k,];i<-q$group[k]
      new<-status=="CONTINUE"&&viol[metric]>EPS21&&!env%in%c(g$env,add)
      put("separation",cbind(key,metric=metric,bound=unname(ex[metric]),attained=if(metric=="R")S-q$attained[k]else q$attained[k],environment=env,base_environment=if(is.na(i))NA_character_ else B$worlds$base_environment[i],path_id=if(is.na(i))NA_character_ else B$worlds$path_id[i],s1=sq[1],s2=sq[2],s3=sq[3],s4=sq[4],violation=if(is.finite(viol[metric]))unname(viol[metric])else NA_real_,added=new))
      if(new){gate9(!is.na(i),"M21_ADMISSION");z<-addworld18(A,B,i,sq);master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels);add<-c(add,env)}
     }
     cat(key$run_id,"w",sprintf("%.7f",w),"E D U R",sprintf("%.7f",ex),"expanded",n_exact,"gap",sprintf("%.3g",upper-lower),"added",length(add),status,"\n");flush.console()
     if(status!="CONTINUE")break
     gate9(length(add)>0,"M21_NO_PROGRESS");rebuild()
    }
    gate9(!is.null(best),"M21_NO_FULL_FEASIBLE_WITNESS")
    ans<-data.frame(context_id=context,slice=slice,query_id=query_id,w=w,cap=cap,regret_cap=rc,E=best$E,D=best$D,U=best$U,R=best$R,lower=lower,upper=upper,gap=upper-lower,witness_run=best$run_id,upper_run=uid,rounds=round,status=if(done)"CLOSED_NUMERIC"else"ROUND_LIMIT_BOUNDED")
    put("queries",ans);ans
   }
   queries[[1]]<-solveq(0);queries[[2]]<-solveq(1)
   repeat{
    Q<-bind9(queries);Q<-Q[order(Q$w),];n<-nrow(Q)
    ints<-lapply(seq_len(n-1L),function(i)interval20(Q[i,],Q[i+1L,]));gap<-vapply(ints,`[[`,0.0,"gap");k<-which.max(gap)
    if(max(gap)<=RES21||length(queries)>=MAXQ21)break
    w<-ints[[k]]$at;lo<-Q$w[k];hi<-Q$w[k+1]
    if(w<=lo+1e-9||w>=hi-1e-9)w<-(lo+hi)/2
    gate9(min(abs(Q$w-w))>1e-12,"M21_WEIGHT_PROGRESS")
    queries[[length(queries)+1L]]<-solveq(w)
   }
   Q<-bind9(queries);Q<-Q[order(Q$w),]
   I<-bind9(lapply(seq_len(nrow(Q)-1L),function(i){a<-Q[i,];b<-Q[i+1L,];z<-interval20(a,b);data.frame(context_id=context,slice=slice,left_query=a$query_id,right_query=b$query_id,w_left=a$w,w_right=b$w,max_score_gap=z$gap,w_at_gap=z$at,crossing=z$cross,status=if(z$gap<=RES21)"CERTIFIED_RESOLUTION"else"BOUNDED_RESIDUAL")}))
   put("intervals",I);put("slices",data.frame(context_id=context,slice=slice,cap=cap,regret_cap=rc,queries=nrow(Q),rounds=sum(Q$rounds),max_score_gap=max(I$max_score_gap),status=if(max(I$max_score_gap)<=RES21)"CERTIFIED_RESOLUTION"else"BOUNDED_RESIDUAL",master_worlds=g$W))
   cat(context,slice,"queries",nrow(Q),"max preference gap",max(I$max_score_gap),"\n");flush.console()
  }
 }
 T<-lapply(Z,bind9);dir.create(dest,recursive=TRUE,showWarnings=FALSE);for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(T)
}
