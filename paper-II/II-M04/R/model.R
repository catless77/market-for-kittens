read_design<-function(conf="config",base="baseline"){
  rd<-function(f,n)read.csv(file.path(f,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
  w<-rd(conf,"worlds");a<-rd(conf,"actions");e<-rd(conf,"employment");g<-rd(conf,"general");h<-rd(conf,"horizon")
  gate(identical(names(w),c("world","F","belief","cost","mode","J_early","J_middle","J_late","early_periods","middle_periods","learn_p","learn_cost_scale","work_learn_p","stay_scale"))&&
    identical(names(a),c("action","package","reach_scale","cost","D"))&&identical(names(e),c("K","D","stay","wage_entry","wage_progressed"))&&
    identical(names(g),c("discount","unemployment_flow","inaccurate_rejection_loss","inaccurate_early_exit_loss","terminal_skill","terminal_wage_multiple"))&&identical(names(h),"T"),"M04_SCHEMA")
  gate(nrow(w)>0&&!anyDuplicated(w$world)&&all(grepl("^[A-Za-z0-9_]+$",w$world))&&!("robust"%in%w$world)&&
    all(w$belief%in%c("adaptive","stale"))&&all(w$mode%in%c("no_refill","refill"))&&
    all(vapply(w[c("F","cost","J_early","J_middle","J_late","early_periods","middle_periods","learn_cost_scale")],nn,logical(1)))&&
    all(w$early_periods==trunc(w$early_periods)&w$middle_periods==trunc(w$middle_periods))&&
    pv(w$learn_p)&&pv(w$work_learn_p)&&pv(w$stay_scale)&&
    identical(a$action,A)&&identical(a$package,c("none","none","P","P","V","F","none"))&&
    identical(as.integer(a$D),c(0L,0L,0L,0L,0L,1L,0L))&&nn(a$cost)&&nn(a$reach_scale)&&
    all(a$reach_scale[a$package=="none"]==0)&&all(a$reach_scale[c(3,5,6)]==1)&&a$cost[a$action=="work"]==0&&
    nrow(e)==4&&setequal(key(e,c("K","D")),c("0|0","0|1","1|0","1|1"))&&pv(e$stay)&&
    nn(e$wage_entry)&&nn(e$wage_progressed)&&all(e$wage_progressed>=e$wage_entry)&&
    nrow(g)==1&&pv(g$discount)&&all(vapply(g[-1],nn,logical(1)))&&
    length(h$T)>0&&nn(h$T)&&all(h$T>=1&h$T<=100&h$T==trunc(h$T))&&!anyDuplicated(h$T),"M04_DESIGN")
  e<-e[order(e$K,e$D),]
  al<-rd(base,"m03-allocation");sc<-rd(base,"m03-screening");st<-rd(base,"m03-strata")
  si<-rd(base,"m03-signals");co<-rd(base,"m03-cohort");ms<-rd(base,"m03-states");fu<-rd(base,"m01-funnel")
  fu<-fu[fu$world=="W1",];reach<-setNames(fu$opportunity_bp/10000,fu$strategy)
  gate(setequal(names(reach),c("P","V","F"))&&pv(reach)&&all(a$reach_scale[a$package!="none"]*reach[a$package[a$package!="none"]]<=1)&&
    !anyDuplicated(key(al,c(CS,"signal")))&&!anyDuplicated(key(sc,c(CS[1:3],"signal")))&&!anyDuplicated(key(st,c(CS,"strategy")))&&
    nrow(si)==6&&!anyDuplicated(key(si,c("strategy","K")))&&all(vapply(si[G],pv,logical(1)))&&all(abs(rowSums(si[G])-1)<1e-12)&&
    nrow(co)==3&&setequal(co$strategy,c("P","V","F"))&&pv(co$competent)&&
    nrow(ms)==4&&!anyDuplicated(key(ms,c("K","D")))&&pv(ms$retention),"M04_BASELINE")
  gate(all(al$eligible>0)&&nn(al$screened)&&all(al$screened<=al$eligible+1e-9)&&
    all(vapply(sc[c("alpha00","alpha01","alpha10","alpha11")],pv,logical(1))),"M04_BASELINE_DOMAIN")
  al$frac<-pmin(1,pmax(0,al$screened/al$eligible))
  # Cache all market/action/latent-skill branches (including zero-mass cohorts).
  combinations<-unique(al[CS]);res<-list()
  sk<-key(sc, c(CS[1:3],"signal"));ak<-key(al,c(CS,"signal"))
  for(i in seq_len(nrow(combinations))){
    z<-combinations[i,];sig<-z[rep(1,3),];sig$signal<-G
    x<-al[match(key(sig,c(CS,"signal")),ak),];p<-sc[match(key(sig,c(CS[1:3],"signal")),sk),]
    gate(!anyNA(x$frac)&&!anyNA(p$alpha00),"M04_SIGNAL_LOOKUP")
    for(j in which(a$package!="none"))for(k in 0:1){
      a0<-a[j,];d<-a0$D;pack<-a0$package
      sig<-as.numeric(si[si$strategy==pack&si$K==k,G])
      rho<-ms$retention[ms$K==k&ms$D==d]
      alpha<-p[[paste0("alpha",k,d)]]
      f<-funnel(unname(reach[pack])*a0$reach_scale,sig,x$frac,alpha,rho)
      res[[length(res)+1]]<-cbind(z,data.frame(action=a0$action,K=k,D=d,as.list(f)))
    }
  }
  f<-bind(res)
  list(w=w,a=a,e=e,g=g,h=sort(h$T),f=f,strata=st,co=co,ms=ms)
}
bridge<-function(d){
  st<-d$strata;z<-d$f;acts<-c(P="search",V="evidence_search",F="inaccurate_search")
  k<-key(z,c(CS,"action","K"));out<-list()
  for(i in seq_len(nrow(st))){
    r<-st[i,];t<-r[rep(1,2),CS];t$action<-unname(acts[r$strategy]);t$K<-0:1
    row<-z[match(key(t,c(CS,"action","K")),k),]
    c0<-d$co$competent[match(r$strategy,d$co$strategy)]
    f<-as.numeric(c(1-c0,c0)%*%as.matrix(row[c("none","rejected","early_exit","retained")]))*r$N
    actual<-as.numeric(r[c("none","rejected","early_exit","retained")])
    gate(close(f,actual),"M04_M03_BRIDGE")
    out[[i]]<-cbind(r[c(CS,"strategy","N")],data.frame(none=f[1],rejected=f[2],early_exit=f[3],retained=f[4],max_abs_error=max(abs(f-actual))))
  }
  bind(out)
}
terminal<-function(d){
  t<-d$g$terminal_skill*K
  for(i in which(E)){
    j<-2*K[i]+D[i]+1
    wage<-if(TIER[i]==0)d$e$wage_entry[j] else d$e$wage_progressed[j]
    t[i]<-t[i]+d$g$terminal_wage_multiple*wage
  }
  setNames(t,S)
}
kernel<-function(d){
  zz<-list();fkey<-key(d$f,c(CS,"action","K"))
  for(wi in seq_len(nrow(d$w)))for(t in seq_len(max(d$h))){
    w<-d$w[wi,];J<-if(t<=w$early_periods)w$J_early else if(t<=w$early_periods+w$middle_periods)w$J_middle else w$J_late
    base<-cbind(w[CS[1:4]],data.frame(J=J))
    for(i in seq_along(S))for(a in actions_for(S[i],"all")){
      row<-d$a[match(a,A),];k<-K[i];d0<-D[i]
      p<-setNames(rep(0,length(S)),S)
      reward<-train<-search<-none<-rej<-exit<-hire<-sep<-inaccurate<-wage<-cost<-0
      if(E[i]){
        j<-2*k+d0+1;stay<-d$e$stay[j]*w$stay_scale
        wage<-if(TIER[i]==0)d$e$wage_entry[j] else d$e$wage_progressed[j]
        reward<-wage;sep<-1-stay
        learn<-if(k==0)w$work_learn_p else 0
        kp<-if(k==0)c(1-learn,learn) else c(0,1)
        for(k2 in 0:1){
          p[state_u(k2)]<-kp[k2+1]*(1-stay)
          p[state_e(k2,d0,1)]<-kp[k2+1]*stay
        }
      } else {
        reward<-d$g$unemployment_flow;cost<-row$cost
        if(a=="learn"){
          cost<-cost*w$learn_cost_scale;train<-1
          l<-if(k==0)w$learn_p else 0
          p[state_u(k)]<-1-l;if(k==0)p["U1"]<-l
        } else if(row$package!="none"){
          z<-cbind(base,data.frame(action=a,K=k))
          f<-d$f[match(key(z,c(CS,"action","K")),fkey),]
          gate(nrow(f)==1&&!anyNA(f$retained),"M04_UNSUPPORTED_MARKET")
          search<-1;inaccurate<-row$D;none<-f$none;rej<-f$rejected;exit<-f$early_exit;hire<-f$retained
          p[state_u(k)]<-1-hire;p[state_e(k,row$D,0)]<-hire
          reward<-reward-row$D*(d$g$inaccurate_rejection_loss*rej+d$g$inaccurate_early_exit_loss*exit)
        } else p[state_u(k)]<-1
        reward<-reward-cost
      }
      gate(pv(p)&&abs(sum(p)-1)<1e-10,"M04_TRANSITION_MASS")
      zz[[length(zz)+1]]<-data.frame(world=w$world,t=t,J=J,state=S[i],action=a,
        reward=reward,wage=wage,cost=cost,training=train,search=search,inaccurate=inaccurate,
        none=none,rejected=rej,early_exit=exit,entry=hire,separation=sep,as.list(p),check.names=FALSE)
    }
  }
  bind(zz)
}
solve<-function(ker,tv,gamma,H,id,set,worlds,objective="utility"){
  value<-tv;act<-matrix("",H,length(S),dimnames=list(NULL,S));v0<-matrix(NA_real_,H,length(S),dimnames=list(NULL,S))
  po<-qa<-list()
  for(t in H:1){
    v<-numeric(length(S))
    for(i in seq_along(S)){
      s<-S[i];r<-ker[ker$t==t&ker$state==s,,drop=FALSE]
      a<-actions_for(s,set);sol<-bellman(r,value,gamma,worlds,a)
      act[t,i]<-sol$action;v[i]<-sol$value;v0[t,i]<-sol$value
      po[[length(po)+1]]<-data.frame(H=H,policy=id,objective=objective,set=set,t=t,state=s,action=sol$action,value=sol$value,
        margin=sol$margin,ties=paste(a[sol$best],collapse=";"))
      qa[[length(qa)+1]]<-data.frame(H=H,policy=id,objective=objective,set=set,t=t,state=s,action=a,
        lower=sol$lower,upper=sol$upper,worst=sol$worst,chosen=a==sol$action)
    }
    value<-v
  }
  list(act=act,value=v0,policy=bind(po),q=bind(qa))
}
fixed<-function(H,choice) {
  mat<-matrix("work",H,length(S),dimnames=list(NULL,S))
  mat[,1:2]<-if(choice=="learn_until_V")rep(c("learn","evidence_search"),each=H) else choice
  mat
}
# Forward marginal distribution for a fixed decision rule in an actual world.
# Stage rewards apply now, transitions occur at the end of each period.
evaluate<-function(ker,tv,gamma,H,act,world,id,initial){
  z<-ker[ker$world==world,];x<-as.numeric(S==initial);path<-list()
  ev<-c("reward","wage","cost","training","search","inaccurate","none","rejected","early_exit","entry","separation")
  for(t in seq_len(H)){
    sub<-z[z$t==t,];idx<-match(paste(S,act[t,],sep="|"),key(sub,c("state","action")))
    r<-sub[idx,];gate(!anyNA(idx),"M04_POLICY_ACTION")
    nxt<-as.numeric(x%*%as.matrix(r[S]))
    er<-as.numeric(x%*%as.matrix(r[ev]));names(er)<-ev
    gate(pv(nxt)&&abs(sum(nxt)-1)<1e-9,"M04_FORWARD_MASS")
    path[[t]]<-data.frame(H=H,policy=id,world=world,initial=initial,t=t,
      employed_begin=sum(x[E]),competent_begin=sum(x[K==1]),employed_end=sum(nxt[E]),competent_end=sum(nxt[K==1]),
      as.list(er),discounted_reward=gamma^(t-1)*er["reward"],check.names=FALSE)
    gate(close(sum(nxt[E]),sum(x[E])+er["entry"]-er["separation"]),"M04_EMPLOYMENT_FLOW")
    x<-nxt
  }
  path<-bind(path);terminal<-gamma^H*sum(x*tv)
  summary<-data.frame(H=H,policy=id,world=world,initial=initial,value=sum(path$discounted_reward)+terminal,
    discounted_flow=sum(path$discounted_reward),discounted_terminal=terminal,
    employed_end=sum(x[E]),competent_end=sum(x[K==1]),employed_periods=sum(path$employed_begin),
    training_periods=sum(path$training),search_periods=sum(path$search),inaccurate_periods=sum(path$inaccurate),
    retained_entries=sum(path$entry),early_exits=sum(path$early_exit),rejections=sum(path$rejected),separations=sum(path$separation))
  list(summary=summary,path=path)
}
generate<-function(d){
  ker<-kernel(d);tv<-terminal(d);worlds<-d$w$world;gamma<-d$g$discount
  po<-qs<-eval<-paths<-bounds<-menu<-list()
  employ<-ker;employ$reward<-0
  for(H in d$h){
    policies<-list();solutions<-list();objectives<-character()
    for(objective in c("utility","employment"))for(set in c("all","truthful"))for(w in c(worlds,"robust")){
      id<-paste(objective,w,set,sep=".")
      sol<-solve(if(objective=="utility")ker else employ,if(objective=="utility")tv else as.numeric(E),
        if(objective=="utility")gamma else 1,H,id,set,if(w=="robust")worlds else w,objective)
      po[[length(po)+1]]<-sol$policy;qs[[length(qs)+1]]<-sol$q
      policies[[id]]<-sol$act;solutions[[id]]<-sol;objectives[id]<-objective
    }
    for(a in c("wait","search","search_more","evidence_search","inaccurate_search","learn_until_V")){
      id<-paste0("fixed.",a);policies[[id]]<-fixed(H,a);objectives[id]<-"benchmark"
    }
    for(id in names(policies))for(w in worlds)for(initial in S[1:2]){
      e<-evaluate(ker,tv,gamma,H,policies[[id]],w,id,initial)
      oracle<-solutions[[paste("utility",w,"all",sep=".")]]$value[1,initial]
      truth<-solutions[[paste("utility",w,"truthful",sep=".")]]$value[1,initial]
      bestemp<-solutions[[paste("employment",w,"all",sep=".")]]$value[1,initial]
      objective<-unname(objectives[id]);isrobust<-grepl("^[^.]+[.]robust[.]",id)
      e$summary$objective<-objective
      e$summary$regret_utility<-max(0,oracle-e$summary$value)
      e$summary$gap_truthful_utility<-truth-e$summary$value
      e$summary$regret_employment<-max(0,bestemp-e$summary$employed_end)
      e$summary$rectangular_bound<-if(isrobust)solutions[[id]]$value[1,initial] else NA_real_
      achieved<-if(objective=="employment")e$summary$employed_end else e$summary$value
      gate(e$summary$value<=oracle+1e-9&&e$summary$employed_end<=bestemp+1e-9&&
        (!isrobust||achieved>=e$summary$rectangular_bound-1e-9),"M04_POLICY_BOUND")
      if(id%in%paste(objective,w,c("all","truthful"),sep="."))
        gate(close(achieved,solutions[[id]]$value[1,initial]),"M04_FORWARD_BACKWARD")
      eval[[length(eval)+1]]<-e$summary;paths[[length(paths)+1]]<-e$path
    }
  }
  eval<-bind(eval)
  for(H in d$h)for(id in unique(eval$policy))for(initial in S[1:2]){
    r<-eval[eval$H==H&eval$policy==id&eval$initial==initial,]
    bounds[[length(bounds)+1]]<-data.frame(H=H,policy=id,initial=initial,objective=r$objective[1],
      worst_fixed_value=min(r$value),best_fixed_value=max(r$value),max_regret_utility=max(r$regret_utility),
      worst_fixed_employment=min(r$employed_end),max_regret_employment=max(r$regret_employment),
      worst_utility_worlds=paste(r$world[abs(r$value-min(r$value))<1e-12],collapse=";"),
      rectangular_bound=r$rectangular_bound[1])
  }
  bounds<-bind(bounds)
  for(H in d$h)for(initial in S[1:2]){
    r<-bounds[bounds$H==H&bounds$initial==initial,]
    # Menu choices, NOT a global maximin/minimax-regret solution for an unknown fixed world.
    # Restrict to explicitly predeclared policies, preserve all mathematical/numeric ties.
    for(criterion in c("worst_fixed_value","max_regret_utility","worst_fixed_employment","max_regret_employment")){
      v<-r[[criterion]];best<-if(startsWith(criterion,"max_regret"))min(v) else max(v)
      ids<-r$policy[abs(v-best)<=1e-12]
      menu[[length(menu)+1]]<-data.frame(H=H,initial=initial,criterion=criterion,value=best,policies=paste(ids,collapse=";"))
    }
  }
  list(bridge=bridge(d),funnel=d$f,kernel=ker,terminal=data.frame(state=S,value=as.numeric(tv),employment=as.numeric(E)),
    policy=bind(po),action_values=bind(qs),evaluation=eval,trajectory=bind(paths),bounds=bounds,menu=bind(menu))
}
