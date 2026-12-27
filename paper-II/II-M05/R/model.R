read_design<-function(conf="config",base="baseline"){
  rd<-function(f,n)read.csv(file.path(f,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
  l<-rd(conf,"liquidity");a<-rd(conf,"action_tokens");w<-rd(conf,"wage_tokens")
  pa<-rd(conf,"world_pairs");h<-rd(conf,"horizon");b<-rd(conf,"runway");p<-rd(conf,"prior");wt<-rd(conf,"weights");md<-rd(conf,"mandates")
  gate(identical(names(l),c("living_tokens","unemployment_tokens","inaccuracy_loss_tokens","distress_entry_loss","distress_flow"))&&
    identical(names(a),c("action","tokens"))&&identical(names(w),c("tier","K","tokens"))&&identical(names(pa),c("pair","left","right","max_horizon"))&&
    identical(names(h),"H")&&identical(names(b),"cash")&&identical(names(p),"prior_left")&&identical(names(wt),c("weight","wU","wE","wX"))&&identical(names(md),c("mandate","min_employment","max_distress")),"M05_SCHEMA")
  gate(nrow(l)==1&&all(vapply(l[1:3],integers,logical(1)))&&l$living_tokens>0&&
    all(vapply(l[4:5],nn,logical(1)))&&identical(a$action,A[1:7])&&integers(a$tokens)&&all(a$tokens[c(1,7)]==0)&&
    nrow(w)==4&&setequal(key(w,c("tier","K")),c("0|0","0|1","1|0","1|1"))&&integers(w$tokens)&&
    nrow(pa)>0&&!anyDuplicated(pa$pair)&&all(grepl("^[A-Za-z0-9_]+$",pa$pair))&&all(pa$left!=pa$right)&&integers(pa$max_horizon)&&all(pa$max_horizon>=1&pa$max_horizon<=8)&&
    length(h$H)>0&&integers(h$H)&&all(h$H>=1&h$H<=8)&&!anyDuplicated(h$H)&&
    length(b$cash)>0&&integers(b$cash)&&all(b$cash<=100)&&!anyDuplicated(b$cash)&&
    length(p$prior_left)>1&&pv(p$prior_left)&&all(c(0,1)%in%p$prior_left)&&!anyDuplicated(p$prior_left)&&
    nrow(wt)>0&&!anyDuplicated(wt$weight)&&all(grepl("^[A-Za-z0-9_]+$",wt$weight))&&
    all(vapply(wt[-1],nn,logical(1)))&&all(rowSums(wt[-1])>0)&&nrow(md)>0&&!anyDuplicated(md$mandate)&&all(grepl("^[A-Za-z0-9_]+$",md$mandate))&&pv(md$min_employment)&&pv(md$max_distress),"M05_DESIGN")
  k<-rd(base,"m04-kernel");tv<-rd(base,"m04-terminal");g<-rd(base,"m04-general");a0<-rd(base,"m04-actions")
  gate(!anyDuplicated(key(k,c("world","t","state","action")))&&all(vapply(k[S[1:10]],pv,logical(1)))&&
    all(abs(rowSums(k[S[1:10]])-1)<1e-10)&&identical(tv$state,S[1:10])&&all(is.finite(tv$value))&&
    identical(a0$action,A[1:7])&&all(pa$left%in%k$world)&&all(pa$right%in%k$world)&&all(w$tokens>=l$living_tokens),"M05_BASELINE")
  # Positive unemployment resources could cover living, but are not utility.
  list(l=l,a=a,w=w,pa=pa,h=sort(h$H),b=sort(b$cash),p=sort(p$prior_left),wt=wt,md=md,k=k,tv=tv,g=g,a0=a0)
}
# Expand one M04 row into observed events. For work/learn, next state is observed.
# Search's no-screen, reject, early exit and retained entry are distinct observable events.
raw_events<-function(r,d){
  if(r$search==1){
    probs<-as.numeric(r[c("none","rejected","early_exit","entry")])
    to<-c(rep(r$state,3),paste0("E0_",substr(r$state,2,2),as.integer(r$inaccurate)))
    observation<-c("none","rejected","early_exit","entry")
    reward<-rep(d$g$unemployment_flow-r$cost,4)
    if(r$inaccurate==1)reward[2:3]<-reward[2:3]-c(d$g$inaccurate_rejection_loss,d$g$inaccurate_early_exit_loss)
  } else {
    probs<-as.numeric(r[S[1:10]]);to<-S[1:10];observation<-paste0("next_",to);reward<-rep(r$reward,10)
  }
  data.frame(observation=observation,to=to,prob=probs,reward=reward)
}
# Build and verify a common observation/reward alphabet for a pair. This module
# restricts pairs to common observable event-level reward/fees and cash schedule.
# The hidden world must not be silently revealed through different paid prices.
events<-function(d){
  out<-bridges<-list();templates<-list()
  for(i in seq_len(nrow(d$pa))){
    pair<-d$pa[i,];h<-min(pair$max_horizon,max(d$h));ks<-d$k[d$k$world==pair$left&d$k$t<=h,]
    other<-d$k[d$k$world==pair$right&d$k$t<=h,]
    idx<-match(key(ks,c("t","state","action")),key(other,c("t","state","action")))
    gate(!anyNA(idx)&&nrow(ks)==nrow(other),"M05_PAIR_KEYS")
    for(j in seq_len(nrow(ks))){
      r<-ks[j,];z<-other[idx[j],]
      a<-raw_events(r,d);b<-raw_events(z,d)
      gate(identical(a$observation,b$observation)&&identical(a$to,b$to)&&close(a$reward,b$reward)&&
        close(r$cost,z$cost)&&close(r$wage,z$wage),"M05_OBSERVABLE_REWARD_MISMATCH")
      for(w in 1:2){
        ev<-if(w==1)a else b;rr<-if(w==1)r else z
        sums<-vapply(S[1:10],function(s)sum(ev$prob[ev$to==s]),numeric(1))
        err<-max(abs(sums-as.numeric(rr[S[1:10]])))
        reward_err<-abs(sum(ev$prob*ev$reward)-rr$reward)
        gate(err<1e-9&&reward_err<1e-9&&abs(sum(ev$prob)-1)<1e-10,"M05_M04_BRIDGE")
        bridges[[length(bridges)+1]]<-data.frame(pair=pair$pair,world=rr$world,t=rr$t,state=rr$state,action=rr$action,
          transition_error=err,reward_error=reward_err)
      }
      active<-a$prob>0|b$prob>0;a<-a[active,];b<-b[active,]
      if(r$state%in%c("U0","U1")){
        due<-d$l$living_tokens+d$a$tokens[match(r$action,d$a$action)]-d$l$unemployment_tokens
        delta<-rep(-due,nrow(a))
        if(r$inaccurate==1)delta<-delta-d$l$inaccuracy_loss_tokens*(a$observation%in%c("rejected","early_exit"))
      } else {
        tier<-as.integer(substr(r$state,2,2));k<-as.integer(substr(r$state,4,4))
        cash<-d$w$tokens[d$w$tier==tier&d$w$K==k]
        due<-0;delta<-rep(cash-d$l$living_tokens,nrow(a))
      }
      q<-data.frame(pair=pair$pair,t=r$t,state=r$state,action=r$action,observation=a$observation,to=a$to,
        p_left=a$prob,p_right=b$prob,reward=a$reward,upfront=max(0,due),cash_delta=delta)
      out[[length(out)+1]]<-q
      templates[[paste(pair$pair,r$t,r$state,r$action,sep="|")]]<-q
    }
  }
  list(table=bind(out),bridge=bind(bridges),templates=templates)
}
# Expand weight grid for both feasible action sets plus fixed benchmark rules.
policies<-function(d){
  w<-d$wt
  z<-bind(lapply(c("all","truthful"),function(s)data.frame(policy=paste(w$weight,s,sep="."),weight=w$weight,set=s,
    wU=w$wU,wE=w$wE,wX=w$wX,rule="opt")))
  rules<-c("wait","search","search_more","evidence_search","inaccurate_search","learn_until_V")
  r<-data.frame(policy=paste0("fixed.",rules),weight="benchmark",set=ifelse(rules=="inaccurate_search","all","truthful"),
    wU=1,wE=0,wX=0,rule=rules)
  rbind(z,r)
}
# Candidate rule has observed time/state/cash/p. For mode frozen,
# belief is not updated *for planning*, and the planner is a resampled-world
# heuristic. The actual forward evaluation always keeps the world fixed.
make_solver<-function(d,ev,pair,H,mode){
  gate(mode%in%c("adaptive","frozen"),"M05_MODE")
  pol<-policies(d);n<-nrow(pol)
  W<-rbind(pol$wU,pol$wE,-pol$wX);gamma<-d$g$discount
  cache<-new.env(hash=TRUE,parent=emptyenv());terminal_cache<-new.env(hash=TRUE,parent=emptyenv())
  empty<-matrix(0,length(MET),n,dimnames=list(MET,NULL))
  tv<-setNames(c(d$tv$value,0),S)
  emp<-as.integer(startsWith(S,"E"));names(emp)<-S
  comp<-setNames(c(0,1,0,0,1,1,0,0,1,1,0),S)
  counts<-c(nodes=0,edges=0)
  terminal<-function(s,cash){
    id<-paste(s,cash,sep="|");if(exists(id,terminal_cache,inherits=FALSE))return(get0(id,terminal_cache,inherits=FALSE))
    z<-empty;z[1,]<-gamma^H*tv[s];z[2,]<-emp[s];z[3,]<-as.integer(s=="X")
    z[7,]<-cash;z[8,]<-comp[s]
    result<-list(f=z,l=z,r=z,action=rep("terminal",n),score=colSums(W*z[1:3,,drop=FALSE]));assign(id,result,terminal_cache);result
  }
  default_row<-function(s,cash,act){
    data.frame(observation=act,to="X",p_left=1,p_right=1,
      reward=if(act=="default")-d$l$distress_entry_loss else -d$l$distress_flow,
      upfront=0,cash_delta=-cash)
  }
  get<-function(t,s,cash,p){
    if(t==H+1)return(terminal(s,cash))
    # Cash is integer, p is unrounded double. The cache is scoped by pair/H/mode.
    id<-paste(t,s,cash,belief_key(p),sep="|")
    if(exists(id,cache,inherits=FALSE))return(get0(id,cache,inherits=FALSE))
    counts["nodes"]<<-counts["nodes"]+1
    if(s=="X"){acts<-"distress";cur<-list(default_row(s,cash,"distress"))}
    else if(startsWith(s,"E")){
      acts<-"work";cur<-list(ev$templates[[paste(pair,t,s,"work",sep="|")]])
    } else {
      cand<-A[1:6];rows<-lapply(cand,function(a)ev$templates[[paste(pair,t,s,a,sep="|")]])
      gate(all(vapply(rows,function(x)!is.null(x),logical(1))),"M05_TEMPLATE")
      afford<-vapply(rows,function(x)x$upfront[1]<=cash,logical(1))
      acts<-cand[afford];cur<-rows[afford]
      if(!length(acts)){acts<-"default";cur<-list(default_row(s,cash,"default"))}
    }
    # For benchmark rules: if preferred action is unaffordable, wait if feasible,
    # otherwise forced default. No substitution to other search strategies.
    preferred<-pol$rule
    preferred[preferred=="learn_until_V"]<-if(s=="U0")"learn" else "evidence_search"
    preferred[pol$rule!="opt"&startsWith(s,"E")]<-"work"
    preferred[pol$rule!="opt"&s=="X"]<-"distress"
    pref<-ifelse(preferred%in%acts,preferred,if("wait"%in%acts)"wait" else acts[1])
    best<-rep(-Inf,n);chosen<-rep("",n);bf<-bl<-br<-empty
    for(ai in seq_along(acts)){
      a<-acts[ai];z<-cur[[ai]];gate(!is.null(z),"M05_EVENT_TEMPLATE")
      f<-l<-r<-empty
      for(i in seq_len(nrow(z))){
        pl<-z$p_left[i];pr<-z$p_right[i];pp<-bayes(p,pl,pr)
        if(pp["prob"]==0)next
        counts["edges"]<<-counts["edges"]+1
        to<-z$to[i];cash2<-cash+z$cash_delta[i];reward<-z$reward[i]
        # Upfront affordability holds; only a realized discrepancy loss may
        # subsequently overdraw cash. Default already carries its own penalty.
        if(cash2<0){to<-"X";cash2<-0;reward<-reward-d$l$distress_entry_loss}
        gate(integers(cash2),"M05_CASH")
        child<-get(t+1,to,cash2,if(mode=="adaptive")unname(pp["posterior"]) else p)
        now<-c(gamma^(t-1)*reward,0,0,as.numeric(a=="learn"),as.numeric(a%in%A[3:6]),as.numeric(a=="inaccurate_search"),0,0)
        f<-f+pp["prob"]*(child$f+now)
        if(pl>0)l<-l+pl*(child$l+now)
        if(pr>0)r<-r+pr*(child$r+now)
      }
      score<-colSums(W*f[1:3,,drop=FALSE])
      allowed<-(pol$rule=="opt"&(pol$set=="all"|a!="inaccurate_search"))|(pol$rule!="opt"&pref==a)
      improve<-allowed & (score>best+1e-12)
      if(any(improve)){
        best[improve]<-score[improve];chosen[improve]<-a
        bf[,improve]<-f[,improve,drop=FALSE];bl[,improve]<-l[,improve,drop=FALSE];br[,improve]<-r[,improve,drop=FALSE]
      }
    }
    gate(all(is.finite(best))&&all(nzchar(chosen)),"M05_NO_ACTION")
    result<-list(f=bf,l=bl,r=br,action=chosen,score=best)
    assign(id,result,cache);result
  }
  list(query=get,counts=function()counts,pol=pol,W=W)
}
# Numerical probabilities can move a few ulps outside [0,1] from accumulation.
clean_metrics<-function(x){
  for(m in c("employment","distress","competent")){
    gate(all(x[m,]>=-1e-10&x[m,]<=1+1e-10),"M05_METRIC_DOMAIN")
    x[m,]<-pmin(1,pmax(0,x[m,]))
  }
  x
}
# Restricted deterministic menu with explicit probability constraints.
# The best-of-menu utility is a feasible lower bound on the constrained optimum
# when the menu contains a feasible policy, not proof of global optimality.
mandates<-function(x,d){
  out<-list()
  for(pair in d$pa$pair)for(H in d$h[d$h<=d$pa$max_horizon[d$pa$pair==pair]])for(cash in d$b)for(initial in S[1:2])for(p in d$p)for(set in c("all","truthful")){
    z<-x[x$pair==pair&x$H==H&x$cash==cash&x$initial==initial&x$prior_left==p&
      (set=="all"|x$set=="truthful"),]
    for(j in seq_len(nrow(d$md))){
      m<-d$md[j,];ok<-which(z$employment>=m$min_employment-1e-10&z$distress<=m$max_distress+1e-10)
      if(length(ok)){
        idx<-ok[z$utility[ok]>=max(z$utility[ok])-1e-12]
        r<-z[idx[1],];status<-"FEASIBLE_MENU";ties<-paste(paste(z$mode[idx],z$policy[idx],sep=":"),collapse=";")
        result<-data.frame(status=status,n_feasible=length(ok),mode=r$mode,policy=r$policy,action=r$action,
          utility=r$utility,employment=r$employment,distress=r$distress,ties=ties)
      } else result<-data.frame(status="NO_MENU_POLICY",n_feasible=0L,mode=NA_character_,policy=NA_character_,action=NA_character_,
        utility=NA_real_,employment=NA_real_,distress=NA_real_,ties=NA_character_)
      out[[length(out)+1]]<-cbind(data.frame(pair=pair,H=H,cash=cash,initial=initial,prior_left=p,menu=set),m,result)
    }
  }
  bind(out)
}
generate<-function(d){
  ev<-events(d);pol<-policies(d);nt<-nrow(pol);res<-stats<-list()
  for(pair in d$pa$pair)for(H in d$h[d$h<=d$pa$max_horizon[d$pa$pair==pair]])for(p in d$p){
    for(mode in if(p%in%c(0,1))"adaptive" else c("adaptive","frozen")){
      sol<-make_solver(d,ev,pair,H,mode)
      for(cash in d$b)for(initial in S[1:2]){
        z<-sol$query(1,initial,cash,p)
        # actual mixture of *fixed-world* evaluations, not the frozen planner's resampled prediction.
        actual<-clean_metrics(p*z$l+(1-p)*z$r);plan<-clean_metrics(z$f)
        left<-if(p>0)clean_metrics(z$l) else matrix(NA_real_,length(MET),nt,dimnames=list(MET,NULL))
        right<-if(p<1)clean_metrics(z$r) else matrix(NA_real_,length(MET),nt,dimnames=list(MET,NULL))
        if(mode=="adaptive")gate(close(actual,plan),"M05_BAYES_FORWARD")
        gate(all(actual["employment",]+actual["distress",]<=1+1e-9),"M05_TERMINAL_PARTITION")
        actual_score<-colSums(sol$W*actual[1:3,,drop=FALSE])
        x<-cbind(data.frame(pair=pair,H=H,prior_left=p,cash=cash,initial=initial,mode=mode),
          pol,data.frame(action=z$action,score=actual_score,planning_score=z$score,
            as.data.frame(t(actual)),as.data.frame(t(left[1:3,,drop=FALSE])),as.data.frame(t(right[1:3,,drop=FALSE])),check.names=FALSE))
        names(x)[(ncol(x)-5):ncol(x)]<-c("left_utility","left_employment","left_distress","right_utility","right_employment","right_distress")
        res[[length(res)+1]]<-x
      }
      st<-sol$counts();stats[[length(stats)+1]]<-data.frame(pair=pair,H=H,prior_left=p,mode=mode,nodes=unname(st["nodes"]),edges=unname(st["edges"]))
      rm(sol);invisible(gc(FALSE))
    }
  }
  x<-bind(res)
  # Information and action-set comparisons: no probabilities over pairs.
  info<-list();sets<-list()
  for(pair in d$pa$pair)for(H in d$h[d$h<=d$pa$max_horizon[d$pa$pair==pair]])for(cash in d$b)for(initial in S[1:2]){
    z<-x[x$pair==pair&x$H==H&x$cash==cash&x$initial==initial&x$rule=="opt",]
    for(p in d$p[d$p>0&d$p<1]){
      s<-z[z$prior_left==p&z$mode=="adaptive",];f<-z[z$prior_left==p&z$mode=="frozen",]
      l<-z[z$prior_left==1,];r<-z[z$prior_left==0,]
      f<-f[match(s$policy,f$policy),];l<-l[match(s$policy,l$policy),];r<-r[match(s$policy,r$policy),]
      perfect<-p*l$score+(1-p)*r$score
      gate(all(s$score>=f$score-1e-9)&&all(perfect>=s$score-1e-9),"M05_INFORMATION_BOUND")
      info[[length(info)+1]]<-data.frame(pair=pair,H=H,cash=cash,initial=initial,prior_left=p,policy=s$policy,weight=s$weight,set=s$set,
        adaptive=s$score,frozen=f$score,perfect=perfect,learning_gain=pmax(0,s$score-f$score),perfect_info_gap=pmax(0,perfect-s$score))
      a<-s[s$set=="all",];v<-s[s$set=="truthful",];v<-v[match(a$weight,v$weight),]
      gate(all(a$score>=v$score-1e-9),"M05_ACTION_SET_BOUND")
      sets[[length(sets)+1]]<-data.frame(pair=pair,H=H,cash=cash,initial=initial,prior_left=p,weight=a$weight,
        unrestricted=a$score,truthful=v$score,gap=pmax(0,a$score-v$score),unrestricted_action=a$action,truthful_action=v$action,
        unrestricted_inaccurate=a$inaccurate)
    }
  }
  # Feasible candidate menu: adaptive, frozen, fixed benchmarks. Point priors
  # are separate known-world problems, not perfect-information policies admitted
  # at a mixed prior. Preserve equivalent points. Truthful menu excludes all-set
  # rules from the comparison even if they happen to select truthful actions.
  front<-list()
  for(pair in d$pa$pair)for(H in d$h[d$h<=d$pa$max_horizon[d$pa$pair==pair]])for(cash in d$b)for(initial in S[1:2])for(p in d$p)for(set in c("all","truthful")){
    z<-x[x$pair==pair&x$H==H&x$cash==cash&x$initial==initial&x$prior_left==p&
      (set=="all"|x$set=="truthful"),]
    nd<-nondominated(z$utility,z$employment,z$distress)
    for(j in which(nd)){
      eq<-abs(z$utility-z$utility[j])<=1e-10&abs(z$employment-z$employment[j])<=1e-10&abs(z$distress-z$distress[j])<=1e-10
      front[[length(front)+1]]<-data.frame(pair=pair,H=H,cash=cash,initial=initial,prior_left=p,menu=set,
        policy=z$policy[j],mode=z$mode[j],action=z$action[j],utility=z$utility[j],employment=z$employment[j],distress=z$distress[j],equivalent=sum(eq))
    }
  }
  trace<-ev$table
  q<-lapply(seq_len(nrow(trace)),function(i)bayes(.5,trace$p_left[i],trace$p_right[i]))
  trace$mixture<-vapply(q,function(z)unname(z["prob"]),numeric(1))
  trace$posterior_left<-vapply(q,function(z)unname(z["posterior"]),numeric(1))
  list(bridge=ev$bridge,events=ev$table,posterior=trace[c("pair","t","state","action","observation","p_left","p_right","mixture","posterior_left")],
    evaluation=x,information=bind(info),action_sets=bind(sets),frontier=bind(front),mandates=mandates(x,d),graph=bind(stats))
}
