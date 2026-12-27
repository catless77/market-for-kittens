# Independent canonical reference. No imports from R/core.R or R/model.R.
# Build an explicit reachable layered graph first, then evaluate it bottom-up,
# selecting each objective separately. The production implementation instead
# recursively memoizes policy vectors during expansion.
o_read<-function(folder,n)read.csv(file.path(folder,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
o_key<-function(d,k)do.call(paste,c(lapply(d[k],as.character),sep="|"))
o_bind<-function(z){x<-do.call(rbind,z);rownames(x)<-NULL;x}
o_fail<-function(msg)stop(msg,call.=FALSE)
o_equal<-function(x,y,msg)if(!isTRUE(all.equal(x,y,tolerance=1e-12,check.attributes=FALSE)))o_fail(msg)
OS<-c("U0","U1","E0_00","E0_01","E0_10","E0_11","E1_00","E1_01","E1_10","E1_11","X")
OA<-c("wait","learn","search","search_more","evidence_search","inaccurate_search","work","default","distress")
OM<-c("utility","employment","distress","training","search","inaccurate","cash_end","competent")
o_config<-function(conf){
  control<-list(liquidity=data.frame(living_tokens=1,unemployment_tokens=0,inaccuracy_loss_tokens=1,distress_entry_loss=1,distress_flow=.2),
    action_tokens=data.frame(action=OA[1:7],tokens=c(0,2,1,2,2,1,0)),
    wage_tokens=data.frame(tier=c(0,0,1,1),K=c(0,1,0,1),tokens=c(4,6,5,8)),
    world_pairs=data.frame(pair=c("matched","stress"),left=c("stable","stable"),right=c("contraction","distrust"),max_horizon=c(6,4)),
    horizon=data.frame(H=c(4,6)),runway=data.frame(cash=c(4,8,12)),prior=data.frame(prior_left=c(0,.25,.5,.75,1)),
    weights=data.frame(weight=c("u","u_e1","u_e4","u_e8","u_x2","u_x8","u_e1_x2","u_e4_x2","u_e8_x2","u_e4_x8","employment","survival","employment_safe"),
      wU=c(rep(1,10),0,0,0),wE=c(0,1,4,8,0,0,1,4,8,4,1,0,1),wX=c(0,0,0,0,2,8,2,2,2,8,0,1,1)),
    mandates=data.frame(mandate=c("safety_only","safe_entry","balanced_entry","employment_push"),min_employment=c(0,.05,.10,.20),max_distress=c(0,0,.10,.50)))
  for(n in names(control)){
    x<-o_read(conf,n);if(!identical(names(x),names(control[[n]])))o_fail(paste0("CONFIG_SCHEMA_",n))
    o_equal(x,control[[n]],paste0("CONFIG_VALUE_",n))
  }
  control
}
o_policies<-function(cfg){
  w<-cfg$weights;out<-list()
  for(set in c("all","truthful"))for(i in seq_len(nrow(w)))out[[length(out)+1]]<-data.frame(policy=paste(w$weight[i],set,sep="."),
    weight=w$weight[i],set=set,wU=w$wU[i],wE=w$wE[i],wX=w$wX[i],rule="opt")
  for(r in c("wait","search","search_more","evidence_search","inaccurate_search","learn_until_V"))
    out[[length(out)+1]]<-data.frame(policy=paste0("fixed.",r),weight="benchmark",
      set=if(r=="inaccurate_search")"all" else "truthful",wU=1,wE=0,wX=0,rule=r)
  o_bind(out)
}
o_event_reference<-function(base,cfg){
  k<-o_read(base,"m04-kernel");tv<-o_read(base,"m04-terminal");g<-o_read(base,"m04-general");a<-o_read(base,"m04-actions")
  o_equal(as.numeric(g[1,]),c(.96,.12,.15,.15,.25,.50),"BASELINE_GENERAL")
  o_equal(a$action,OA[1:7],"BASELINE_ACTION_ROLE")
  o_equal(a$cost,c(0,.12,.025,.065,.075,.025,0),"BASELINE_COST")
  o_equal(tv$state,OS[1:10],"BASELINE_TERMINAL_STATE")
  o_equal(tv$value,c(0,.25,.325,.325,.75,.75,.425,.425,.9,.9),"BASELINE_TERMINAL_VALUE")
  o_equal(tv$employment,c(0,0,rep(1,8)),"BASELINE_TERMINAL_EMPLOYMENT")
  bridge<-list();events<-list();templates<-list()
  kk<-o_key(k,c("world","t","state","action"))
  for(pi in 1:2){
    pair<-cfg$world_pairs[pi,]
    for(t in seq_len(pair$max_horizon))for(si in 1:10)for(ai in if(si<=2)1:6 else 7){
      s<-OS[si];act<-OA[ai]
      rows<-k[match(paste(c(pair$left,pair$right),t,s,act,sep="|"),kk),]
      if(anyNA(rows$reward))o_fail("REFERENCE_BASELINE_LOOKUP")
      if(ai%in%3:6){
        prob<-as.matrix(rows[,c("none","rejected","early_exit","entry")])
        dest<-c(si,si,si,3+2*(si-1)+as.integer(ai==6))
        obs<-c("none","rejected","early_exit","entry")
        rv<-rep(.12-c(.025,.065,.075,.025)[ai-2],4)
        if(ai==6)rv[2:3]<-rv[2:3]-.15
        upfront<-1+c(1,2,2,1)[ai-2];delta<-rep(-upfront,4)
        if(ai==6)delta[2:3]<-delta[2:3]-1
      } else {
        prob<-as.matrix(rows[,OS[1:10]]);dest<-1:10;obs<-paste0("next_",OS[1:10])
        rv<-rep(if(ai==1).12 else if(ai==2)0 else if(si<=6)c(.65,.65,1,1)[si-2] else c(.85,.85,1.3,1.3)[si-6],10)
        upfront<-if(ai==1)1 else if(ai==2)3 else 0
        delta<-rep(if(ai==7)c(3,3,5,5,4,4,7,7)[si-2] else -upfront,10)
      }
      for(w in 1:2){
        rebuilt<-numeric(10)
        for(j in seq_along(dest))rebuilt[dest[j]]<-rebuilt[dest[j]]+prob[w,j]
        re<-max(abs(rebuilt-as.numeric(rows[w,OS[1:10]])))
        rr<-abs(sum(prob[w,]*rv)-rows$reward[w])
        if(max(re,rr)>1e-9||abs(sum(prob[w,])-1)>1e-10)o_fail("REFERENCE_BRIDGE")
        bridge[[length(bridge)+1]]<-data.frame(pair=pair$pair,world=rows$world[w],t=t,state=s,action=act,transition_error=re,reward_error=rr)
      }
      take<-colSums(prob)>0
      events[[length(events)+1]]<-data.frame(pair=pair$pair,t=t,state=s,action=act,observation=obs[take],to=OS[dest[take]],
        p_left=prob[1,take],p_right=prob[2,take],reward=rv[take],upfront=upfront,cash_delta=delta[take])
      templates[[paste(pair$pair,t,si,ai,sep="|")]]<-list(dest=dest[take],p=prob[,take,drop=FALSE],reward=rv[take],upfront=upfront,delta=delta[take])
    }
  }
  et<-o_bind(events)
  po<-et[c("pair","t","state","action","observation","p_left","p_right")]
  po$mixture<-(po$p_left+po$p_right)/2;po$posterior_left<-po$p_left/(po$p_left+po$p_right)
  list(events=et,bridge=o_bind(bridge),posterior=po,templates=templates)
}
# Layered graph: independent explicit BFS, each child interned before any
# objective values are calculated. Terminal graph collapses p (irrelevant to payoff).
o_graph<-function(templates,pair,H,p0,mode){
  # Use an indexed environment to store nodes per layer and conserve insertion time.
  make_layer<-function(){e<-new.env(hash=TRUE,parent=emptyenv());e$map<-new.env(hash=TRUE,parent=emptyenv());e$n<-0L;e$store<-new.env(hash=TRUE,parent=emptyenv());e}
  layers<-lapply(1:(H+1),function(t)make_layer())
  intern<-function(layer,s,cash,p,last=FALSE){
    id<-if(last)paste(s,cash,sep="|") else paste(s,cash,sprintf("%.17g",p),sep="|")
    ix<-get0(id,layer$map,inherits=FALSE)
    if(!is.null(ix))return(ix)
    layer$n<-layer$n+1L;ix<-layer$n
    assign(id,ix,layer$map);assign(as.character(ix),c(s,cash,p),layer$store);ix
  }
  roots<-matrix(0L,3,2)
  for(b in 1:3)for(i in 1:2)roots[b,i]<-intern(layers[[1]],i,c(4,8,12)[b],p0)
  nodecount<-edgecount<-0
  transitions<-vector("list",H)
  for(t in 1:H){
    layer<-layers[[t]];nextlayer<-layers[[t+1]]
    nodecount<-nodecount+layer$n;edges<-vector("list",layer$n)
    for(i in seq_len(layer$n)){
      v<-get(as.character(i),layer$store,inherits=FALSE);s<-v[1];cash<-v[2];p<-v[3]
      aa<-if(s==11)9 else if(s>2)7 else 1:6
      if(s<=2){
        affordable<-c(1,3,2,3,3,2)<=cash;aa<-aa[affordable];if(!length(aa))aa<-8
      }
      ee<-list()
      for(a in aa){
        if(a>=8){
          z<-list(dest=11,p=matrix(1,2,1),reward=if(a==8)-1 else -.2,delta=-cash)
        } else z<-templates[[paste(pair,t,s,a,sep="|")]]
        for(j in seq_along(z$dest)){
          pl<-z$p[1,j];pr<-z$p[2,j];m<-p*pl+(1-p)*pr
          if(m<=0)next
          nextp<-p
          if(mode=="adaptive"&&p>0&&p<1&&pl!=pr)nextp<-if(pl==0)0 else if(pr==0)1 else min(1,max(0,p*pl/m))
          nexts<-z$dest[j];nextcash<-cash+z$delta[j];r<-z$reward[j]
          if(nextcash<0){nexts<-11;nextcash<-0;r<-r-1}
          child<-intern(nextlayer,nexts,nextcash,nextp,t==H)
          ee[[length(ee)+1]]<-c(a,child,m,pl,pr,.96^(t-1)*r,as.numeric(a==2),as.numeric(a%in%3:6),as.numeric(a==6))
        }
      }
      edges[[i]]<-do.call(rbind,ee);edgecount<-edgecount+nrow(edges[[i]])
    }
    transitions[[t]]<-edges
  }
  # Store compact state numbers by layer for fixed rule selection, and terminal cash.
  states<-lapply(layers,function(l)as.integer(vapply(seq_len(l$n),function(i)get(as.character(i),l$store,inherits=FALSE)[1],numeric(1))))
  last<-layers[[H+1]]
  cash<-vapply(seq_len(last$n),function(i)get(as.character(i),last$store,inherits=FALSE)[2],numeric(1))
  list(transitions=transitions,states=states,cash=cash,roots=roots,nodes=nodecount,edges=edgecount)
}
# Bottom-up matrix Bellman evaluation. All 32 policies share the graph.
# Branch values are accumulated using matrix products across event probabilities;
# the policy objective is chosen from the planner's value and the fixed-world
# conditional metrics are carried along without reoptimizing in either world.
o_solve<-function(g,H,p,pol){
  n<-nrow(pol);W<-rbind(pol$wU,pol$wE,-pol$wX)
  nT<-length(g$cash);terminal<-matrix(0,8,nT)
  s<-g$states[[H+1]]
  terminal[1,]<-.96^H*c(0,.25,.325,.325,.75,.75,.425,.425,.9,.9,0)[s]
  terminal[2,]<-as.numeric(s>=3&s<=10);terminal[3,]<-as.numeric(s==11)
  terminal[7,]<-g$cash;terminal[8,]<-c(0,1,0,0,1,1,0,0,1,1,0)[s]
  # Future arrays metric x policy x child x evaluation measure (planner,left,right)
  # Terminal identical across policies and measures. Retain the compact terminal
  # table and expand only a single node's branches at the first backward step.
  future<-NULL;root_actions<-NULL
  for(t in H:1){
    E<-g$transitions[[t]];ns<-length(E)
    now<-array(0,c(8,n,3,ns));chosen<-matrix(0L,n,ns)
    for(i in seq_len(ns)){
      z<-E[[i]];aa<-unique(z[,1]);k<-g$states[[t]][i]
      # Fixed preferred action or wait fallback.
      pref<-match(pol$rule,OA)
      pref[pol$rule=="learn_until_V"]<-if(k==1)2 else 5
      if(k>=3&&k<=10)pref[pol$rule!="opt"]<-7
      if(k==11)pref[pol$rule!="opt"]<-9
      pref[!is.na(pref)&!pref%in%aa]<-if(1%in%aa)1 else aa[1]
      opt<-rep(-Inf,n)
      for(a in aa){
        ix<-which(z[,1]==a);e<-z[ix,,drop=FALSE];value<-array(0,c(8,n,3))
        for(q in seq_len(nrow(e))){
          child<-as.integer(e[q,2]);r<-c(e[q,6],0,0,e[q,7:9],0,0)
          if(t==H){
            # same terminal vector for every measure; contribution is a rank-one vector.
            v<-terminal[,child]+r
            for(m in 1:3)if(e[q,m+2]>0)value[,,m]<-value[,,m]+e[q,m+2]*v
          } else {
            for(m in 1:3)if(e[q,m+2]>0)value[,,m]<-value[,,m]+e[q,m+2]*(future[,,m,child]+r)
          }
        }
        score<-colSums(W*value[1:3,,1])
        allowed<-(pol$rule=="opt"&(pol$set=="all"|a!=6))|(pol$rule!="opt"&!is.na(pref)&pref==a)
        select<-allowed&score>opt+1e-12
        if(any(select)){
          opt[select]<-score[select];now[,select,,i]<-value[,select,,drop=FALSE];chosen[select,i]<-a
        }
      }
      if(any(!is.finite(opt))||any(chosen[,i]==0))o_fail("REFERENCE_ACTION")
    }
    future<-now
    if(t==1)root_actions<-chosen
  }
  list(values=future,actions=root_actions)
}
o_clean<-function(x){
  for(i in c(2,3,8)){
    if(any(x[i,]< -1e-10|x[i,]>1+1e-10))o_fail("REFERENCE_METRIC")
    x[i,]<-pmin(1,pmax(0,x[i,]))
  }
  rownames(x)<-OM;x
}
o_derive<-function(e,cfg){
  info<-sets<-front<-mandates<-list()
  for(pair in cfg$world_pairs$pair)for(H in cfg$horizon$H[cfg$horizon$H<=cfg$world_pairs$max_horizon[cfg$world_pairs$pair==pair]])for(cash in cfg$runway$cash)for(initial in OS[1:2]){
    z<-e[e$pair==pair&e$H==H&e$cash==cash&e$initial==initial,]
    for(p in cfg$prior$prior_left){
      q<-z[z$prior_left==p,]
      if(p>0&&p<1){
        s<-q[q$mode=="adaptive"&q$rule=="opt",];f<-q[q$mode=="frozen"&q$rule=="opt",]
        l<-z[z$prior_left==1&z$rule=="opt",];r<-z[z$prior_left==0&z$rule=="opt",]
        f<-f[match(s$policy,f$policy),];l<-l[match(s$policy,l$policy),];r<-r[match(s$policy,r$policy),]
        perfect<-p*l$score+(1-p)*r$score
        if(any(perfect<s$score-1e-9)||any(s$score<f$score-1e-9))o_fail("REFERENCE_INFORMATION_BOUND")
        info[[length(info)+1]]<-data.frame(pair=pair,H=H,cash=cash,initial=initial,prior_left=p,policy=s$policy,weight=s$weight,set=s$set,
          adaptive=s$score,frozen=f$score,perfect=perfect,learning_gain=pmax(0,s$score-f$score),perfect_info_gap=pmax(0,perfect-s$score))
        a<-s[s$set=="all",];v<-s[s$set=="truthful",];v<-v[match(a$weight,v$weight),]
        sets[[length(sets)+1]]<-data.frame(pair=pair,H=H,cash=cash,initial=initial,prior_left=p,weight=a$weight,
          unrestricted=a$score,truthful=v$score,gap=pmax(0,a$score-v$score),unrestricted_action=a$action,truthful_action=v$action,
          unrestricted_inaccurate=a$inaccurate)
      }
      for(menu in c("all","truthful")){
        q0<-if(menu=="all")q else q[q$set=="truthful",]
        for(j in seq_len(nrow(cfg$mandates))){
          m<-cfg$mandates[j,]
          feasible<-q0[q0$employment+1e-10>=m$min_employment&q0$distress-1e-10<=m$max_distress,]
          if(nrow(feasible)){
            best<-max(feasible$utility);tie<-feasible[abs(feasible$utility-best)<=1e-12,]
            # Deterministic order: adaptive then frozen, canonical policy grid order.
            r<-tie[1,];value<-data.frame(status="FEASIBLE_MENU",n_feasible=nrow(feasible),mode=r$mode,policy=r$policy,action=r$action,
              utility=r$utility,employment=r$employment,distress=r$distress,ties=paste(paste(tie$mode,tie$policy,sep=":"),collapse=";"))
          } else value<-data.frame(status="NO_MENU_POLICY",n_feasible=0L,mode=NA_character_,policy=NA_character_,action=NA_character_,
            utility=NA_real_,employment=NA_real_,distress=NA_real_,ties=NA_character_)
          mandates[[length(mandates)+1]]<-cbind(data.frame(pair=pair,H=H,cash=cash,initial=initial,prior_left=p,menu=menu),m,value)
        }
        for(i in seq_len(nrow(q0))){
          # Direct pairwise comparison with numerical tolerance.
          du<-q0$utility-q0$utility[i];de<-q0$employment-q0$employment[i];dx<-q0$distress[i]-q0$distress
          if(any(du>=-1e-10&de>=-1e-10&dx>=-1e-10&(du>1e-10|de>1e-10|dx>1e-10)))next
          front[[length(front)+1]]<-data.frame(pair=pair,H=H,cash=cash,initial=initial,prior_left=p,menu=menu,policy=q0$policy[i],
            mode=q0$mode[i],action=q0$action[i],utility=q0$utility[i],employment=q0$employment[i],distress=q0$distress[i],
            equivalent=sum(abs(du)<=1e-10&abs(de)<=1e-10&abs(dx)<=1e-10))
        }
      }
    }
  }
  list(information=o_bind(info),action_sets=o_bind(sets),frontier=o_bind(front),mandates=o_bind(mandates))
}
o_oracle<-function(conf="config",base="baseline"){
  cfg<-o_config(conf);ev<-o_event_reference(base,cfg);pol<-o_policies(cfg);n<-nrow(pol)
  eval<-stats<-list();W<-rbind(pol$wU,pol$wE,-pol$wX)
  for(pair in cfg$world_pairs$pair)for(H in cfg$horizon$H[cfg$horizon$H<=cfg$world_pairs$max_horizon[cfg$world_pairs$pair==pair]])for(p in cfg$prior$prior_left){
    for(mode in if(p%in%c(0,1))"adaptive" else c("adaptive","frozen")){
      g<-o_graph(ev$templates,pair,H,p,mode);sol<-o_solve(g,H,p,pol)
      for(b in 1:3)for(i in 1:2){
        root<-g$roots[b,i];f<-o_clean(sol$values[,,1,root]);l<-o_clean(sol$values[,,2,root]);r<-o_clean(sol$values[,,3,root])
        # Do not validate unsupported conditional expectations as probabilities:
        # they may be partial because impossible mixed branches were skipped;
        # report them as NA. For supported worlds a full distribution is evaluated.
        actual<-o_clean(p*l+(1-p)*r);L<-if(p>0)t(l[1:3,,drop=FALSE]) else matrix(NA_real_,n,3)
        R<-if(p<1)t(r[1:3,,drop=FALSE]) else matrix(NA_real_,n,3)
        if(mode=="adaptive"&&max(abs(actual-f))>1e-8)o_fail("REFERENCE_MIXTURE")
        row<-cbind(data.frame(pair=pair,H=H,prior_left=p,cash=cfg$runway$cash[b],initial=OS[i],mode=mode),pol,
          data.frame(action=OA[sol$actions[,root]],score=colSums(W*actual[1:3,,drop=FALSE]),planning_score=colSums(W*f[1:3,,drop=FALSE]),
            as.data.frame(t(actual)),as.data.frame(L),as.data.frame(R),check.names=FALSE))
        names(row)[(ncol(row)-5):ncol(row)]<-c("left_utility","left_employment","left_distress","right_utility","right_employment","right_distress")
        eval[[length(eval)+1]]<-row
      }
      stats[[length(stats)+1]]<-data.frame(pair=pair,H=H,prior_left=p,mode=mode,nodes=g$nodes,edges=g$edges)
      rm(g,sol);invisible(gc(FALSE))
      cat("reference",pair,H,p,mode,"\n");flush.console()
    }
  }
  e<-o_bind(eval);derived<-o_derive(e,cfg)
  c(list(bridge=ev$bridge,events=ev$events,posterior=ev$posterior,evaluation=e),derived,list(graph=o_bind(stats)))
}
o_keys<-list(bridge=c("pair","world","t","state","action"),events=c("pair","t","state","action","observation"),posterior=c("pair","t","state","action","observation"),
  evaluation=c("pair","H","prior_left","cash","initial","mode","policy"),information=c("pair","H","cash","initial","prior_left","policy"),
  action_sets=c("pair","H","cash","initial","prior_left","weight"),frontier=c("pair","H","cash","initial","prior_left","menu","policy","mode"),
  mandates=c("pair","H","cash","initial","prior_left","menu","mandate"),graph=c("pair","H","prior_left","mode"))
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
