# Reconstruct the declared report from independently certified input rows.
# No production report functions are sourced. Use relational joins and
# interval arithmetic, with explicit design coverage for every derived row.
ref_epsilon<-1e-6
rfactors<-c("cash","outside_reward","train_success","train_tokens","pass_scale")
ref_srow<-function(S,c,m,i,o){
  x<-S[S$case_id==c&S$menu==m&S$information==i&S$objective==o,]
  check(nrow(x)==1,"REF_REPORT_SOLUTION");x
}
ref_slack<-function(C,c,m,i){
  x<-C[C$case_id==c&C$menu==m&C$information==i&C$objective=="mandate"&C$phase=="feasibility",]
  check(nrow(x)==1,"REF_REPORT_SLACK");c(lo=max(-x$upper,0),hi=max(-x$lower,0))
}
ref_contrasts12<-function(D,S,C){
  # Produce nested comparisons from allowed pools rather than from producer
  # comparison IDs. Every allowed edge is derived per solution row.
  z<-list()
  for(i in seq_len(nrow(S))){
    a<-S[i,];id<-a$case_id;to<-list()
    if(a$information=="none"&&a$objective!="minimax_regret"){
      if(a$menu=="basic")to<-c(to,list(c("evidence","evidence","none")))
      if(a$menu=="evidence")to<-c(to,list(c("training","full","none")))
    }
    if(a$menu=="full_no_exit"&&a$objective!="minimax_regret")to<-c(to,list(c("outside","full",a$information)))
    if(D$panel[match(id,D$case_id)]=="information"&&a$menu%in%c("full","full_no_exit")){
      if(a$information=="none")to<-c(to,list(c("information",a$menu,"probe_relative"),c("information",a$menu,"free_relative")))
      if(a$information=="probe_relative")to<-c(to,list(c("information",a$menu,"free_relative")))
    }
    for(t in to){
      b<-ref_srow(S,id,t[2],t[3],a$objective)
      l<-b$lower-a$upper;u<-b$upper-a$lower
      if(a$status=="OPTIMAL_CERTIFIED"){
        check(b$status=="OPTIMAL_CERTIFIED"&&u>=-TOL,"REF_NESTED_VALUE")
        cls<-if(l>ref_epsilon)"GAIN_CERTIFIED"else if(u>ref_epsilon)"UNRESOLVED_NEAR_EPS"else"EPS_EQUIVALENT"
      }else cls<-if(b$status=="OPTIMAL_CERTIFIED")"FEASIBILITY_RESCUE"else"INFEASIBLE_BOTH"
      delta<-c(NA_real_,NA_real_)
      if(a$objective=="mandate"){
        v<-ref_slack(C,id,a$menu,a$information);w<-ref_slack(C,id,t[2],t[3]);delta<-v-rev(w)
        check(delta[2]>=-TOL,"REF_NESTED_SLACK")
      }
      z[[length(z)+1]]<-data.frame(a[c("case_id","scenario","cash")],axis=t[1],from_menu=a$menu,from_information=a$information,to_menu=t[2],to_information=t[3],objective=a$objective,
        from_status=a$status,to_status=b$status,gain_lo=l,gain_hi=u,gain_class=cls,slack_reduction_lo=unname(delta[1]),slack_reduction_hi=unname(delta[2]))
    }
  }
  bnd(z)
}
ref_exit12<-function(D,S,d){
  a<-S[S$information=="none"&S$objective=="maximin"&S$menu=="full",]
  b<-S[S$information=="none"&S$objective=="maximin"&S$menu=="full_no_exit",]
  a<-a[match(D$case_id,a$case_id),];b<-b[match(D$case_id,b$case_id),]
  t<-d$dyn;delta<-t$discount
  # Derive discounted annuity geometrically, not by producer's explicit sum.
  annuity<-if(delta==1)D$H-1 else (delta-delta^D$H)/(1-delta)
  u<-ifelse(D$cash>=t$stop_tokens,t$stop_reward+D$outside_reward*annuity+delta^D$H*t$terminal_outside,NA_real_)
  L<-a$lower-u;U<-a$upper-u
  check(all(U>=-TOL,na.rm=TRUE),"REF_EXIT_DOMINANCE")
  cl<-ifelse(is.na(u),"UNAVAILABLE_AT_ROOT",ifelse(L>ref_epsilon,"STRICT_GAIN_OVER_IMMEDIATE_EXIT",ifelse(U<=ref_epsilon,"IMMEDIATE_EXIT_EPS_OPTIMAL","UNRESOLVED_NEAR_EPS")))
  data.frame(D[c("case_id","scenario","cash")],direct_exit_value=u,gain_lo=L,gain_hi=U,classification=cl,full_lower=a$lower,full_upper=a$upper,noexit_lower=b$lower,noexit_upper=b$upper,witness_worst_employment=a$worst_employment,witness_max_outside=a$max_outside)
}
ref_frontier12<-function(D,X){
  a<-D[D$panel=="fallback",];x<-X[match(a$case_id,X$case_id),];a<-cbind(a,x[c("gain_lo","gain_hi","classification")]);out<-list()
  for(sc in unique(a$scenario))for(cash in unique(a$cash)){
    d<-a[a$scenario==sc&a$cash==cash,];d<-d[order(d$outside_reward),]
    # The full minus immediate-exit payoff must be nonincreasing in flow payoff.
    for(j in 2:nrow(d))check(d$gain_lo[j]<=d$gain_hi[j-1]+TOL,"REF_EXIT_MONOTONIC")
    g<-which(d$classification=="STRICT_GAIN_OVER_IMMEDIATE_EXIT");e<-which(d$classification=="IMMEDIATE_EXIT_EPS_OPTIMAL")
    out[[length(out)+1]]<-data.frame(scenario=sc,cash=cash,tested=paste(formatC(d$outside_reward,digits=2,format="f"),collapse=";"),
      largest_strict_gain=if(length(g))d$outside_reward[max(g)]else NA_real_,first_eps_optimal=if(length(e))d$outside_reward[min(e)]else NA_real_,
      unresolved=nrow(d)-length(g)-length(e),strict_gain_cells=length(g),eps_optimal_cells=length(e))
  }
  bnd(out)
}
ref_runway12<-function(D,S){
  a<-D[D$panel=="horizon",];out<-list()
  for(sc in unique(a$scenario))for(h in 3:5)for(m in MENUS){
    d<-a[a$scenario==sc&a$H==h,];k<-S[S$case_id%in%d$case_id&S$menu==m&S$information=="none"&S$objective=="mandate",]
    check(nrow(k)==7&&setequal(k$cash,0:6),"REF_RUNWAY_GRID")
    feasible<-sort(k$cash[k$status=="OPTIMAL_CERTIFIED"])
    out[[length(out)+1]]<-data.frame(scenario=sc,H=h,menu=m,tested="0;1;2;3;4;5;6",feasible=paste(feasible,collapse=";"),first_tested=if(length(feasible))min(feasible)else NA_real_,exhaustive=TRUE)
  }
  bnd(out)
}
ref_factor_metrics12<-function(D,S,C,G,X){
  a<-D[D$panel=="factorial",];r<-list()
  getg<-function(id,axis,obj){
    t<-G[G$case_id==id&G$axis==axis&G$objective==obj&G$from_information=="none"&G$to_information=="none",]
    check(nrow(t)==1,"REF_FACTOR_CONTRAST");t
  }
  for(id in a$case_id){
    q<-a[a$case_id==id,c("case_id","scenario",rfactors)];u<-ref_srow(S,id,"full","none","maximin");e<-ref_srow(S,id,"full","none","mandate")
    f<-ref_slack(C,id,"full","none");o<-getg(id,"outside","maximin");b<-getg(id,"evidence","mandate");t<-getg(id,"training","mandate");x<-X[X$case_id==id,]
    v<-data.frame(metric=c("full_utility","full_mandate_slack","outside_value","evidence_slack_reduction","training_slack_reduction","mandate_feasible","exit_gap"),
      lo=c(u$lower,f[1],o$gain_lo,b$slack_reduction_lo,t$slack_reduction_lo,as.numeric(e$status=="OPTIMAL_CERTIFIED"),x$gain_lo),
      hi=c(u$upper,f[2],o$gain_hi,b$slack_reduction_hi,t$slack_reduction_hi,as.numeric(e$status=="OPTIMAL_CERTIFIED"),x$gain_hi))
    r[[length(r)+1]]<-tag_ref11(q,v)
  }
  bnd(r)
}
ref_effects12<-function(M){
  # Explicitly enumerate the other factor levels and align the four
  # corner cells for interaction; no signed-vector algorithm from producer.
  out<-list()
  for(sc in unique(M$scenario))for(m in unique(M$metric)){
    a<-M[M$scenario==sc&M$metric==m,]
    for(f1 in rfactors)for(f2 in c("",rfactors[which(seq_along(rfactors)>match(f1,rfactors))])){
      fac<-c(f1,if(nzchar(f2))f2 else character())
      other<-setdiff(rfactors,fac);contexts<-unique(a[other]);bounds<-matrix(NA_real_,nrow(contexts),2)
      for(i in seq_len(nrow(contexts))){
        h<-a[keys(a,other)==keys(contexts[i,,drop=FALSE],other),]
        low<-min(a[[f1]]);high<-max(a[[f1]])
        diff<-function(q){
          x<-q[q[[f1]]==high,];y<-q[q[[f1]]==low,];check(nrow(x)==1&&nrow(y)==1,"REF_FACTOR_PAIR")
          c(x$lo-y$hi,x$hi-y$lo)
        }
        if(!nzchar(f2))bounds[i,]<-diff(h)else{
          ll<-diff(h[h[[f2]]==min(a[[f2]]),]);hh<-diff(h[h[[f2]]==max(a[[f2]]),])
          bounds[i,]<-c(hh[1]-ll[2],hh[2]-ll[1])
        }
      }
      L<-bounds[,1];U<-bounds[,2];positive<-sum(L>ref_epsilon);negative<-sum(U< -ref_epsilon);zero<-sum(L>= -ref_epsilon&U<=ref_epsilon)
      out[[length(out)+1]]<-data.frame(scenario=sc,metric=m,factor1=f1,factor2=f2,contexts=nrow(bounds),effect_lo=mean(L),effect_hi=mean(U),
        context_min_lower=min(L),context_max_upper=max(U),positive=positive,negative=negative,eps_zero=zero,uncertain=nrow(bounds)-positive-negative-zero)
    }
  }
  bnd(out)
}
ref_switches12<-function(D,S,G,X){
  a<-D[D$panel=="factorial",];out<-list()
  for(f in rfactors){
    l<-a[a[[f]]==min(a[[f]]),];h<-a[a[[f]]==max(a[[f]]),]
    key<-c("scenario",setdiff(rfactors,f));keyL<-keys(l,key);keyH<-keys(h,key)
    check(!anyDuplicated(keyL)&&setequal(keyL,keyH),"REF_SWITCH_PAIR")
    h<-h[match(keyL,keyH),]
    base<-data.frame(scenario=l$scenario,factor=f,low_case=l$case_id,high_case=h$case_id,low=l[[f]],high=h[[f]])
    st<-S[S$menu=="full"&S$information=="none"&S$objective=="mandate",c("case_id","status")]
    class<-function(axis,obj){g<-G[G$axis==axis&G$objective==obj&G$from_information=="none"&G$to_information=="none",c("case_id","gain_class")];setNames(g$gain_class,g$case_id)}
    vals<-list(mandate=setNames(st$status,st$case_id),exit=setNames(X$classification,X$case_id),evidence=class("evidence","mandate"),training=class("training","mandate"),outside=class("outside","maximin"))
    change<-integer(nrow(base))
    for(n in names(vals)){lo<-unname(vals[[n]][l$case_id]);hi<-unname(vals[[n]][h$case_id]);base[[paste0(n,"_low")]]<-lo;base[[paste0(n,"_high")]]<-hi;change<-change+(lo!=hi)}
    base$changed<-change;out[[length(out)+1]]<-base
  }
  bnd(out)
}
ref_report12<-function(D,S,C,d){
  G<-ref_contrasts12(D,S,C);X<-ref_exit12(D,S,d);M<-ref_factor_metrics12(D,S,C,G,X)
  list(contrasts=G,exit=X,exit_frontiers=ref_frontier12(D,X),runway=ref_runway12(D,S),factorial_metrics=M,factorial_effects=ref_effects12(M),factorial_switches=ref_switches12(D,S,G,X))
}
report_keys12<-list(contrasts=c("case_id","axis","from_menu","from_information","to_menu","to_information","objective"),exit="case_id",exit_frontiers=c("scenario","cash"),runway=c("scenario","H","menu"),factorial_metrics=c("case_id","metric"),factorial_effects=c("scenario","metric","factor1","factor2"),factorial_switches=c("factor","low_case","high_case"))
