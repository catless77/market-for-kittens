EPS13<-1e-6
regime13<-function(disclosure,information)if(disclosure=="hidden")paste0("hidden_",information)else paste0(disclosure,"_revealed")
aggregate13<-function(D,S,C){
  S$regime<-mapply(regime13,S$disclosure,S$information,USE.NAMES=FALSE)
  ckey<-c("context_id","group","information","menu","objective")
  F<-C[C$phase=="feasibility",]
  z<-list()
  for(a in split(S,key9(S,c("context_id","regime","menu","objective")))){
    id<-a$context_id[1];r<-a$regime[1];m<-a$menu[1];obj<-a$objective[1]
    expected<-switch(r,hidden_none=1L,hidden_free=1L,hidden_probe=1L,train_revealed=3L,screen_revealed=2L,both_revealed=6L)
    gate9(nrow(a)==expected&&!anyDuplicated(a$group),"M13_AGGREGATE_BRANCH")
    status<-if(all(a$status=="OPTIMAL_CERTIFIED"))"OPTIMAL_CERTIFIED"else"INFEASIBLE_CERTIFIED"
    slack<-c(NA_real_,NA_real_)
    if(obj=="mandate"){
      f<-F[match(key9(a,ckey),key9(F,ckey)),];gate9(nrow(f)==nrow(a)&&all(is.finite(f$lower)),"M13_AGG_SLACK")
      slack<-c(max(pmax(0,-f$upper)),max(pmax(0,-f$lower)))
    }
    value<-c(NA_real_,NA_real_);stats<-setNames(rep(NA_real_,8),c("worst_utility","worst_employment","worst_distress","max_regret","min_skill","max_skill","min_outside","max_outside"))
    if(status=="OPTIMAL_CERTIFIED"){
      value<-c(min(a$lower),min(a$upper))
      stats<-c(worst_utility=min(a$worst_utility),worst_employment=min(a$worst_employment),worst_distress=max(a$worst_distress),max_regret=max(a$max_regret),
        min_skill=min(a$min_skill),max_skill=max(a$max_skill),min_outside=min(a$min_outside),max_outside=max(a$max_outside))
    }
    z[[length(z)+1L]]<-data.frame(a[1,c("context_id","scenario","cash","regime","menu","objective")],branches=nrow(a),status=status,slack_lo=slack[1],slack_hi=slack[2],value_lo=value[1],value_hi=value[2],as.list(stats))
  }
  bind9(z)
}
class13<-function(a,b,l,u){
  if(a!="OPTIMAL_CERTIFIED")return(if(b=="OPTIMAL_CERTIFIED")"FEASIBILITY_RESCUE"else"INFEASIBLE_BOTH")
  gate9(b=="OPTIMAL_CERTIFIED"&&u>=-TOL11,"M13_NESTING")
  if(l>EPS13)"GAIN_CERTIFIED"else if(u<=EPS13)"EPS_EQUIVALENT"else"UNRESOLVED_NEAR_EPS"
}
contrasts13<-function(D,A){
  z<-list()
  for(id in D$context_id){
    t<-A[A$context_id==id,]
    get<-function(r,m,o){a<-t[t$regime==r&t$menu==m&t$objective==o,];gate9(nrow(a)==1,"M13_CONTRAST_KEY");a}
    add<-function(axis,r1,m1,r2,m2,o){
      a<-get(r1,m1,o);b<-get(r2,m2,o);l<-b$value_lo-a$value_hi;u<-b$value_hi-a$value_lo
      sl<-a$slack_lo-b$slack_hi;su<-a$slack_hi-b$slack_lo
      if(o=="mandate")gate9(su>=-TOL11,"M13_SLACK_NESTING")
      z[[length(z)+1L]]<<-data.frame(a[c("context_id","scenario","cash")],axis=axis,from_regime=r1,from_menu=m1,to_regime=r2,to_menu=m2,objective=o,
        from_status=a$status,to_status=b$status,gain_lo=l,gain_hi=u,gain_class=class13(a$status,b$status,l,u),slack_reduction_lo=sl,slack_reduction_hi=su)
    }
    for(m in c("full","full_no_exit"))for(o in c("maximin","mandate","minimax_regret")){
      for(pair in list(c("hidden_none","train_revealed"),c("hidden_none","screen_revealed"),c("hidden_none","both_revealed"),c("train_revealed","both_revealed"),c("screen_revealed","both_revealed")))
        add("disclosure",pair[1],m,pair[2],m,o)
      for(pair in list(c("hidden_none","hidden_probe"),c("hidden_none","hidden_free"),c("hidden_probe","hidden_free")))
        add("market_signal",pair[1],m,pair[2],m,o)
    }
    for(r in c("hidden_none","hidden_probe","hidden_free","train_revealed","screen_revealed","both_revealed"))for(o in c("maximin","mandate"))add("outside",r,"full_no_exit",r,"full",o)
    for(o in c("maximin","mandate")){
      add("evidence","hidden_none","basic","hidden_none","evidence",o)
      add("training","hidden_none","evidence","hidden_none","full",o)
    }
  }
  bind9(z)
}
transfer_comparison13<-function(D,A,T){
  H<-A[A$regime=="hidden_none",];z<-list()
  for(i in seq_len(nrow(T))){
    t<-T[i,];h<-H[H$context_id==t$context_id&H$menu==t$menu&H$objective==t$objective,]
    gate9(nrow(h)==1,"M13_TRANSFER_BENCHMARK")
    l<-u<-sl<-su<-NA_real_
    if(t$transfer_status!="REPLAYED")cl<-"NO_CONDITIONAL_VALUE"else{
      if(t$objective=="mandate"){
        sl<-t$mandate_violation-h$slack_hi;su<-t$mandate_violation-h$slack_lo
        gate9(su>=-TOL11,"M13_TRANSFER_SLACK")
      }
      if(t$objective=="mandate"&&t$mandate_violation>TOL11)cl<-"TRANSFER_VIOLATES_MANDATE"else{
        gate9(h$status=="OPTIMAL_CERTIFIED","M13_TRANSFER_FEASIBLE_HIDDEN")
        v<-if(t$objective=="minimax_regret")-t$max_regret else t$worst_utility
        l<-h$value_lo-v;u<-h$value_hi-v
        gate9(u>=-TOL11,"M13_TRANSFER_OPTIMUM")
        cl<-if(l>EPS13)"LOSS_CERTIFIED"else if(u<=EPS13)"EPS_EQUIVALENT"else"UNRESOLVED_NEAR_EPS"
      }
    }
    z[[length(z)+1L]]<-data.frame(t[c("context_id","scenario","cash","group","menu","objective")],parameter_id=sub("^both_","",t$group),transfer_status=t$transfer_status,hidden_status=h$status,
      mandate_violation=t$mandate_violation,loss_lo=l,loss_hi=u,slack_excess_lo=sl,slack_excess_hi=su,classification=cl)
  }
  bind9(z)
}
transfer_range13<-function(T){
  bind9(lapply(split(T,key9(T,c("context_id","menu","objective"))),function(q){
    gate9(nrow(q)==6,"M13_TRANSFER_RANGE")
    l<-q$loss_lo[is.finite(q$loss_lo)];u<-q$loss_hi[is.finite(q$loss_hi)]
    data.frame(q[1,c("context_id","scenario","cash","menu","objective")],attempted=nrow(q),replayed=sum(q$transfer_status=="REPLAYED"),no_conditional_value=sum(q$classification=="NO_CONDITIONAL_VALUE"),
      mandate_violations=sum(q$classification=="TRANSFER_VIOLATES_MANDATE"),strict_losses=sum(q$classification=="LOSS_CERTIFIED"),eps_equivalent=sum(q$classification=="EPS_EQUIVALENT"),unresolved=sum(q$classification=="UNRESOLVED_NEAR_EPS"),
      best_loss_lo=if(length(l))min(l)else NA_real_,best_loss_hi=if(length(u))min(u)else NA_real_,worst_loss_lo=if(length(l))max(l)else NA_real_,worst_loss_hi=if(length(u))max(u)else NA_real_)
  }))
}
# Witness-level binding worlds (not unique adversarial distributions). Include
# all ties within the declared epsilon, with explicit metric and extremum.
binding13<-function(P,O,W){
  a<-P[P$group=="hidden"&P$information=="none",];z<-list()
  for(q in split(a,key9(a,c("context_id","menu","objective")))){
    obj<-q$objective[1];menu<-q$menu[1];id<-q$context_id[1]
    # Parenthesize benchmark match explicitly to avoid comparison ambiguity.
    or<-O[O$context_id==id&O$benchmark==(if(menu=="full_no_exit")"full_no_exit"else"full"),]
    w<-W[W$scenario==q$scenario[1],];j<-match(q$environment,w$environment)
    gate9(!anyNA(j),"M13_BIND_WORLD")
    v<-list(utility=q$U)
    if(obj=="mandate")v<-c(v,list(employment=q$E,distress=q$D))
    if(obj=="minimax_regret")v<-list(regret=or$known_world_optimum[match(q$environment,or$environment)]-q$U)
    for(metric in names(v)){
      x<-v[[metric]];low<-metric%in%c("utility","employment");ext<-if(low)min(x)else max(x);ix<-which(abs(x-ext)<=EPS13)
      z[[length(z)+1L]]<-data.frame(q[ix,c("context_id","scenario","cash","menu","objective","environment")],metric=metric,value=x[ix],extremum=ext,parameter_id=w$parameter_id[j[ix]],base_environment=w$base_environment[j[ix]])
    }
  }
  bind9(z)
}
report13<-function(D,S,C,T,PM,O,W){
  A<-aggregate13(D,S,C);G<-contrasts13(D,A);Q<-transfer_comparison13(D,A,T)
  list(aggregates=A,contrasts=G,transfer_comparison=Q,transfer_range=transfer_range13(Q),binding=binding13(PM,O,W))
}
