solve20<-function(x,dest){
 X<-x$X;d<-X$d;Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("design",x$design)
 for(sc in SC20){
  y<-scenario19(x$A,sc);A<-y$A;B<-y$B;L<-layers19(A,B)
  put("coverage",cbind(scenario=sc,L$counts))
  bank<-L
  bank$groups<-lapply(L$groups,function(b){idx<-seq19(b);seq<-sapply(1:4,function(t)b$S[[t]][idx[,t]]);list(seq=matrix(seq,nrow(idx),4),idx=idx,H=b$H)})
  names(bank$groups)<-names(L$groups)
  members0<-t(vapply(which(A$worlds$feedback_id=="closure"),function(j)matchworld18(A$worlds[j,],bank),integer(2)))
  for(context in x$design$context_id[!duplicated(x$design$context_id)&x$design$context_id%in%X$D$context_id[X$D$scenario==sc]]){
   ca<-X$D[X$D$context_id==context,];T<-template19(d,A,ca,X$paths$path_id);st<-stop19(d,ca)
   # Full fixed-world oracle values, stop-sandwich pruning inherited from M19.
   rect<-vapply(seq_along(L$groups),function(i)oracle19(T,L$groups[[i]]$H,B$worlds$train_success[i],d,TRUE),0.0)
   oracle0<-oracle19(T,kernel19(A),A$worlds$train_success,d)
   prev<-x$oracle[x$oracle$context_id==context,];gate9(near9(oracle0,prev$oracle[match(A$worlds$environment,prev$environment)],1e-9),"M20_ORACLE_INHERITANCE")
   or<-lapply(seq_along(L$groups),function(i){
    v<-if(rect[i]<=st+1e-12)rep(st,L$counts$trajectories[i]) else oracle_group19(T,L$groups[[i]],bank$groups[[i]]$idx,B$worlds$train_success[i],d)
    gate9(min(v)>=st-1e-10&&max(v)<=rect[i]+1e-10,"M20_ORACLE_NESTING");v
   })
   cl<-which(A$worlds$feedback_id=="closure")
   pv<-vapply(seq_len(nrow(members0)),function(j)or[[members0[j,1]]][members0[j,2]],0.0)
   gate9(max(abs(pv-oracle0[cl]))<1e-9,"M20_ORACLE_PANEL")
   put("oracle_groups",cbind(context_id=context,L$counts,rectangular_upper=rect,oracle_min=vapply(or,min,0.0),oracle_max=vapply(or,max,0.0),oracle_method=ifelse(rect<=st+1e-12,"STOP_SANDWICH","EXACT_DP")))
   outer<-graph16(d,B,ca,X$paths$path_id,"hidden")
   master<-A[c("worlds","kernels","demand")];members<-members0;oracle<-oracle0
   # Warm start with context-specific already admitted M18 rows.
   warm<-x$warm[x$warm$context_id==context,];warm<-warm[!duplicated(warm$environment),]
   if(nrow(warm))for(j in seq_len(nrow(warm))){
    w<-warm[j,];i<-match(KEY18(w$base_environment,w$path_id),names(bank$groups));sq<-as.numeric(w[paste0("s",1:4)])
    ss<-bank$groups[[i]]$seq;k<-which(rowSums(ss==matrix(sq,nrow(ss),4,byrow=TRUE))==4)
    gate9(length(k)==1&&w$environment==env18(B,i,sq)&&!w$environment%in%master$worlds$environment,"M20_WARM")
    z<-addworld18(A,B,i,sq);master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels);members<-rbind(members,c(i,k));oracle<-c(oracle,or[[i]][k])
    put("warm_rows",data.frame(context_id=context,environment=w$environment,base_environment=w$base_environment,path_id=w$path_id,s1=sq[1],s2=sq[2],s3=sq[3],s4=sq[4],oracle=or[[i]][k]))
   }
   g<-p<-NULL;seeded<-NULL
   rebuild<-function(){
    g<<-graph16(d,master,ca,X$paths$path_id,"hidden")
    gate9(identical(g$env,master$worlds$environment),"M20_MASTER_ORDER")
    p<<-seed11(g,"flex");seeded<<-NULL
   }
   rebuild()
   for(si in which(x$design$context_id==context)){
    design<-x$design[si,];cap<-design$cap;rc<-design$regret_cap;slice<-design$slice
    # Reuse the same context master and its columns across all weights/slices.
    queries<-list()
    solveq<-function(w){
     query_id<-sprintf("%s:%s:%02d",context,slice,length(queries)+1L)
     lower<- -Inf;upper<-Inf;best<-NULL;upperid<-NA_character_;done<-FALSE
     for(round in seq_len(LIMIT20)){
      if(is.finite(rc)&&!identical(seeded,c(cap,rc))){
       seed<-phase15(p,spec15(g,cap,0,"regret",oracle),oracle)
       gate9(-seed$lower<=rc+EPS20,"M20_REGRET_SEED");seeded<<-c(cap,rc)
      }
      key<-data.frame(context_id=context,slice=slice,query_id=query_id,round=round,run_id=sprintf("%s:%02d",query_id,round))
      s<-phase20(p,spec20(g,w,cap,rc,oracle),oracle)
      sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
      q<-separate18(outer,bank,rules,sup);m<-matrix11(s$v,g);i<-which(g$worlds$feedback_id=="closure")
      cv<-t(vapply(seq_len(nrow(members)),function(j)q$values[[members[j,1]]][members[j,2],],numeric(3)))
      gate9(max(abs(cv-m[i,c("E","D","U")]))<1e-9,"M20_PANEL_REPLAY")
      R<-lapply(seq_along(or),function(j)or[[j]]-q$values[[j]][,"U"])
      gr<-vapply(R,max,0.0);j<-which.max(gr);k<-which.max(R[[j]])
      f<-m[-i,,drop=FALSE];rfin<-max(oracle[-i]-f[,"U"])
      ex<-c(E=min(q$ex["E"],f[,"E"]),D=max(q$ex["D"],f[,"D"]),U=min(q$ex["U"],f[,"U"]),R=max(gr,rfin))
      names(ex)<-c("E","D","U","R")
      gate9(min(vapply(R,min,0.0))>=-1e-8&&min(oracle-m[,"U"])>=-1e-8,"M20_REGRET_NONNEGATIVE")
      feasible<-ex["D"]<=cap+EPS20&&ex["R"]<=rc+EPS20
      val<-unname(w*ex["E"]+(1-w)*ex["U"])
      if(feasible&&val>lower){lower<-val;best<-cbind(key,w=w,E=unname(ex["E"]),D=unname(ex["D"]),U=unname(ex["U"]),R=unname(ex["R"]))}
      if(s$upper<upper){upper<-s$upper;upperid<-key$run_id}
      gate9(lower<=upper+GAP20,"M20_NESTING")
      done<-is.finite(lower)&&upper-lower<=GAP20
      status<-if(done)"CLOSED_NUMERIC"else if(round==LIMIT20)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
      viol<-c(E=if(w>0)unname(s$G["E"]-ex["E"])else -Inf,D=unname(ex["D"]-cap),U=if(w<1)unname(s$G["U"]-ex["U"])else -Inf,R=if(is.finite(rc))unname(ex["R"]-rc)else -Inf)
      put("rounds",cbind(key,w=w,cap=cap,regret_cap=rc,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,restricted_E=unname(s$G["E"]),restricted_D=unname(-s$G["safe"]),restricted_U=unname(s$G["U"]),restricted_R=unname(-s$G["R"]),full_E=unname(ex["E"]),full_D=unname(ex["D"]),full_U=unname(ex["U"]),full_R=unname(ex["R"]),candidate_score=val,feasible=feasible,incumbent_lower=if(is.finite(lower))lower else NA_real_,incumbent_upper=upper,gap=if(is.finite(lower))upper-lower else NA_real_,price=s$price,iterations=s$iterations,columns=s$columns,terms=q$terms,completion_nodes=q$completed,status=status))
      put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
      put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
      put("group_extrema",tag11(key,cbind(q$groups,regret_max=gr)))
      wh<-rbind(q$where,R=c(j,k));add<-character()
      for(metric in c("E","D","U","R")){
       a<-wh[metric,];sq<-bank$groups[[a[1]]]$seq[a[2],];env<-env18(B,a[1],sq)
       new<-status=="CONTINUE"&&viol[metric]>EPS20&&!env%in%c(g$env,add)
       ce<-if(metric=="R")gr[j]else q$ex[metric]
       put("separation",cbind(key,metric=metric,closure_extreme=unname(ce),full_extreme=unname(ex[metric]),environment=env,base_environment=B$worlds$base_environment[a[1]],path_id=B$worlds$path_id[a[1]],s1=sq[1],s2=sq[2],s3=sq[3],s4=sq[4],violation=if(is.finite(viol[metric]))unname(viol[metric])else NA_real_,added=new))
       if(new){z<-addworld18(A,B,a[1],sq);master$worlds<<-rbind(master$worlds,z$worlds);master$kernels<<-rbind(master$kernels,z$kernels);members<<-rbind(members,as.integer(a));oracle<<-c(oracle,or[[a[1]]][a[2]]);add<-c(add,env)}
      }
      cat(key$run_id,"w",sprintf("%.7f",w),"master",g$W,"E D U R",sprintf("%.7f",ex),"scoregap",sprintf("%.3g",upper-lower),"added",length(add),status,"\n");flush.console()
      if(status!="CONTINUE")break
      gate9(length(add)>0,"M20_NO_SEPARATING_ROW");rebuild()
     }
     gate9(!is.null(best),"M20_NO_FULL_FEASIBLE_WITNESS")
     ans<-data.frame(context_id=context,slice=slice,query_id=query_id,w=w,cap=cap,regret_cap=rc,E=best$E,D=best$D,U=best$U,R=best$R,lower=lower,upper=upper,gap=upper-lower,witness_run=best$run_id,upper_run=upperid,rounds=round,status=if(done)"CLOSED_NUMERIC"else"ROUND_LIMIT_BOUNDED")
     put("queries",ans);ans
    }
    # Adaptively refine weight intervals. The interpolation certificate remains
    # valid if a numerical/time-query budget is reached: report residual.
    queries[[1]]<-solveq(0);queries[[2]]<-solveq(1)
    repeat {
     Q<-bind9(queries);Q<-Q[order(Q$w),];n<-nrow(Q)
     ints<-lapply(seq_len(n-1L),function(i)interval20(Q[i,],Q[i+1L,]))
     gap<-vapply(ints,`[[`,0.0,"gap");k<-which.max(gap)
     if(max(gap)<=RES20||length(queries)>=MAXQ20)break
     w<-ints[[k]]$at;lo<-Q$w[k];hi<-Q$w[k+1]
     if(w<=lo+1e-9||w>=hi-1e-9)w<-(lo+hi)/2
     if(min(abs(Q$w-w))<1e-12)break
     queries[[length(queries)+1L]]<-solveq(w)
    }
    Q<-bind9(queries);Q<-Q[order(Q$w),]
    ints<-lapply(seq_len(nrow(Q)-1L),function(i){
     a<-Q[i,];b<-Q[i+1L,];z<-interval20(a,b)
     data.frame(context_id=context,slice=slice,left_query=a$query_id,right_query=b$query_id,w_left=a$w,w_right=b$w,max_score_gap=z$gap,w_at_gap=z$at,crossing=z$cross,status=if(z$gap<=RES20)"CERTIFIED_RESOLUTION"else"BOUNDED_RESIDUAL")
    })
    I<-bind9(ints);put("intervals",I);put("slices",data.frame(context_id=context,slice=slice,cap=cap,regret_cap=rc,queries=nrow(Q),rounds=sum(Q$rounds),max_score_gap=max(I$max_score_gap),status=if(max(I$max_score_gap)<=RES20)"CERTIFIED_RESOLUTION"else"BOUNDED_RESIDUAL",master_worlds=g$W))
    cat(context,slice,"queries",nrow(Q),"max preference gap",max(I$max_score_gap),"\n");flush.console()
   }
   rm(p,g,outer,or);invisible(gc())
  }
 }
 T<-lapply(Z,bind9);dir.create(dest,recursive=TRUE,showWarnings=FALSE)
 for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(T)
}
