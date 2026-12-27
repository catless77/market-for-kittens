profile_counts9<-function(p)as.matrix(p[paste0("n_",CAT9)])
# Each edge is one occupied type/action category's unilateral change, not a
# count of labeled persons. Because candidates of that category are exchangeable
# in the finite anonymous game, the tested gain applies to every such person.
neighbors9<-function(M){
  keys<-apply(M,1,paste,collapse=",");lookup<-setNames(seq_len(nrow(M)),keys);e<-list()
  for(i in seq_len(nrow(M)))for(a in which(M[i,]>0))for(b in setdiff(if(a<=4)1:4 else 5:8,a)){
    x<-M[i,];x[a]<-x[a]-1;x[b]<-x[b]+1;ni<-unname(lookup[paste(x,collapse=",")])
    gate9(!is.na(ni),"M09_NEIGHBOR")
    e[[length(e)+1L]]<-c(i,ni,a,b)
  }
  z<-do.call(rbind,e);data.frame(i=as.integer(z[,1]),j=as.integer(z[,2]),from=as.integer(z[,3]),to=as.integer(z[,4]))
}
# Outcomes evaluated once for every regime/profile; truth-only is a filtered
# policy space, not altered market parameters.
evaluate_scenario9<-function(d,sc,p,terms,queues){
  M<-profile_counts9(p);z<-vector("list",nrow(d$g))
  for(k in seq_len(nrow(d$g))){
    G<-d$g[k,];q<-queues[[k]]$eval;t<-terms[[k]]
    V<-t(vapply(seq_len(nrow(M)),function(i)outcome9(M[i,],sc$vacancies,sc$budget,G,t,d$p,q),numeric(length(OUT9))))
    colnames(V)<-OUT9
    z[[k]]<-data.frame(scenario=sc$scenario,profile=p$profile,regime=G$regime,as.data.frame(V),check.names=FALSE)
  }
  z
}
summary_fields9<-c("participants","applications","screen_slots","expected_hires","expected_retained","expected_flags","expected_false_flags",
  "expected_inaccurate_hires","inaccurate_count","inaccurate_share","enhanced_accuracy","enhanced_high_skill","applicant_payoff","firm_payoff","welfare")
range9<-function(x){if(!length(x)||all(is.na(x)))c(NA_real_,NA_real_)else range(x,na.rm=TRUE)}
strategic9<-function(d,sc,p,O,E){
  n<-nrow(p);M<-profile_counts9(p);Reg<-d$g$regime
  Firm<-sapply(O,function(o)o$firm_payoff);bestFirm<-apply(Firm,1,max)
  # max.col stable first in canonical regime order.
  bestIdx<-max.col(Firm,ties.method="first")
  S<-Ext<-Witness<-EQ<-Plan<-Sum<-Fixed<-Dev<-list()
  for(scope in c("all","truthful")){
    ok<-if(scope=="all")rep(TRUE,n)else rowSums(M[,c(4,8),drop=FALSE])==0
    e<-E[ok[E$i]&ok[E$j],]
    # Explicitly verify all alternatives for every occupied category are present.
    expected<-rowSums(M>0)*(if(scope=="all")3 else 2)
    gate9(all(as.integer(table(factor(e$i,levels=seq_len(n))))[ok]==expected[ok]),"M09_DEVIATION_COVERAGE")
    st<-vector("list",length(Reg));out<-vector("list",length(Reg));de<-vector("list",length(Reg))
    for(k in seq_along(Reg)){
      o<-O[[k]];pay<-as.matrix(o[paste0("pay_",CAT9)])
      old<-pay[cbind(e$i,e$from)];new<-pay[cbind(e$j,e$to)]
      gain<-new-old;gate9(all(is.finite(gain)),"M09_DEVIATION_PAYOFF")
      dw<-o$welfare[e$j]-o$welfare[e$i];df<-o$firm_payoff[e$j]-o$firm_payoff[e$i]
      do<-o$applicant_payoff[e$j]-o$applicant_payoff[e$i]-gain
      maximum<-as.numeric(tapply(gain,factor(e$i,levels=seq_len(n)),max))
      mx<-pmax(0,maximum);pos<-gain>TOL9
      top<-which(gain>=maximum[e$i]-1e-12);top<-top[!duplicated(e$i[top])]
      ii<-integer(n);ii[e$i[top]]<-top
      good<-ok & mx>TOL9;good[is.na(good)]<-FALSE
      wfrom<-wto<-wprof<-rep("",n)
      wfrom[good]<-CAT9[e$from[ii[good]]];wto[good]<-CAT9[e$to[ii[good]]];wprof[good]<-p$profile[e$j[ii[good]]]
      fr<-pmax(0,bestFirm-o$firm_payoff)
      st[[k]]<-data.frame(scenario=sc$scenario,scope=scope,profile=p$profile[ok],regime=Reg[k],
        applicant_regret=mx[ok],firm_regret=fr[ok],max_regret=pmax(mx[ok],fr[ok]),
        candidate_nash=mx[ok]<=TOL9,firm_nash=fr[ok]<=TOL9,pure_nash=mx[ok]<=TOL9&fr[ok]<=TOL9,
        best_from=wfrom[ok],best_to=wto[ok],best_profile=wprof[ok],
        best_firm=ifelse(fr[ok]>TOL9,Reg[bestIdx[ok]],""))
      out[[k]]<-o[ok,]
      conflict<-pos&dw< -TOL9;inc<-ACT9[e$to]=="inaccurate"&ACT9[e$from]!="inaccurate"
      Ext[[length(Ext)+1L]]<-data.frame(scenario=sc$scenario,scope=scope,regime=Reg[k],deviations=nrow(e),
        profitable=sum(pos),harm_welfare=sum(conflict),harm_firm=sum(pos&df< -TOL9),harm_other_applicants=sum(pos&do< -TOL9),
        profitable_to_inaccurate=sum(pos&inc),harm_welfare_to_inaccurate=sum(conflict&inc))
      # One most negative-welfare witness per regime/scope and kind, if found.
      for(kind in c("any","to_inaccurate")){
        ix<-which(conflict&(kind=="any"|inc));if(length(ix)){
          q<-ix[which.min(dw[ix])]
          Witness[[length(Witness)+1L]]<-data.frame(scenario=sc$scenario,scope=scope,regime=Reg[k],kind=kind,
            profile=p$profile[e$i[q]],neighbor=p$profile[e$j[q]],from=CAT9[e$from[q]],to=CAT9[e$to[q]],
            private_gain=gain[q],others_gain=do[q],firm_gain=df[q],welfare_gain=dw[q])
        }
      }
      # All unilateral deviations from every pure equilibrium (applicants and
      # alternate regimes), with welfare effects at fixed opposing choices.
      eqidx<-which(ok & mx<=TOL9 & fr<=TOL9);eqidx<-eqidx[!is.na(eqidx)]
      ix<-which(e$i%in%eqidx)
      if(length(ix))Dev[[length(Dev)+1L]]<-data.frame(scenario=sc$scenario,scope=scope,profile=p$profile[e$i[ix]],regime=Reg[k],
        player="applicant",from=CAT9[e$from[ix]],to=CAT9[e$to[ix]],neighbor=p$profile[e$j[ix]],neighbor_regime=Reg[k],
        private_gain=gain[ix],welfare_gain=dw[ix])
      if(length(eqidx))for(kk in setdiff(seq_along(Reg),k)){
        Dev[[length(Dev)+1L]]<-data.frame(scenario=sc$scenario,scope=scope,profile=p$profile[eqidx],regime=Reg[k],
          player="employer",from=Reg[k],to=Reg[kk],neighbor=p$profile[eqidx],neighbor_regime=Reg[kk],
          private_gain=O[[kk]]$firm_payoff[eqidx]-o$firm_payoff[eqidx],welfare_gain=O[[kk]]$welfare[eqidx]-o$welfare[eqidx])
      }
      ii0<-which(st[[k]]$candidate_nash)
      Fixed[[length(Fixed)+1L]]<-data.frame(scenario=sc$scenario,scope=scope,regime=Reg[k],candidate_nash_count=length(ii0),
        min_welfare=range9(out[[k]]$welfare[ii0])[1],max_welfare=range9(out[[k]]$welfare[ii0])[2],
        min_inaccurate=range9(out[[k]]$inaccurate_count[ii0])[1],max_inaccurate=range9(out[[k]]$inaccurate_count[ii0])[2])
    }
    st<-bind9(st);out<-bind9(out);gate9(identical(st$profile,out$profile)&&identical(st$regime,out$regime),"M09_JOIN")
    maxW<-max(out$welfare);ind<-which(st$pure_nash);pl<-which(out$welfare>=maxW-TOL9)
    eq<-cbind(st[ind,c("scenario","scope","profile","regime","applicant_regret","firm_regret")],out[ind,summary_fields9,drop=FALSE],
       planner_gap=maxW-out$welfare[ind])
    plan<-cbind(st[pl,c("scenario","scope","profile","regime","applicant_regret","firm_regret","pure_nash")],out[pl,summary_fields9,drop=FALSE])
    least<-which.min(st$max_regret)
    su<-data.frame(scenario=sc$scenario,scope=scope,profiles=sum(ok),strategy_profiles=nrow(st),pure_count=length(ind),
      status=if(length(ind))"PURE_NASH_FOUND"else "NO_PURE_NASH",min_max_regret=st$max_regret[least],least_profile=st$profile[least],least_regime=st$regime[least],
      planner_welfare=maxW,planner_count=length(pl))
    for(f in summary_fields9){rg<-range9(eq[[f]]);su[[paste0("min_",f)]]<-rg[1];su[[paste0("max_",f)]]<-rg[2]}
    su$min_planner_gap<-range9(eq$planner_gap)[1];su$max_planner_gap<-range9(eq$planner_gap)[2]
    S[[length(S)+1L]]<-st;EQ[[length(EQ)+1L]]<-eq;Plan[[length(Plan)+1L]]<-plan;Sum[[length(Sum)+1L]]<-su
  }
  # Empty tables have a declared schema rather than silently disappear.
  empty_w<-data.frame(scenario=character(),scope=character(),regime=character(),kind=character(),profile=character(),neighbor=character(),from=character(),to=character(),private_gain=numeric(),others_gain=numeric(),firm_gain=numeric(),welfare_gain=numeric())
  empty_d<-data.frame(scenario=character(),scope=character(),profile=character(),regime=character(),player=character(),from=character(),to=character(),neighbor=character(),neighbor_regime=character(),private_gain=numeric(),welfare_gain=numeric())
  list(strategic=bind9(S),equilibria=bind9(EQ),planner=bind9(Plan),summary=bind9(Sum),fixed_screen=bind9(Fixed),externalities=bind9(Ext),
    witnesses=if(length(Witness))bind9(Witness)else empty_w,equilibrium_deviations=if(length(Dev))bind9(Dev)else empty_d)
}
# Two controlled paths, holding everything else fixed: replace enhanced true
# claims by inaccurate ones at equal tickets; increase truthful application
# volume from basic to enhanced. Firm response is conditional best response,
# not equilibrium among applicants.
paths9<-function(sc,p,O){
  M<-profile_counts9(p);key<-apply(M,1,paste,collapse=",");z<-list()
  for(kind in c("credibility","volume"))for(k in 0:sc$low){
    n<-if(kind=="credibility")c(0,0,sc$low-k,k,0,0,sc$high,0)else c(0,sc$low-k,k,0,0,sc$high,0,0)
    i<-match(paste(n,collapse=","),key);gate9(!is.na(i),"M09_PATH")
    o<-bind9(lapply(O,function(x)x[i,]));z[[length(z)+1L]]<-cbind(data.frame(path=kind,step=k),
      o[c("scenario","profile","regime",summary_fields9)],firm_best=o$firm_payoff>=max(o$firm_payoff)-TOL9)
  }
  bind9(z)
}
generate9<-function(d,only=NULL){
  p<-profiles9(d);sc<-scenarios9(d)
  if(!is.null(only))sc<-sc[sc$scenario%in%only,]
  terms<-lapply(seq_len(nrow(d$g)),function(k)terms9(d,d$g[k,]))
  queues<-lapply(terms,function(t)queue9(t$weight,t$pass))
  group<-split(p,p$population);edges<-lapply(group,function(p)neighbors9(profile_counts9(p)))
  all<-list()
  for(i in seq_len(nrow(sc))){
    s<-sc[i,];q<-group[[s$population]]
    O<-evaluate_scenario9(d,s,q,terms,queues);r<-strategic9(d,s,q,O,edges[[s$population]])
    r$outcomes<-bind9(O);r$paths<-paths9(s,q,O);all[[i]]<-r
    cat("solved",s$scenario,"profiles",nrow(q),"pure",paste(r$summary$scope,r$summary$pure_count,collapse=";"),"\n");flush.console()
  }
  pool<-setNames(lapply(names(all[[1]]),function(k)bind9(lapply(all,function(x)x[[k]]))),names(all[[1]]))
  c(list(scenarios=sc,profiles=p[p$population%in%sc$population,]),pool)
}
