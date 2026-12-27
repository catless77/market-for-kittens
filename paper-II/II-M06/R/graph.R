read_design<-function(conf="config",base="baseline"){
  rd<-function(f,n)read.csv(file.path(f,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
  c0<-rd(conf,"cases");p<-rd(conf,"priors");m<-rd(conf,"mandates")
  gate(identical(names(c0),c("case","pair","H","cash","initial"))&&identical(names(p),c("interval","p_lo","p_hi"))&&
    identical(names(m),c("mandate","min_employment","max_distress")),"M06_SCHEMA")
  gate(nrow(c0)>0&&!anyDuplicated(c0$case)&&all(grepl("^[A-Za-z0-9_]+$",c0$case))&&integers(c0$H)&&all(c0$H>=1&c0$H<=6)&&
    integers(c0$cash)&&all(c0$cash<=100)&&all(c0$initial%in%S)&&nrow(p)>0&&!anyDuplicated(p$interval)&&
    pv(p$p_lo)&&pv(p$p_hi)&&all(p$p_lo<=p$p_hi)&&nrow(m)>0&&!anyDuplicated(m$mandate)&&
    pv(m$min_employment)&&pv(m$max_distress),"M06_DESIGN")
  ev<-rd(base,"m05-events");menu<-rd(base,"m05-evaluation");tv<-rd(base,"m04-terminal")
  g<-rd(base,"m04-general");l<-rd(base,"m05-liquidity");pa<-rd(base,"m05-world-pairs");md<-rd(base,"m05-mandates")
  gate(!anyDuplicated(key(ev,c("pair","t","state","action","observation")))&&pv(ev$p_left)&&pv(ev$p_right)&&
    all(ev$p_left+ev$p_right>0)&&all(is.finite(ev$reward))&&integers(ev$upfront)&&all(is.finite(ev$cash_delta)&ev$cash_delta==trunc(ev$cash_delta))&&
    identical(tv$state,S[1:10])&&pv(tv$employment)&&all(is.finite(tv$value))&&pv(g$discount)&&
    all(c0$pair%in%pa$pair)&&all(c0$H<=pa$max_horizon[match(c0$pair,pa$pair)])&&
    min(c(ev$reward-l$distress_entry_loss,-l$distress_entry_loss,-l$distress_flow,0))*max(c0$H)+min(c(0,tv$value))>LOWER,
    "M06_BASELINE")
  z<-split(ev,key(ev,c("pair","t","state","action")))
  gate(all(vapply(z,function(r)abs(sum(r$p_left)-1)<1e-10&&abs(sum(r$p_right)-1)<1e-10&&length(unique(r$upfront))==1,logical(1))),"M06_EVENT_MASS")
  list(cases=c0,priors=p,mandates=m,ev=z,menu=menu,tv=tv,g=g,l=l,pa=pa,md=md)
}
# Build a finite reachable graph using the positive-support reference prior .5.
# For any actual prior, a belief node's likelihood ratio is the same. Terminal
# beliefs cannot be collapsed since conditional-world metrics need the ratio.
build_graph<-function(d,row,set){
  H<-row$H;pair<-row$pair
  nlist<-alist<-elist<-list();map<-new.env(hash=TRUE,parent=emptyenv())
  # Use an indexed environment rather than repeatedly copying a growing data.frame.
  ns<-new.env(hash=TRUE,parent=emptyenv());n<-0L
  intern<-function(t,s,c,p){
    kk<-paste(t,s,c,belief_key(p),sep="|");v<-get0(kk,map,inherits=FALSE)
    if(!is.null(v))return(v)
    n<<-n+1L;assign(kk,n,map);assign(as.character(n),list(t=t,state=s,cash=c,p=p),ns);n
  }
  root<-intern(1,row$initial,row$cash,.5);gamma<-d$g$discount
  k<-1L;aid<-0L
  while(k<=n){
    x<-get(as.character(k),ns,inherits=FALSE)
    nlist[[k]]<-c(x$t,match(x$state,S),x$cash,x$p)
    if(x$t<=H){
      if(x$state=="X")acts<-"distress"
      else if(startsWith(x$state,"E"))acts<-"work"
      else {
        cand<-if(set=="truthful")A[1:5] else A[1:6]
        ev0<-lapply(cand,function(a)d$ev[[paste(pair,x$t,x$state,a,sep="|")]])
        gate(all(vapply(ev0,function(z)!is.null(z),logical(1))),"M06_GRAPH_SOURCE")
        afford<-vapply(ev0,function(z)z$upfront[1]<=x$cash,logical(1))
        acts<-cand[afford];if(!length(acts))acts<-"default"
      }
      for(a in acts){
        aid<-aid+1L
        if(a%in%c("default","distress"))z<-data.frame(observation=a,to="X",p_left=1,p_right=1,
          reward=if(a=="default")-d$l$distress_entry_loss else -d$l$distress_flow,cash_delta=-x$cash)
        else z<-d$ev[[paste(pair,x$t,x$state,a,sep="|")]]
        gate(!is.null(z),"M06_EVENT_MISSING")
        ul<-ur<-0;edge_group<-vector("list",nrow(z));obs<-character(nrow(z));ne<-0L
        for(i in seq_len(nrow(z))){
          pl<-z$p_left[i];pr<-z$p_right[i];pp<-bayes(x$p,pl,pr)
          if(pp["prob"]==0)next
          nextcash<-x$cash+z$cash_delta[i];nexts<-z$to[i];r<-z$reward[i]
          if(nextcash<0){nextcash<-0;nexts<-"X";r<-r-d$l$distress_entry_loss}
          gate(integers(nextcash),"M06_CASH")
          target<-intern(x$t+1L,nexts,nextcash,unname(pp["posterior"]))
          # Reference node occupancy times conditional-world factors yields
          # actual fixed-world expected discounted event utility.
          reward<-gamma^(x$t-1)*r
          ul<-ul+2*x$p*pl*reward;ur<-ur+2*(1-x$p)*pr*reward
          ne<-ne+1L;obs[ne]<-z$observation[i];edge_group[[ne]]<-c(aid,target,unname(pp["prob"]),pl,pr,reward)
        }
        elist[[aid]]<-list(m=do.call(rbind,edge_group[seq_len(ne)]),obs=obs[seq_len(ne)])
        alist[[aid]]<-c(aid,k,x$t,match(a,A),ul,ur)
      }
    }
    k<-k+1L
  }
  n0<-do.call(rbind,nlist);a0<-do.call(rbind,alist);e0<-do.call(rbind,lapply(elist,function(z)z$m))
  nodes<-data.frame(node=seq_len(nrow(n0)),t=as.integer(n0[,1]),state=S[n0[,2]],cash=n0[,3],belief=vapply(n0[,4],belief_key,character(1)),p=n0[,4])
  actions<-data.frame(action_id=as.integer(a0[,1]),node=as.integer(a0[,2]),t=as.integer(a0[,3]),action=A[a0[,4]],UL=a0[,5],UR=a0[,6])
  edges<-data.frame(action_id=as.integer(e0[,1]),observation=unlist(lapply(elist,function(z)z$obs),use.names=FALSE),target=as.integer(e0[,2]),mix=e0[,3],pl=e0[,4],pr=e0[,5],reward=e0[,6])
  gate(identical(nodes$node,seq_len(nrow(nodes)))&&identical(actions$action_id,seq_len(nrow(actions)))&&
       all(abs(as.numeric(rowsum(edges$mix,edges$action_id,reorder=FALSE))-1)<1e-10),"M06_GRAPH_MASS")
  terminal<-nodes[nodes$t==H+1,]
  tv<-setNames(c(d$tv$value,0),S);emp<-startsWith(terminal$state,"E");dist<-terminal$state=="X"
  term<-cbind(UL=2*terminal$p*gamma^H*tv[terminal$state],UR=2*(1-terminal$p)*gamma^H*tv[terminal$state],
    EL=2*terminal$p*emp,ER=2*(1-terminal$p)*emp,XL=2*terminal$p*dist,XR=2*(1-terminal$p)*dist)
  # Cache per-period matrices and integer indices: scalar pricing is vectorized.
  layers<-lapply(1:H,function(t){
    ai<-which(actions$t==t);idx<-which(edges$action_id>=min(ai)&edges$action_id<=max(ai))
    list(ai=ai,ei=idx,group=match(edges$action_id[idx],ai),node=actions$node[ai],
      un=unique(actions$node[ai]),target=edges$target[idx],mix=edges$mix[idx])
  })
  list(nodes=nodes,actions=actions,edges=edges,terminal=terminal$node,term=term,layers=layers,root=root,H=H)
}
# Exact scalar DP for every pricing vector. Ties use first graph action in
# declared action order, with only numerical tie tolerance. No policy menu cap
# or belief discretization truncates the reachable supported action space.
price<-function(g,w,set="all"){
  gate(length(w)==6&&all(is.finite(w)),"M06_PRICE_DOMAIN")
  v<-numeric(nrow(g$nodes));v[g$terminal]<-as.numeric(g$term%*%w)
  choice<-integer(nrow(g$nodes))
  for(t in g$H:1){
    L<-g$layers[[t]];s<-g$actions$UL[L$ai]*w[1]+g$actions$UR[L$ai]*w[2]+
      as.numeric(rowsum(L$mix*v[L$target],L$group,reorder=FALSE))
    if(set=="truthful")s[g$actions$action[L$ai]=="inaccurate_search"]<- -Inf
    # groups are contiguous in graph insertion order.
    grp<-match(L$node,L$un)
    # First action at maximal score (within tiny tolerance); vectorized.
    mx<-as.numeric(tapply(s,grp,max))
    chosen<-which(s>=mx[grp]-1e-12)
    take<-chosen[!duplicated(grp[chosen])]
    gate(length(take)==length(L$un),"M06_PRICE_ACTION")
    v[L$un]<-s[take];choice[L$un]<-L$ai[take]
  }
  list(value=v[g$root],choice=choice)
}
# Fixed-world forward evaluation: actual world does not switch; no posterior
# re-optimization. Independently of reference belief occupancy coefficients,
# use the original conditional edge probabilities and branch rewards.
evaluate_policy<-function(g,choice){
  n<-nrow(g$nodes);L<-R<-numeric(n);L[g$root]<-1;R[g$root]<-1
  u<-c(0,0);visited<-integer()
  # Each action group contiguous. Lookup edges via per-period vector filtering.
  for(t in 1:g$H){
    layer<-g$layers[[t]];nodes<-layer$un
    take<-nodes[L[nodes]+R[nodes]>0];visited<-c(visited,take)
    ac<-choice[take];gate(all(ac>0)&&all(g$actions$node[ac]==take),"M06_POLICY_ACTION")
    idx<-layer$ei[g$edges$action_id[layer$ei]%in%ac]
    ed<-g$edges[idx,];origin<-g$actions$node[ed$action_id]
    pl<-L[origin]*ed$pl;pr<-R[origin]*ed$pr
    u<-u+c(sum(pl*ed$reward),sum(pr*ed$reward))
    q<-rowsum(cbind(pl,pr),ed$target,reorder=FALSE);dest<-as.integer(rownames(q))
    L[dest]<-q[,1];R[dest]<-q[,2]
  }
  term<-g$terminal;nt<-g$nodes[term,]
  # terminal coefficients contain factor 2p (or 2(1-p)); divide only where
  # support exists, and use zero where it does not (conditioned mass there zero).
  a<-ifelse(nt$p>0,g$term[,1]/(2*nt$p),0)
  b<-ifelse(nt$p<1,g$term[,2]/(2*(1-nt$p)),0)
  gate(close(sum(L[term]),1)&&close(sum(R[term]),1),"M06_WORLD_MASS")
  result<-setNames(c(u[1]+sum(L[term]*a),u[2]+sum(R[term]*b),
    sum(L[term]*startsWith(nt$state,"E")),sum(R[term]*startsWith(nt$state,"E")),
    sum(L[term]*(nt$state=="X")),sum(R[term]*(nt$state=="X"))),MET)
  gate(all(result[3:6]>=-1e-9&result[3:6]<=1+1e-9)&&result[3]+result[5]<=1+1e-9&&result[4]+result[6]<=1+1e-9,"M06_METRIC")
  list(metrics=result,visited=visited,root_action=g$actions$action[choice[g$root]])
}
