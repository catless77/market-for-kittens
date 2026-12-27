ref_epsilon13<-1e-6
ref_aggregate13<-function(D,S,C,P){
  out<-list()
  # Each disclosure is a partition; the benchmark is the worst optimized
  # branch, not an average and not a joint policy with the label concealed.
  regs<-list(hidden_none=c("hidden","none"),hidden_probe=c("hidden","probe"),hidden_free=c("hidden","free"),
    train_revealed=c("train","none"),screen_revealed=c("screen","none"),both_revealed=c("both","none"))
  groups<-ref_groups13(P)
  for(i in seq_len(nrow(D)))for(r in names(regs)){
    c<-D[i,];disc<-regs[[r]][1];info<-regs[[r]][2]
    g<-names(groups)[vapply(names(groups),ref_disclosure13,"")==disc]
    for(m in if(r=="hidden_none")MENUS else c("full","full_no_exit"))for(o in c("maximin","mandate",if(m%in%c("full","full_no_exit"))"minimax_regret"else character())){
      q<-S[S$context_id==c$context_id&S$group%in%g&S$information==info&S$menu==m&S$objective==o,]
      check(nrow(q)==length(g)&&setequal(q$group,g),"REF_AGG_BRANCHES")
      feasible<-all(q$status=="OPTIMAL_CERTIFIED")
      slack<-c(NA_real_,NA_real_)
      if(o=="mandate"){
        f<-C[C$context_id==c$context_id&C$group%in%g&C$information==info&C$menu==m&C$objective==o&C$phase=="feasibility",]
        check(nrow(f)==length(g)&&setequal(f$group,g),"REF_AGG_PHASE")
        slack<-c(max(0,-min(f$upper)),max(0,-min(f$lower)))
      }
      out[[length(out)+1]]<-data.frame(c[c("context_id","scenario","cash")],regime=r,menu=m,objective=o,branches=length(g),
        status=if(feasible)"OPTIMAL_CERTIFIED"else"INFEASIBLE_CERTIFIED",slack_lo=slack[1],slack_hi=slack[2],
        value_lo=if(feasible)min(q$lower)else NA_real_,value_hi=if(feasible)min(q$upper)else NA_real_,
        worst_utility=if(feasible)min(q$worst_utility)else NA_real_,worst_employment=if(feasible)min(q$worst_employment)else NA_real_,
        worst_distress=if(feasible)max(q$worst_distress)else NA_real_,max_regret=if(feasible)max(q$max_regret)else NA_real_,
        min_skill=if(feasible)min(q$min_skill)else NA_real_,max_skill=if(feasible)max(q$max_skill)else NA_real_,
        min_outside=if(feasible)min(q$min_outside)else NA_real_,max_outside=if(feasible)max(q$max_outside)else NA_real_)
    }
  }
  bnd(out)
}
ref_contrasts13<-function(A){
  z<-list()
  for(i in seq_len(nrow(A))){
    x<-A[i,];target<-list();r<-x$regime;m<-x$menu;o<-x$objective
    if(m%in%c("full","full_no_exit")){
      if(r=="hidden_none")target<-list(c("disclosure","train_revealed",m),c("disclosure","screen_revealed",m),c("disclosure","both_revealed",m),c("market_signal","hidden_probe",m),c("market_signal","hidden_free",m))
      if(r%in%c("train_revealed","screen_revealed"))target<-list(c("disclosure","both_revealed",m))
      if(r=="hidden_probe")target<-list(c("market_signal","hidden_free",m))
    }
    if(o!="minimax_regret"&&m=="full_no_exit")target<-c(target,list(c("outside",r,"full")))
    if(r=="hidden_none"&&o!="minimax_regret"){
      if(m=="basic")target<-c(target,list(c("evidence",r,"evidence")))
      if(m=="evidence")target<-c(target,list(c("training",r,"full")))
    }
    for(t in target){
      y<-A[A$context_id==x$context_id&A$regime==t[2]&A$menu==t[3]&A$objective==o,];check(nrow(y)==1,"REF_CONTRAST_TARGET")
      L<-y$value_lo-x$value_hi;U<-y$value_hi-x$value_lo;sl<-x$slack_lo-y$slack_hi;su<-x$slack_hi-y$slack_lo
      if(o=="mandate")check(su>=-TOL,"REF_NESTED_SLACK")
      cl<-if(x$status!="OPTIMAL_CERTIFIED")if(y$status=="OPTIMAL_CERTIFIED")"FEASIBILITY_RESCUE"else"INFEASIBLE_BOTH"else{
        check(y$status=="OPTIMAL_CERTIFIED"&&U>=-TOL,"REF_NESTED_VALUE")
        if(L>ref_epsilon13)"GAIN_CERTIFIED"else if(U>ref_epsilon13)"UNRESOLVED_NEAR_EPS"else"EPS_EQUIVALENT"
      }
      z[[length(z)+1]]<-data.frame(x[c("context_id","scenario","cash")],axis=t[1],from_regime=r,from_menu=m,to_regime=t[2],to_menu=t[3],objective=o,from_status=x$status,to_status=y$status,
        gain_lo=L,gain_hi=U,gain_class=cl,slack_reduction_lo=sl,slack_reduction_hi=su)
    }
  }
  bnd(z)
}
ref_transfer_comparison13<-function(A,T){
  h<-A[A$regime=="hidden_none",];idx<-match(keys(T,c("context_id","menu","objective")),keys(h,c("context_id","menu","objective")))
  check(!anyNA(idx),"REF_TRANSFER_TARGET");h<-h[idx,]
  exists<-T$transfer_status=="REPLAYED";mandate<-T$objective=="mandate";violation<-exists&mandate&T$mandate_violation>TOL
  sl<-ifelse(exists&mandate,T$mandate_violation-h$slack_hi,NA_real_);su<-ifelse(exists&mandate,T$mandate_violation-h$slack_lo,NA_real_)
  check(all(su>=-TOL,na.rm=TRUE),"REF_TRANSFER_SLACK")
  value<-ifelse(T$objective=="minimax_regret",-T$max_regret,T$worst_utility);okay<-exists&!violation
  check(all(h$status[okay]=="OPTIMAL_CERTIFIED"),"REF_TRANSFER_FEASIBLE_HIDDEN")
  L<-ifelse(okay,h$value_lo-value,NA_real_);U<-ifelse(okay,h$value_hi-value,NA_real_)
  check(all(U>=-TOL,na.rm=TRUE),"REF_TRANSFER_OPTIMUM")
  cl<-ifelse(!exists,"NO_CONDITIONAL_VALUE",ifelse(violation,"TRANSFER_VIOLATES_MANDATE",ifelse(L>ref_epsilon13,"LOSS_CERTIFIED",ifelse(U<=ref_epsilon13,"EPS_EQUIVALENT","UNRESOLVED_NEAR_EPS"))))
  data.frame(T[c("context_id","scenario","cash","group","menu","objective")],parameter_id=sub("^both_","",T$group),transfer_status=T$transfer_status,hidden_status=h$status,mandate_violation=T$mandate_violation,
    loss_lo=L,loss_hi=U,slack_excess_lo=sl,slack_excess_hi=su,classification=cl)
}
ref_range13<-function(D,T){
  out<-list()
  for(id in D$context_id)for(m in c("full","full_no_exit"))for(o in c("maximin","mandate","minimax_regret")){
    q<-T[T$context_id==id&T$menu==m&T$objective==o,];check(nrow(q)==6,"REF_TRANSFER_RANGE")
    counts<-table(factor(q$classification,levels=c("NO_CONDITIONAL_VALUE","TRANSFER_VIOLATES_MANDATE","LOSS_CERTIFIED","EPS_EQUIVALENT","UNRESOLVED_NEAR_EPS")))
    lo<-q$loss_lo[!is.na(q$loss_lo)];hi<-q$loss_hi[!is.na(q$loss_hi)]
    out[[length(out)+1]]<-data.frame(q[1,c("context_id","scenario","cash","menu","objective")],attempted=6,replayed=6-as.integer(counts[1]),no_conditional_value=as.integer(counts[1]),mandate_violations=as.integer(counts[2]),
      strict_losses=as.integer(counts[3]),eps_equivalent=as.integer(counts[4]),unresolved=as.integer(counts[5]),best_loss_lo=if(length(lo))min(lo)else NA_real_,best_loss_hi=if(length(hi))min(hi)else NA_real_,
      worst_loss_lo=if(length(lo))max(lo)else NA_real_,worst_loss_hi=if(length(hi))max(hi)else NA_real_)
  }
  bnd(out)
}
ref_binding13<-function(D,S,O,W){
  a<-S[S$group=="hidden"&S$information=="none",];out<-list()
  for(id in D$context_id)for(m in MENUS)for(o in c("maximin","mandate",if(m%in%c("full","full_no_exit"))"minimax_regret"else character())){
    q<-a[a$context_id==id&a$menu==m&a$objective==o,];if(!nrow(q))next
    k<-O[O$context_id==id&O$benchmark==(if(m=="full_no_exit")"full_no_exit"else"full"),]
    r<-q[c("context_id","scenario","cash","menu","objective","environment")]
    q$regret<-k$known_world_optimum[match(q$environment,k$environment)]-q$U
    fields<-if(o=="minimax_regret")c(regret="regret")else if(o=="mandate")c(utility="U",employment="E",distress="D")else c(utility="U")
    for(f in names(fields)){
      v<-q[[fields[f]]];ord<-order(v,decreasing=f%in%c("distress","regret"));e<-v[ord[1]];ix<-which(abs(v-e)<=ref_epsilon13)
      h<-W[match(keys(q[ix,],c("scenario","environment")),keys(W,c("scenario","environment"))),]
      out[[length(out)+1]]<-data.frame(r[ix,],metric=f,value=v[ix],extremum=e,parameter_id=h$parameter_id,base_environment=h$base_environment)
    }
  }
  bnd(out)
}
ref_report13<-function(D,P,S,C,T,PM,O,W){
  A<-ref_aggregate13(D,S,C,P);G<-ref_contrasts13(A);Q<-ref_transfer_comparison13(A,T)
  list(aggregates=A,contrasts=G,transfer_comparison=Q,transfer_range=ref_range13(D,Q),binding=ref_binding13(D,PM,O,W))
}
report_keys13<-list(aggregates=c("context_id","regime","menu","objective"),contrasts=c("context_id","axis","from_regime","from_menu","to_regime","to_menu","objective"),transfer_comparison=c("context_id","group","menu","objective"),transfer_range=c("context_id","menu","objective"),binding=c("context_id","menu","objective","metric","environment"))
