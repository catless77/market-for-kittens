solve19<-function(x,dest){
 X<-x$X;d<-X$d;Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 for(sc in unique(X$D$scenario)){
  y<-scenario19(x$A,sc);A<-y$A;B<-y$B;L<-layers19(A,B)
  put("coverage",cbind(scenario=sc,L$counts))
  Hmaster<-kernel19(A)
  exact<-sc=="low_heavy_J3_B26"
  if(exact){
   bank<-L
   bank$groups<-lapply(L$groups,function(b){idx<-seq19(b);seq<-sapply(1:4,function(t)b$S[[t]][idx[,t]]);list(seq=matrix(seq,nrow(idx),4),idx=idx,H=b$H)})
   names(bank$groups)<-names(L$groups)
   members0<-t(vapply(which(A$worlds$feedback_id=="closure"),function(j)matchworld18(A$worlds[j,],bank),integer(2)))
  }
  for(id in X$D$context_id[X$D$scenario==sc]){
   ca<-X$D[X$D$context_id==id,];T<-template19(d,A,ca,X$paths$path_id);st<-stop19(d,ca)
   put("state_dag",data.frame(context_id=id,t=1:5,states=T$n,histories=T$hist))
   rect<-vapply(seq_along(L$groups),function(i)oracle19(T,L$groups[[i]]$H,B$worlds$train_success[i],d,TRUE),0.0)
   oracle0<-oracle19(T,Hmaster,A$worlds$train_success,d)
   gate9(min(oracle0)>=st-1e-10&&min(rect)>=st-1e-10,"M19_STOP_FLOOR")
   put("initial_oracle",data.frame(context_id=id,environment=A$worlds$environment,feedback_id=A$worlds$feedback_id,oracle=oracle0))
   count<-L$counts$trajectories
   mins<-maxs<-rep(NA_real_,length(count));mode<-rep("RELAXED_BOUND",length(count));ncalc<-numeric(length(count))
   if(exact){
    or<-lapply(seq_along(L$groups),function(i){
     if(rect[i]<=st+1e-12){v<-rep(st,count[i]);mode[i]<<-"STOP_SANDWICH"}else{
      v<-oracle_group19(T,L$groups[[i]],bank$groups[[i]]$idx,B$worlds$train_success[i],d);mode[i]<<-"EXACT_DP";ncalc[i]<<-length(v)
     }
     gate9(min(v)>=st-1e-10&&max(v)<=rect[i]+1e-10,"M19_ORACLE_NESTING")
     mins[i]<<-min(v);maxs[i]<<-max(v);v
    })
    cl<-which(A$worlds$feedback_id=="closure");pv<-vapply(seq_len(nrow(members0)),function(j)or[[members0[j,1]]][members0[j,2]],0.0)
    gate9(max(abs(pv-oracle0[cl]))<1e-9,"M19_ORACLE_PANEL")
   }else{
    # No enumeration of J1/J2 sequences. The optimistic oracle relaxation
    # already coincides numerically with the feasible stop lower witness.
    gate9(max(rect)<=st+EPS19&&max(oracle0)<=st+EPS19,"M19_STOP_NOT_CLOSED")
    mode[]<-"STOP_SANDWICH";mins[]<-st;maxs<-pmax(st,rect)
   }
   put("oracle_groups",cbind(context_id=id,L$counts,rectangular_upper=rect,oracle_lower=mins,oracle_upper=maxs,oracle_method=mode,explicit_oracle_dp=ncalc))
   ih<-x$old[x$old$context_id==id&x$old$objective=="regret",];gate9(nrow(ih)==1,"M19_M18_INHERITANCE")
   low0<-max(0,-ih$upper);up0<- -ih$lower
   if(!exact){
    ub<-max(0,max(rect,oracle0)-st)+1e-9
    gate9(ub<=up0+EPS19&&low0<=ub+EPS19,"M19_INHERITED_NESTING")
    put("refined",data.frame(context_id=id,scenario=sc,status="CLOSED_STOP_SANDWICH",m18_lower=low0,m18_upper=up0,lower=0,upper=ub,gap=ub,lower_source="REGRET_NONNEGATIVE",upper_source="STOP_RELAXATION",rounds=0,master_worlds=nrow(A$worlds),closure_trajectories=sum(count),oracle_dp=sum(ncalc),first_stop=1))
    cat(id,"STOP",sum(count),"closure trajectories certified by bound, max optimistic",sprintf("%.12f",max(rect)),"finite/panel",sprintf("%.12f",max(oracle0)),"regret upper",ub,"\n");flush.console();next
   }
   # Exact finite-support minimax regret, via the inherited negative regret
   # master objective. Convert to *positive* regret interval at reporting.
   master<-A[c("worlds","kernels","demand")];members<-members0;oracle<-oracle0
   outer<-graph16(d,B,ca,X$paths$path_id,"hidden")
   low<-low0;up<-up0;lid<-"M18";uid<-"M18";bst<-NA_real_;done<-FALSE
   for(it in seq_len(LIMIT19)){
    key<-data.frame(context_id=id,round=it,run_id=sprintf("%s:regret:%02d",id,it))
    g<-graph16(d,master,ca,X$paths$path_id,"hidden");gate9(identical(g$env,master$worlds$environment),"M19_MASTER_ORDER")
    p<-seed11(g,"flex");s<-phase15(p,spec15(g,1,0,"regret",oracle),oracle)
    sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(c)cbind(column=c,p$rules[[c]])))
    q<-separate18(outer,bank,rules,sup);m<-matrix11(s$v,g);i<-which(g$worlds$feedback_id=="closure")
    cv<-t(vapply(seq_len(nrow(members)),function(j)q$values[[members[j,1]]][members[j,2],],numeric(3)))
    gate9(max(abs(cv-m[i,c("E","D","U")]))<1e-9,"M19_PANEL_REPLAY")
    R<-lapply(seq_along(or),function(j)or[[j]]-q$values[[j]][,"U"])
    gate9(min(vapply(R,min,0.0))>=-1e-9&&min(oracle-m[,"U"])>=-1e-9,"M19_REGRET_NONNEGATIVE")
    gr<-vapply(R,max,0.0);j<-which.max(gr);k<-which.max(R[[j]])
    fr<-max(oracle[-i]-m[-i,"U"]);full<-max(gr,fr)
    put("group_regret",cbind(key,q$groups,oracle_min=mins,oracle_max=maxs,regret_min=vapply(R,min,0.0),regret_max=gr))
    restricted<-max(oracle-m[,"U"]);gate9(abs(restricted+s$lower)<1e-9,"M19_PRIMAL_SIGN")
    lb<-max(0,-s$upper);ub<-max(0,full)+1e-9
    if(lb>low){low<-lb;lid<-key$run_id}
    if(ub<up){up<-ub;uid<-key$run_id;bst<-s$first[1,match("stop",ACTION11)]}
    gate9(low<=up+GAP19,"M19_NESTING")
    done<-up-low<=GAP19
    status<-if(done)"CLOSED_NUMERIC"else if(it==LIMIT19)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
    sq<-bank$groups[[j]]$seq[k,];env<-env18(B,j,sq)
    new<-status=="CONTINUE"&&gr[j]>restricted+EPS19&&!env%in%g$env
    put("rounds",cbind(key,master_worlds=g$W,restricted_regret=restricted,restricted_lower=lb,restricted_upper=restricted,negative_master_upper=s$upper,full_regret=full,finite_regret=fr,closure_regret=gr[j],incumbent_lower=low,incumbent_upper=up,gap=up-low,price=s$price,iterations=s$iterations,columns=s$columns,terms=q$terms,completion_nodes=q$completed,status=status,first_stop=s$first[1,match("stop",ACTION11)]))
    put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
    put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
    put("separation",cbind(key,environment=env,base_environment=B$worlds$base_environment[j],path_id=B$worlds$path_id[j],s1=sq[1],s2=sq[2],s3=sq[3],s4=sq[4],oracle=or[[j]][k],utility=q$values[[j]][k,"U"],regret=gr[j],violation=gr[j]-restricted,added=new))
    cat(key$run_id,"master",g$W,"restricted regret",sprintf("%.9f",restricted),"full",sprintf("%.9f",full),"interval",sprintf("%.9f",c(low,up)),"gap",sprintf("%.3g",up-low),"added",new,status,"\n");flush.console()
    if(status!="CONTINUE")break
    gate9(new,"M19_NO_ADVERSE_ROW")
    z<-addworld18(A,B,j,sq);master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels);members<-rbind(members,c(j,k));oracle<-c(oracle,or[[j]][k]);rm(g,p,s,q,R);invisible(gc())
   }
   put("refined",data.frame(context_id=id,scenario=sc,status=if(done)"CLOSED_NUMERIC"else"ROUND_LIMIT_BOUNDED",m18_lower=low0,m18_upper=up0,lower=low,upper=up,gap=up-low,lower_source=lid,upper_source=uid,rounds=it,master_worlds=nrow(master$worlds),closure_trajectories=sum(count),oracle_dp=sum(ncalc),first_stop=bst))
   rm(or,outer);invisible(gc())
  }
 }
 T<-lapply(Z,bind9);dir.create(dest,recursive=TRUE,showWarnings=FALSE)
 for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(T)
}
