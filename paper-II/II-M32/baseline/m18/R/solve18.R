solve18<-function(x,bank,dest){
 A<-x$A;B<-x$B;X<-x$X;Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
 put("coverage",bank$counts)
 old<-A$full_bounds
 for(context in unique(Q18$context_id)){
  ca<-X$D[X$D$context_id==context,];outer<-graph16(X$d,B,ca,X$paths$path_id,"hidden")
  master<-A[c("worlds","kernels","demand")];members<-t(vapply(which(master$worlds$feedback_id=="closure"),function(j)matchworld18(master$worlds[j,],bank),integer(2)))
  for(k in which(Q18$context_id==context)){
   b<-Q18[k,];inh<-old[old$context_id==context&old$objective==b$objective,];gate9(nrow(inh)==1,"M18_INHERITED_CELL")
   lower<-inh$witness_lower;upper<-inh$panel_upper;best<-"M17";bestweight<-inh$panel_weight;ubid<-"M17";done<-FALSE
   for(it in seq_len(LIMIT18)){
    key<-data.frame(context_id=context,objective=b$objective,round=it,run_id=sprintf("%s:%s:%02d",context,b$objective,it))
    g<-graph16(X$d,master,ca,X$paths$path_id,"hidden");oracle<-rep(0,g$W);p<-seed11(g,"flex")
    if(b$floor>0){seed<-phase15(p,spec15(g,b$cap,0,"employment",oracle),oracle);gate9(seed$lower>=b$floor-EPS18,"M18_MANDATE_SEED")}
    s<-phase15(p,spec15(g,b$cap,b$floor,b$target,oracle),oracle)
    sup<-data.frame(column=s$ids,lambda=s$lambda);rules<-bind9(lapply(s$ids,function(id)cbind(column=id,p$rules[[id]])))
    q<-separate18(outer,bank,rules,sup);m<-matrix11(s$v,g);i<-which(g$worlds$feedback_id=="closure")
    gate9(nrow(members)==length(i)&&identical(g$env,master$worlds$environment),"M18_MASTER_ORDER")
    cv<-t(vapply(seq_len(nrow(members)),function(j)q$values[[members[j,1]]][members[j,2],],numeric(3)))
    gate9(max(abs(cv-m[i,c("E","D","U")]))<1e-9,"M18_PANEL_REPLAY")
    f<-m[-i,,drop=FALSE];ex<-c(E=min(q$ex["E"],f[,"E"]),D=max(q$ex["D"],f[,"D"]),U=min(q$ex["U"],f[,"U"]))
    wt<-if(ex["D"]<=b$cap+1e-12)1 else b$cap/ex["D"]
    # Stop is a lawful full-world zero-employment, zero-distress policy. For
    # a floor-constrained objective, use only a feasible unscaled candidate.
    witness<-if(b$floor==0)unname(wt*ex["E"]) else if(ex["E"]>=b$floor-1e-10&&ex["D"]<=b$cap+1e-10)unname(ex["U"]) else NA_real_
    if(!is.na(witness)&&witness>lower){lower<-witness;best<-key$run_id;bestweight<-wt}
    if(s$upper<upper){upper<-s$upper;ubid<-key$run_id}
    gate9(lower<=upper+GAP18,"M18_BOUND_NESTING")
    done<-upper-lower<=GAP18
    add<-character();why<-character()
    # Full-world constraint separation. Restricted pricing guarantees upper
    # bounds even if the candidate violates a row not currently in the master.
    viol<-c(E=if(b$target=="employment")s$lower-ex["E"] else b$floor-ex["E"],D=ex["D"]-b$cap,U=if(b$target=="utility")s$lower-ex["U"] else -Inf)
    names(viol)<-c("E","D","U")
    status<-if(done)"CLOSED_NUMERIC" else if(it==LIMIT18)"ROUND_LIMIT_BOUNDED" else "CONTINUE"
    put("rounds",cbind(key,cap=b$cap,floor=b$floor,master_worlds=g$W,restricted_lower=s$lower,restricted_upper=s$upper,restricted_E=unname(s$G["E"]),restricted_D=unname(-s$G["safe"]),restricted_U=unname(s$G["U"]),full_E=unname(ex["E"]),full_D=unname(ex["D"]),full_U=unname(ex["U"]),candidate_lower=witness,stop_mix_weight=wt,incumbent_lower=lower,incumbent_upper=upper,gap=upper-lower,price=s$price,iterations=s$iterations,columns=s$columns,terms=q$terms,completion_nodes=q$completed,status=status))
    put("support",tag11(key,sup));put("rules",tag11(key,rules));put("dual",tag11(key,data.frame(row=s$spec$rows,rhs=s$spec$b,multiplier=s$y)))
    put("group_extrema",tag11(key,q$groups));put("first_actions",tag11(key,data.frame(action=ACTION11,probability=as.numeric(s$first[1,]))))
    for(metric in c("E","D","U")){
     a<-q$where[metric,];sq<-bank$groups[[a[1]]]$seq[a[2],]
     env<-env18(B,a[1],sq)
     new<-status=="CONTINUE"&&viol[metric]>EPS18&&!env%in%c(g$env,add)
     put("separation",cbind(key,metric=metric,closure_extreme=unname(q$ex[metric]),full_extreme=unname(ex[metric]),environment=env,base_environment=B$worlds$base_environment[a[1]],path_id=B$worlds$path_id[a[1]],s1=sq[1],s2=sq[2],s3=sq[3],s4=sq[4],violation=if(is.finite(viol[metric]))unname(viol[metric])else NA_real_,added=new))
     if(new){
      z<-addworld18(A,B,a[1],sq);master$worlds<-rbind(master$worlds,z$worlds);master$kernels<-rbind(master$kernels,z$kernels);members<-rbind(members,as.integer(a));add<-c(add,env)
     }
    }
    cat(key$run_id,"master",g$W,"full",sprintf("%.9f",ex),"interval",sprintf("%.9f",c(lower,upper)),"gap",sprintf("%.3g",upper-lower),"added",length(add),status,"\n");flush.console()
    rm(g,p,s,q);invisible(gc())
    if(status!="CONTINUE")break
    gate9(length(add)>0,"M18_NO_SEPARATING_ROW")
   }
   put("refined",data.frame(context_id=context,objective=b$objective,cap=b$cap,floor=b$floor,status=if(done)"CLOSED_NUMERIC"else"ROUND_LIMIT_BOUNDED",m17_lower=inh$witness_lower,m17_upper=inh$panel_upper,lower=lower,upper=upper,gap=upper-lower,lower_source=best,upper_source=ubid,lower_mix_weight=bestweight,rounds=it,master_worlds=nrow(master$worlds)))
  }
 }
 T<-lapply(Z,bind9);dir.create(dest,recursive=TRUE,showWarnings=FALSE)
 for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
 invisible(T)
}
