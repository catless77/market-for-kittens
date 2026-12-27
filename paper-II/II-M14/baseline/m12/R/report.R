EPS12<-1e-6
factor12<-c("cash","outside_reward","train_success","train_tokens","pass_scale")
ix12<-function(S,id,menu,mode,obj){
  j<-which(S$case_id==id&S$menu==menu&S$information==mode&S$objective==obj)
  gate9(length(j)==1,"M12_SUMMARY_KEY");S[j,,drop=FALSE]
}
slack12<-function(C,id,menu,mode){
  x<-C[C$case_id==id&C$menu==menu&C$information==mode&C$objective=="mandate"&C$phase=="feasibility",,drop=FALSE]
  gate9(nrow(x)==1,"M12_SLACK_KEY");c(max(0,-x$upper),max(0,-x$lower))
}
classification12<-function(a,b,lo,hi){
  if(a!="OPTIMAL_CERTIFIED"){
    if(b=="OPTIMAL_CERTIFIED")return("FEASIBILITY_RESCUE")
    return("INFEASIBLE_BOTH")
  }
  gate9(b=="OPTIMAL_CERTIFIED","M12_NESTED_FEASIBILITY")
  gate9(hi>=-TOL11,"M12_NESTED_VALUE")
  if(lo>EPS12)"GAIN_CERTIFIED"else if(hi<=EPS12)"EPS_EQUIVALENT"else"UNRESOLVED_NEAR_EPS"
}
contrasts12<-function(D,S,C){
  out<-list()
  for(i in seq_len(nrow(D))){
    ca<-D[i,];id<-ca$case_id
    add<-function(axis,am,ai,bm,bi,obj){
      a<-ix12(S,id,am,ai,obj);b<-ix12(S,id,bm,bi,obj)
      lo<-b$lower-a$upper;hi<-b$upper-a$lower
      d<-c(NA_real_,NA_real_)
      if(obj=="mandate"){
        v<-slack12(C,id,am,ai);w<-slack12(C,id,bm,bi);d<-c(v[1]-w[2],v[2]-w[1])
        gate9(d[2]>=-TOL11,"M12_NESTED_SLACK")
      }
      out[[length(out)+1L]]<<-cbind(prefix12(ca),axis=axis,from_menu=am,from_information=ai,to_menu=bm,to_information=bi,objective=obj,from_status=a$status,to_status=b$status,
        gain_lo=lo,gain_hi=hi,gain_class=classification12(a$status,b$status,lo,hi),slack_reduction_lo=d[1],slack_reduction_hi=d[2])
    }
    if(ca$panel%in%c("benchmark","factorial","horizon"))for(obj in c("maximin","mandate")){
      add("evidence","basic","none","evidence","none",obj)
      add("training","evidence","none","full","none",obj)
    }
    for(mode in modes12(ca))for(obj in c("maximin","mandate"))add("outside","full_no_exit",mode,"full",mode,obj)
    if(ca$panel=="information")for(menu in c("full","full_no_exit"))for(obj in c("maximin","mandate","minimax_regret")){
      add("information",menu,"none",menu,"probe_relative",obj)
      add("information",menu,"none",menu,"free_relative",obj)
      add("information",menu,"probe_relative",menu,"free_relative",obj)
    }
  }
  bind9(out)
}
exit12<-function(D,S,d){
  a<-d$dyn
  bind9(lapply(seq_len(nrow(D)),function(i){
    ca<-D[i,];x<-ix12(S,ca$case_id,"full","none","maximin");n<-ix12(S,ca$case_id,"full_no_exit","none","maximin")
    u<-if(ca$cash>=a$stop_tokens)a$stop_reward+sum(a$discount^seq_len(ca$H-1))*ca$outside_reward+a$discount^ca$H*a$terminal_outside else NA_real_
    lo<-x$lower-u;hi<-x$upper-u
    if(is.finite(u))gate9(hi>=-TOL11,"M12_EXIT_DOMINANCE")
    cl<-if(is.na(u))"UNAVAILABLE_AT_ROOT"else if(lo>EPS12)"STRICT_GAIN_OVER_IMMEDIATE_EXIT"else if(hi<=EPS12)"IMMEDIATE_EXIT_EPS_OPTIMAL"else"UNRESOLVED_NEAR_EPS"
    cbind(prefix12(ca),direct_exit_value=u,gain_lo=lo,gain_hi=hi,classification=cl,full_lower=x$lower,full_upper=x$upper,noexit_lower=n$lower,noexit_upper=n$upper,witness_worst_employment=x$worst_employment,witness_max_outside=x$max_outside)
  }))
}
frontiers12<-function(D,X){
  a<-merge(D[D$panel=="fallback",],X,by=c("case_id","scenario","cash"),sort=FALSE)
  bind9(lapply(split(a,key9(a,c("scenario","cash"))),function(d){
    d<-d[order(d$outside_reward),];gate9(all(head(d$gain_hi,-1)+TOL11>=tail(d$gain_lo,-1)),"M12_EXIT_MONOTONIC")
    g<-d$outside_reward[d$classification=="STRICT_GAIN_OVER_IMMEDIATE_EXIT"];o<-d$outside_reward[d$classification=="IMMEDIATE_EXIT_EPS_OPTIMAL"]
    data.frame(scenario=d$scenario[1],cash=d$cash[1],tested=paste(sprintf("%.2f",d$outside_reward),collapse=";"),
      largest_strict_gain=if(length(g))max(g)else NA_real_,first_eps_optimal=if(length(o))min(o)else NA_real_,
      unresolved=sum(d$classification=="UNRESOLVED_NEAR_EPS"),strict_gain_cells=length(g),eps_optimal_cells=length(o))
  }))
}
runway12<-function(D,S){
  a<-merge(D[D$panel=="horizon",c("case_id","scenario","cash","H")],S[S$objective=="mandate"&S$information=="none",],by=c("case_id","scenario","cash"))
  bind9(lapply(split(a,key9(a,c("scenario","H","menu"))),function(x){
    grid<-sort(x$cash);good<-sort(x$cash[x$status=="OPTIMAL_CERTIFIED"])
    data.frame(scenario=x$scenario[1],H=x$H[1],menu=x$menu[1],tested=paste(grid,collapse=";"),feasible=paste(good,collapse=";"),first_tested=if(length(good))min(good)else NA_real_,exhaustive=all(0:max(grid)%in%grid))
  }))
}
fact_metric12<-function(D,S,C,G,X){
  a<-D[D$panel=="factorial",];z<-list()
  for(i in seq_len(nrow(a))){
    ca<-a[i,];id<-ca$case_id;u<-ix12(S,id,"full","none","maximin");m<-ix12(S,id,"full","none","mandate");s<-slack12(C,id,"full","none");x<-X[X$case_id==id,]
    select<-function(axis,obj,cols){q<-G[G$case_id==id&G$axis==axis&G$objective==obj&G$from_information=="none"&G$to_information=="none",];gate9(nrow(q)==1,"M12_FACTOR_CONTRAST");as.numeric(q[cols])}
    v<-rbind(full_utility=c(u$lower,u$upper),full_mandate_slack=s,
      outside_value=select("outside","maximin",c("gain_lo","gain_hi")),
      evidence_slack_reduction=select("evidence","mandate",c("slack_reduction_lo","slack_reduction_hi")),
      training_slack_reduction=select("training","mandate",c("slack_reduction_lo","slack_reduction_hi")),
      mandate_feasible=rep(as.numeric(m$status=="OPTIMAL_CERTIFIED"),2),
      exit_gap=c(x$gain_lo,x$gain_hi))
    z[[length(z)+1L]]<-tag11(ca[c("case_id","scenario",factor12)],data.frame(metric=rownames(v),lo=v[,1],hi=v[,2]))
  }
  bind9(z)
}
effects12<-function(M){
  z<-list()
  for(sc in unique(M$scenario))for(m in unique(M$metric)){
    a<-M[M$scenario==sc&M$metric==m,]
    for(f in c(as.list(factor12),combn(factor12,2,simplify=FALSE))){
      group<-split(a,key9(a,setdiff(factor12,f)));L<-H<-numeric(length(group));k<-0
      for(g in group){
        k<-k+1;gate9(nrow(g)==2^length(f),"M12_FACTOR_COVERAGE")
        signs<-rep(1,nrow(g))
        for(j in f)signs<-signs*ifelse(g[[j]]==max(a[[j]]),1,-1)
        L[k]<-sum(ifelse(signs>0,g$lo,-g$hi));H[k]<-sum(ifelse(signs>0,g$hi,-g$lo))
      }
      z[[length(z)+1L]]<-data.frame(scenario=sc,metric=m,factor1=f[1],factor2=if(length(f)==2)f[2]else"",
        contexts=length(L),effect_lo=mean(L),effect_hi=mean(H),context_min_lower=min(L),context_max_upper=max(H),
        positive=sum(L>EPS12),negative=sum(H< -EPS12),eps_zero=sum(L>= -EPS12&H<=EPS12),uncertain=sum(!(L>EPS12|H< -EPS12|(L>= -EPS12&H<=EPS12))))
    }
  }
  bind9(z)
}
switches12<-function(D,S,G,X){
  z<-list();a<-D[D$panel=="factorial",]
  for(sc in unique(a$scenario))for(f in factor12){
    d<-a[a$scenario==sc,]
    for(q in split(d,key9(d,setdiff(factor12,f)))){
      q<-q[order(q[[f]]),];gate9(nrow(q)==2,"M12_PAIR")
      id<-q$case_id
      values<-function(id){
        at<-function(axis,obj){x<-G[G$case_id==id&G$axis==axis&G$objective==obj&G$from_information=="none"&G$to_information=="none",];gate9(nrow(x)==1,"M12_SWITCH_KEY");x$gain_class}
        c(mandate=ix12(S,id,"full","none","mandate")$status,exit=X$classification[X$case_id==id],evidence=at("evidence","mandate"),training=at("training","mandate"),outside=at("outside","maximin"))
      }
      l<-values(id[1]);h<-values(id[2]);z[[length(z)+1L]]<-data.frame(scenario=sc,factor=f,low_case=id[1],high_case=id[2],low=q[[f]][1],high=q[[f]][2],
        as.list(setNames(l,paste0(names(l),"_low"))),as.list(setNames(h,paste0(names(h),"_high"))),changed=sum(l!=h),check.names=FALSE)
    }
  }
  bind9(z)
}
report12<-function(D,S,C,d){
  G<-contrasts12(D,S,C);X<-exit12(D,S,d);M<-fact_metric12(D,S,C,G,X)
  list(contrasts=G,exit=X,exit_frontiers=frontiers12(D,X),runway=runway12(D,S),factorial_metrics=M,factorial_effects=effects12(M),factorial_switches=switches12(D,S,G,X))
}
