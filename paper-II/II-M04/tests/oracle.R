# No production source imports. Canonical configuration is anchored independently.
# M03 signal branches are recomputed by event enumeration; M04 state transitions
# are built from explicit events and DP is checked using independent matrix algebra.
o_read<-function(folder,n)read.csv(file.path(folder,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
o_key<-function(d,k)do.call(paste,c(lapply(d[k],as.character),sep="|"))
o_bind<-function(z){x<-do.call(rbind,z);rownames(x)<-NULL;x}
o_fail<-function(msg)stop(msg,call.=FALSE)
o_equal<-function(x,y,msg)if(!isTRUE(all.equal(x,y,tolerance=1e-12,check.attributes=FALSE)))o_fail(msg)
o_states<-c("U0","U1","E0_00","E0_01","E0_10","E0_11","E1_00","E1_01","E1_10","E1_11")
o_K<-c(0,1,0,0,1,1,0,0,1,1);o_D<-c(0,0,0,1,0,1,0,1,0,1)
o_actions<-c("wait","learn","search","search_more","evidence_search","inaccurate_search","work")
o_cs<-c("F","belief","cost","mode","J")
o_worlds<-c("stable","contraction","weak_screen","distrust","hard_learning")
o_config<-function(conf){
  control<-list(worlds=data.frame(world=o_worlds,F=c(100,100,100,200,100),belief=c("adaptive","adaptive","stale","adaptive","adaptive"),
    cost=c(.12,.12,.35,.03,.12),mode=c("no_refill","no_refill","refill","no_refill","no_refill"),
    J_early=c(100,100,100,40,100),J_middle=c(100,40,40,20,40),J_late=c(100,20,20,20,20),
    early_periods=rep(2,5),middle_periods=rep(2,5),learn_p=c(.45,.45,.45,.45,.15),
    learn_cost_scale=c(1,1,1,1,1.6),work_learn_p=c(.20,.20,.20,.20,.08),stay_scale=c(1,1,1,1,.9)),
    actions=data.frame(action=o_actions,package=c("none","none","P","P","V","F","none"),
      reach_scale=c(0,0,1,1.6,1,1,0),cost=c(0,.12,.025,.065,.075,.025,0),D=c(0,0,0,0,0,1,0)),
    employment=data.frame(K=c(0,0,1,1),D=c(0,1,0,1),stay=c(.90,.84,.96,.90),
      wage_entry=c(.65,.65,1,1),wage_progressed=c(.85,.85,1.30,1.30)),
    general=data.frame(discount=.96,unemployment_flow=.12,inaccurate_rejection_loss=.15,inaccurate_early_exit_loss=.15,terminal_skill=.25,terminal_wage_multiple=.50),
    horizon=data.frame(T=c(1,4,8,12)))
  for(n in names(control)){
    x<-o_read(conf,n)
    if(!identical(names(x),names(control[[n]])))o_fail(paste0("CONFIG_SCHEMA_",n))
    o_equal(x,control[[n]],paste0("CONFIG_VALUE_",n))
  }
  control
}
o_inputs<-function(base){
  al<-o_read(base,"m03-allocation");sc<-o_read(base,"m03-screening")
  st<-o_read(base,"m03-strata");si<-o_read(base,"m03-signals");co<-o_read(base,"m03-cohort")
  ms<-o_read(base,"m03-states");fu<-o_read(base,"m01-funnel")
  o_equal(as.matrix(si[,3:5]),matrix(c(.8,.05,.15,.6,.25,.15,.35,.30,.35,.15,.65,.20,.2,.1,.7,.1,.3,.6),6,byrow=TRUE),"BASELINE_SIGNAL")
  o_equal(si$strategy,rep(c("P","V","F"),each=2),"BASELINE_SIGNAL_ROLE")
  o_equal(si$K,rep(0:1,3),"BASELINE_SIGNAL_K")
  o_equal(co$competent,c(.50,.75,.60),"BASELINE_COMPETENCE")
  o_equal(ms$retention,c(.60,.45,.92,.82),"BASELINE_RETENTION")
  o_equal(fu$opportunity_bp[fu$world=="W1"],c(1500,2400,3000),"BASELINE_REACH")
  # Merge full M03 quantities on their advertised keys, then enumerate by signal.
  sa<-merge(al,sc[c(o_cs[1:3],"signal","alpha00","alpha01","alpha10","alpha11")],by=c(o_cs[1:3],"signal"),sort=FALSE)
  combo<-unique(sa[o_cs]);out<-list()
  for(i in seq_len(nrow(combo))){
    z<-combo[i,];q<-sa[o_key(sa,o_cs)==o_key(z,o_cs),]
    q<-q[match(c("plain","documented","claim"),q$signal),]
    if(nrow(q)!=3||anyNA(q$eligible))o_fail("BASELINE_MARKET_KEY")
    for(j in 1:4)for(k in 0:1){
      a<-o_actions[j+2];pack<-c("P","P","V","F")[j];d<-as.integer(j==4)
      p<-c(.15,.24,.24,.30)[j];rho<-c(.60,.45,.92,.82)[2*k+d+1]
      sigma<-as.numeric(si[si$strategy==pack&si$K==k,c("plain","documented","claim")])
      # Joint probability events: not reached; reached/not screened;
      # rejected, started and exits, started and retained. Independent explicit sum.
      branches<-c(1-p,0,0,0)
      for(g in 1:3){
        z0<-p*sigma[g]
        prob<-q$screened[g]/q$eligible[g]
        pass<-q[g,paste0("alpha",k,d)]
        branches<-branches+z0*c(1-prob,prob*(1-pass),prob*pass*(1-rho),prob*pass*rho)
      }
      out[[length(out)+1]]<-cbind(z,data.frame(action=a,K=k,D=d,none=branches[1],rejected=branches[2],early_exit=branches[3],retained=branches[4]))
    }
  }
  f<-o_bind(out)
  bridge<-list();kk<-o_key(f,c(o_cs,"action","K"))
  for(i in seq_len(nrow(st))){
    r<-st[i,];t<-r[rep(1,2),o_cs];t$action<-c(P="search",V="evidence_search",F="inaccurate_search")[r$strategy];t$K<-0:1
    x<-f[match(o_key(t,c(o_cs,"action","K")),kk),c("none","rejected","early_exit","retained")]
    p<-c(P=.50,V=.75,F=.60)[r$strategy]
    v<-r$N*((1-p)*as.numeric(x[1,])+p*as.numeric(x[2,]))
    e<-max(abs(v-as.numeric(r[c("none","rejected","early_exit","retained")])))
    if(e>1e-8)o_fail("M03_BRIDGE")
    bridge[[i]]<-cbind(r[c(o_cs,"strategy","N")],data.frame(none=v[1],rejected=v[2],early_exit=v[3],retained=v[4],max_abs_error=e))
  }
  list(funnel=f,bridge=o_bind(bridge))
}
o_kernel<-function(cfg,f){
  out<-list();ev<-c("reward","wage","cost","training","search","inaccurate","none","rejected","early_exit","entry","separation")
  kk<-o_key(f,c(o_cs,"action","K"))
  for(wi in 1:5)for(t in 1:12){
    w<-cfg$worlds[wi,];J<-as.numeric(w[c("J_early","J_middle","J_late")][1,if(t<=2)1 else if(t<=4)2 else 3])
    for(i in 1:10){
      k<-o_K[i];d<-o_D[i]
      for(a in if(i<=2)1:6 else 7){
        v<-setNames(numeric(length(ev)),ev)
        if(i<=2){
          v["reward"]<-.12
          if(a==1){
            dest<-i;prob<-1
          } else if(a==2){
            v["training"]<-1;v["cost"]<-.12*w$learn_cost_scale
            dest<-c(i,2);prob<-if(k==0)c(1-w$learn_p,w$learn_p) else c(1,0)
          } else {
            z<-data.frame(F=w$F,belief=w$belief,cost=w$cost,mode=w$mode,J=J,action=o_actions[a],K=k)
            fr<-f[match(o_key(z,c(o_cs,"action","K")),kk),]
            if(anyNA(fr$retained))o_fail("KERNEL_MARKET_LOOKUP")
            v[c("none","rejected","early_exit","entry")]<-as.numeric(fr[c("none","rejected","early_exit","retained")])
            v["search"]<-1;v["inaccurate"]<-as.numeric(a==6)
            v["cost"]<-c(.025,.065,.075,.025)[a-2]
            v["reward"]<-v["reward"]-v["inaccurate"]*.15*(v["rejected"]+v["early_exit"])
            dest<-c(i,3+2*k+as.numeric(a==6))
            prob<-c(sum(v[c("none","rejected","early_exit")]),v["entry"])
          }
          v["reward"]<-v["reward"]-v["cost"]
        } else {
          stay<-c(.90,.84,.96,.90)[2*k+d+1]*w$stay_scale
          v["separation"]<-1-stay
          v["wage"]<-if(i<=6)c(.65,1)[k+1] else c(.85,1.30)[k+1]
          v["reward"]<-v["wage"]
          # Four events: skill persistence/acquisition crossed with separation/stay.
          skill<-if(k==0)c(1-w$work_learn_p,w$work_learn_p) else c(0,1)
          dest<-c(1,2,7+d,9+d)
          prob<-c(skill*(1-stay),skill*stay)
        }
        pp<-numeric(10)
        for(j in seq_along(dest))pp[dest[j]]<-pp[dest[j]]+prob[j]
        names(pp)<-o_states
        if(abs(sum(pp)-1)>1e-10||any(pp< -1e-10))o_fail("KERNEL_PROBABILITY")
        out[[length(out)+1]]<-data.frame(world=w$world,t=t,J=J,state=o_states[i],action=o_actions[a],
          as.list(v),as.list(pp),check.names=FALSE)
      }
    }
  }
  o_bind(out)
}
o_oracle<-function(conf="config",base="baseline"){
  cfg<-o_config(conf);inp<-o_inputs(base);ker<-o_kernel(cfg,inp$funnel)
  # Dense numeric arrays indexed by period, latent state and action, distinct
  # from the production keyed-dataframe policy iteration.
  events<-c("reward","wage","cost","training","search","inaccurate","none","rejected","early_exit","entry","separation")
  z<-array(NA_real_,dim=c(5,12,10,7,21))
  for(i in seq_len(nrow(ker))){
    r<-ker[i,];z[match(r$world,o_worlds),r$t,match(r$state,o_states),match(r$action,o_actions),]<-as.numeric(r[c(events,o_states)])
  }
  tv<-c(0,.25,.325,.325,.75,.75,.425,.425,.9,.9)
  emp<-c(0,0,rep(1,8));gamma<-.96
  po<-qa<-ev<-tra<-bounds<-menu<-list()
  for(H in c(1,4,8,12)){
    pol<-list();opt<-list();types<-character()
    for(objective in c("utility","employment"))for(set in c("all","truthful"))for(wi in 1:6){
      worlds<-if(wi==6)1:5 else wi
      id<-paste(objective,c(o_worlds,"robust")[wi],set,sep=".")
      objective_tv<-if(objective=="utility")tv else emp
      # State values are column t. Terminal values live in H+1.
      v<-matrix(0,10,H+1);v[,H+1]<-objective_tv;p<-matrix(NA_integer_,H,10)
      for(t in H:1)for(i in 1:10){
        actions<-if(i<=2)if(set=="truthful")1:5 else 1:6 else 7
        mat<-matrix(0,length(worlds),length(actions))
        for(wj in seq_along(worlds))for(aj in seq_along(actions)){
          x<-z[worlds[wj],t,i,actions[aj],]
          mat[wj,aj]<-if(objective=="utility")x[1]+gamma*sum(x[12:21]*v[,t+1]) else sum(x[12:21]*v[,t+1])
        }
        lo<-apply(mat,2,min);hi<-apply(mat,2,max)
        best<-which(abs(lo-max(lo))<=1e-12);p[t,i]<-actions[best[1]]
        v[i,t]<-lo[best[1]]
        margin<-if(length(lo)>1)diff(sort(lo,decreasing=FALSE)[(length(lo)-1):length(lo)]) else NA_real_
        po[[length(po)+1]]<-data.frame(H=H,policy=id,objective=objective,set=set,t=t,state=o_states[i],action=o_actions[p[t,i]],
          value=v[i,t],margin=margin,ties=paste(o_actions[actions[best]],collapse=";"))
        qa[[length(qa)+1]]<-data.frame(H=H,policy=id,objective=objective,set=set,t=t,state=o_states[i],action=o_actions[actions],
          lower=lo,upper=hi,worst=vapply(seq_along(actions),function(j)paste(o_worlds[worlds[abs(mat[,j]-lo[j])<=1e-12]],collapse=";"),character(1)),
          chosen=seq_along(actions)==best[1])
      }
      pol[[id]]<-p;opt[[id]]<-v;types[id]<-objective
    }
    for(a in c(1,3,4,5,6,8)){
      id<-paste0("fixed.",if(a==8)"learn_until_V" else o_actions[a])
      p<-matrix(7L,H,10);p[,1]<-if(a==8)2L else a;p[,2]<-if(a==8)5L else a
      pol[[id]]<-p;types[id]<-"benchmark"
    }
    for(id in names(pol))for(w in 1:5){
      p<-pol[[id]]
      # Conditional policy outcome arrays. Expected utility, employment and
      # cumulative event counts via backward evaluation for every initial state.
      B<-array(0,c(10,H+1,21));B[,H+1,1]<-tv;B[,H+1,2]<-emp;B[,H+1,3]<-o_K
      trans<-stage<-vector("list",H)
      for(t in H:1){
        mat<-t(vapply(1:10,function(i)z[w,t,i,p[t,i],],numeric(21)))
        P<-mat[,12:21];y<-mat[,1:11];trans[[t]]<-P;stage[[t]]<-y
        B[,t,1]<-y[,1]+gamma*(P%*%B[,t+1,1])
        B[,t,2]<-P%*%B[,t+1,2];B[,t,3]<-P%*%B[,t+1,3]
        B[,t,4]<-emp+P%*%B[,t+1,4]
        B[,t,5:10]<-y[,c(4,5,6,10,9,8)]+P%*%B[,t+1,5:10]
        B[,t,11]<-y[,11]+P%*%B[,t+1,11]
      }
      for(i in 1:2){
        x<-as.numeric(1:10==i);disc<-0
        for(t in 1:H){
          nxt<-as.numeric(crossprod(trans[[t]],x))
          v<-as.numeric(crossprod(stage[[t]],x));names(v)<-events
          dr<-gamma^(t-1)*v["reward"];disc<-disc+dr
          tra[[length(tra)+1]]<-data.frame(H=H,policy=id,world=o_worlds[w],initial=o_states[i],t=t,
            employed_begin=sum(x*emp),competent_begin=sum(x*o_K),employed_end=sum(nxt*emp),competent_end=sum(nxt*o_K),
            as.list(v),discounted_reward=as.numeric(dr))
          x<-nxt
        }
        terminal<-gamma^H*sum(x*tv)
        if(abs(B[i,1,1]-disc-terminal)>1e-9||abs(B[i,1,2]-sum(x*emp))>1e-9)o_fail("ORACLE_FORWARD_BACKWARD")
        v<-B[i,1,];u<-opt[[paste("utility",o_worlds[w],"all",sep=".")]][i,1]
        truth<-opt[[paste("utility",o_worlds[w],"truthful",sep=".")]][i,1]
        employment<-opt[[paste("employment",o_worlds[w],"all",sep=".")]][i,1]
        rb<-if(grepl("^[^.]+[.]robust[.]",id))opt[[id]][i,1] else NA_real_
        ev[[length(ev)+1]]<-data.frame(H=H,policy=id,world=o_worlds[w],initial=o_states[i],value=v[1],
          discounted_flow=as.numeric(disc),discounted_terminal=terminal,employed_end=v[2],competent_end=v[3],
          employed_periods=v[4],training_periods=v[5],search_periods=v[6],inaccurate_periods=v[7],
          retained_entries=v[8],early_exits=v[9],rejections=v[10],separations=v[11],objective=unname(types[id]),
          regret_utility=max(0,u-v[1]),gap_truthful_utility=truth-v[1],regret_employment=max(0,employment-v[2]),rectangular_bound=rb)
      }
    }
  }
  e<-o_bind(ev)
  for(H in c(1,4,8,12))for(id in unique(e$policy))for(initial in o_states[1:2]){
    r<-e[e$H==H&e$policy==id&e$initial==initial,]
    bounds[[length(bounds)+1]]<-data.frame(H=H,policy=id,initial=initial,objective=r$objective[1],
      worst_fixed_value=min(r$value),best_fixed_value=max(r$value),max_regret_utility=max(r$regret_utility),
      worst_fixed_employment=min(r$employed_end),max_regret_employment=max(r$regret_employment),
      worst_utility_worlds=paste(r$world[abs(r$value-min(r$value))<1e-12],collapse=";"),rectangular_bound=r$rectangular_bound[1])
  }
  b<-o_bind(bounds)
  for(H in c(1,4,8,12))for(initial in o_states[1:2]){
    r<-b[b$H==H&b$initial==initial,]
    for(criterion in c("worst_fixed_value","max_regret_utility","worst_fixed_employment","max_regret_employment")){
      v<-r[[criterion]];best<-if(startsWith(criterion,"max_regret"))min(v) else max(v)
      menu[[length(menu)+1]]<-data.frame(H=H,initial=initial,criterion=criterion,value=best,policies=paste(r$policy[abs(v-best)<=1e-12],collapse=";"))
    }
  }
  list(bridge=inp$bridge,funnel=inp$funnel,kernel=ker,terminal=data.frame(state=o_states,value=tv,employment=emp),
    policy=o_bind(po),action_values=o_bind(qa),evaluation=e,trajectory=o_bind(tra),bounds=b,menu=o_bind(menu))
}
o_keys<-list(bridge=c(o_cs,"strategy"),funnel=c(o_cs,"action","K"),kernel=c("world","t","state","action"),terminal="state",
  policy=c("H","policy","t","state"),action_values=c("H","policy","t","state","action"),
  evaluation=c("H","policy","world","initial"),trajectory=c("H","policy","world","initial","t"),
  bounds=c("H","policy","initial"),menu=c("H","initial","criterion"))
verify_table<-function(name,x,ref){
  fail<-function(s)o_fail(paste(name,s,sep=":"))
  if(!identical(names(x),names(ref)))fail("SCHEMA")
  k<-o_key(x,o_keys[[name]]);rk<-o_key(ref,o_keys[[name]])
  if(anyDuplicated(k)||length(k)!=length(rk)||!setequal(k,rk))fail("KEY")
  x<-x[match(rk,k),,drop=FALSE]
  for(n in names(ref)){
    a<-x[[n]];b<-ref[[n]];good<-!is.na(b)
    if(!identical(is.na(a),is.na(b)))fail(paste0("NA_",n))
    if(is.numeric(b)){
      if(!is.numeric(a)||any(!is.finite(a[good]))||any(abs(a[good]-b[good])>3e-9*pmax(1,abs(b[good]))))fail(paste0("VALUE_",n))
    } else if(!identical(as.character(a[good]),as.character(b[good])))fail(paste0("VALUE_",n))
  }
  nrow(ref)*ncol(ref)
}
