# Independent forward-prefix queue and normalized history tree (M16 reference).
# Production's SCC algorithm is not imported: verify a partition certificate
# by strong connectivity, condensation acyclicity, and exact sink labels.
source("baseline/m16/tests/reference16.R")
F17_REF<-c(FB_REF,"closure");T17_REF<-1e-8
ref_design17<-function(){
 X<-ref_design16();D<-readt("config","equilibrium-contexts");E<-readt("config","equilibrium")
 compare(D,X$D,"context_id","M17 design");check(identical(E$protocol,F17_REF)&&identical(E$trigger,c("never",rep("first_vacancy_change",3)))&&identical(E$revision,c("none","one_ordered_sweep","one_ordered_sweep","reachable_sink_selector_panel")),"M17_REF_PROTOCOL");F<-readt("config","selectors");check(identical(F$selector,c("least","greatest","cycle_middle"))&&identical(F$rule,c("least_state","greatest_state","lower_median_cyclic_if_available_else_all")),"M17_REF_SELECTORS");X
}
ref_universe17<-function(s,d){
 comps<-function(n){a<-expand.grid(rep(list(0:n),4));a<-a[rowSums(a)==n,];as.matrix(a[do.call(order,a),])}
 a<-comps(s$low-1);b<-comps(s$high)
 ix<-expand.grid(h=seq_len(nrow(b)),l=seq_len(nrow(a)));N<-cbind(a[ix$l,],b[ix$h,]);colnames(N)<-C
 p<-nrow(N);n<-rbind();lookup<-setNames(seq_len(p),apply(N,1,paste,collapse=","))
 # For each source category, gather destination profile for all occupied counts.
 links<-list()
 for(a in seq_len(8))for(b in setdiff(which(substr(C,1,1)==substr(C[a],1,1)),a)){
  i<-which(N[,a]>0);M<-N[i,,drop=FALSE];M[,a]<-M[,a]-1L;M[,b]<-M[,b]+1L
  j<-unname(lookup[apply(M,1,paste,collapse=",")]);check(!anyNA(j),"M17_REF_NEIGHBOR")
  links[[length(links)+1]]<-data.frame(src=i,dst=j,from=a,to=b)
 };list(n=N,p=p,lookup=lookup,links=bnd(links))
}
ref_market17<-function(d,w,p,ss,pool){
 tech<-d$worlds[d$worlds$world==w$source_world,];pp<-d$payoff;g<-d$regimes
 terms<-lapply(seq_len(nrow(g)),function(k){
  t<-ref_t11(d,tech,g[k,]);raw<-t$pass;t$pass<-p$pass_scale*raw;t$flag<-t$flag+(raw-t$pass)/4
  for(a in which(act=="inaccurate")){
   e<-which(typ==typ[a]&act=="evidence");t$retain[a]<-t$retain[e]+w$source_lambda*(t$retain[a]-t$retain[e])
  }
  t$effort[act=="evidence"]<-d$slices$cost[1];t$cost<-g$eval_cost[k]
  if(tech$strict_cheap==1&&g$technology[k]=="strict")t$cost<-g$eval_cost[match("light",g$technology)]
  t
 });qs<-lapply(terms,pool);mem<-new.env(parent=emptyenv())
 function(n,k,J){
  ky<-paste(c(J,k,n),collapse=",");hit<-get0(ky,mem,inherits=FALSE);if(!is.null(hit))return(hit)
  t<-terms[[k]];s<-ss;s$vacancies<-J;y<-ref_queue11(n,s,t,pp,qs[[k]])
  H<-y$H;R<-H*t$retain;F<-y$F;exit<-H-R;xx<-n[-c(1,5)]
  u<-rep(NA_real_,8);u[c(1,5)]<-0
  uu<-pp$wage*(H+pp$discount*R)-pp$discount*pp$worker_separation*exit-pp$worker_flag*F-xx*t$effort
  idx<-match(A,C);u[idx[xx>0]]<-uu[xx>0]/xx[xx>0]
  firm<-sum((t$productivity-pp$wage)*(H+pp$discount*R)-pp$discount*pp$firm_separation*exit-F*ifelse(act=="inaccurate",pp$firm_true_flag,pp$firm_false_flag))-pp$intake_cost*y$intake-t$cost*sum(y$S)
  hit<-list(u=u,firm=firm,y=y);assign(ky,hit,mem);hit
 }
}
ref_bfs17<-function(adj,start,allowed=seq_along(adj)){
 seen<-logical(length(adj));permit<-logical(length(adj));permit[allowed]<-TRUE;seen[start]<-TRUE;front<-start
 while(length(front)){
  z<-unique(unlist(adj[front],use.names=FALSE));front<-z[permit[z]&!seen[z]];seen[front]<-TRUE
 };which(seen)
}
audit_scc17<-function(states,edges){
 n<-nrow(states);states<-states[order(states$state),];check(identical(as.integer(states$state),seq_len(n))&&all(states$component%in%seq_len(n)),"M17_REF_COMPONENT_DOMAIN")
 # Exact state partition: leader minimum, size and membership for every row.
 parts<-split(seq_len(n),states$component);leaders<-as.integer(names(parts))
 check(all(vapply(parts,min,1L)==leaders)&&all(states$size==lengths(parts)[match(states$component,leaders)]),"M17_REF_COMPONENT_PARTITION")
 adj<-split(edges$dst,factor(edges$src,levels=seq_len(n)));back<-split(edges$src,factor(edges$dst,levels=seq_len(n)))
 for(a in parts[lengths(parts)>1]){
  check(setequal(ref_bfs17(adj,a[1],a),a)&&setequal(ref_bfs17(back,a[1],a),a),"M17_REF_STRONG_CONNECTIVITY")
 }
 # Condensation must be acyclic; Kahn topological pass independently proves
 # that a claimed component cannot be a proper subset of a larger SCC.
 i<-match(states$component[edges$src],leaders);j<-match(states$component[edges$dst],leaders);x<-unique(data.frame(i=i[i!=j],j=j[i!=j]))
 deg<-tabulate(x$j,nbins=length(leaders));nexts<-split(x$j,factor(x$i,levels=seq_along(leaders)));front<-which(deg==0);count<-0L
 while(length(front)){
  count<-count+length(front);q<-unlist(nexts[front],use.names=FALSE);if(!length(q))break
  sub<-tabulate(q,nbins=length(leaders));deg<-deg-sub;front<-which(sub>0&deg==0)
 }
 check(count==length(leaders),"M17_REF_CONDENSATION_CYCLE")
 check(all(states$sink==(!states$component%in%leaders[x$i])),"M17_REF_SINK_LABEL")
 check(all(states$pure==(!states$state%in%edges$src))&&all(!states$pure|states$sink&states$size==1),"M17_REF_PURE_LABEL")
 list(states=states,adj=adj,cache=new.env(parent=emptyenv()))
}
ref_graph17<-function(d,U,pay,J,V,E){
 p<-U$p;ng<-nrow(d$regimes);N<-p*ng;M<-matrix(NA_real_,N,8);f<-numeric(N)
 for(k in seq_len(N)){
  g<-(k-1L)%/%p+1L;i<-(k-1L)%%p+1L;x<-pay(U$n[i,],g,J);M[k,]<-x$u;f[k]<-x$firm
 }
 # Compare all gain candidates against the category-specific maximum, including
 # counterfactual destination profile. Independently evaluate firm gains.
 links<-U$links;all<-bnd(lapply(seq_len(ng),function(g){x<-links;x$src<-x$src+(g-1L)*p;x$dst<-x$dst+(g-1L)*p;x}))
 all$gain<-M[cbind(all$dst,all$to)]-M[cbind(all$src,all$from)]
 mx<-tapply(all$gain,paste(all$src,all$from),max);best<-unname(mx[paste(all$src,all$from)])
 w<-all[all$gain>T17_REF&all$gain>=best-T17_REF,];w$actor<-"worker"
 r<-tapply(all$gain,all$src,max);wr<-numeric(N);wr[as.integer(names(r))]<-pmax(0,r)
 ff<-expand.grid(k=seq_len(ng),src=seq_len(N));ff$dst<-(ff$src-1L)%%p+1L+(ff$k-1L)*p;ff$gain<-f[ff$dst]-f[ff$src];r<-tapply(ff$gain,ff$src,max);fr<-numeric(N);fr[as.integer(names(r))]<-r
 v<-ff[ff$gain>T17_REF&ff$gain>=fr[ff$src]-T17_REF,];v<-data.frame(src=v$src,dst=v$dst,from=rep(0L,nrow(v)),to=rep(0L,nrow(v)),gain=v$gain,actor=rep("firm",nrow(v)))
 e<-rbind(w,v);pure<-wr<=T17_REF&fr<=T17_REF
 states<-data.frame(state=seq_len(N),regime=rep(d$regimes$regime,each=p),U$n[rep(seq_len(p),ng),,drop=FALSE],worker_residual=wr,firm_residual=fr,pure=pure)
 compare(V[names(states)],states,"state","M17 independently enumerated stage states")
 compare(E[names(e)],e,c("src","dst","actor","from","to"),"M17 independently enumerated best-response edges")
 audit_scc17(V,E)
}
ref_bank17<-function(d,B,P,paths,scenarios,T){
 old<-ref_bank16(d,B,P,paths,scenarios);W<-K<-S<-L<-GG<-RS<-LC<-MK<-PS<-list();pool<-ref_bpool(max(d$sc$vacancies))
 groupedV<-split(T$stage_states,T$stage_states$graph_id);groupedE<-split(T$stage_edges,T$stage_edges$graph_id);used<-character()
 for(sc in scenarios){
  ss<-d$sc[d$sc$scenario==sc,];a<-B$base$worlds[B$base$worlds$scenario==sc,];U<-ref_universe17(ss,d);graphs<-new.env(parent=emptyenv());markets<-new.env(parent=emptyenv())
  levels<-sort(unique(old$demand$vacancies[old$demand$scenario==sc]))
  for(i in seq_len(nrow(a)))for(j in seq_len(nrow(P))){
   w<-a[i,];p<-P[j,];base<-paste(p$parameter_id,w$environment,sep=":");prim<-paste(sc,w$source_world,w$source_lambda,p$pass_scale,sep=":")
   m<-get0(prim,markets,inherits=FALSE);if(is.null(m)){m<-ref_market17(d,w,p,ss,pool);assign(prim,m,markets)}
   for(J in levels){
    gid<-paste(prim,J,sep=":")
    if(is.null(get0(gid,graphs,inherits=FALSE))){
     check(gid%in%names(groupedV)&&gid%in%names(groupedE),"M17_REF_GRAPH_DOMAIN")
     G<-ref_graph17(d,U,m,J,groupedV[[gid]],groupedE[[gid]]);assign(gid,G,graphs);v<-G$states;used<-c(used,gid)
     GG[[length(GG)+1]]<-data.frame(graph_id=gid,scenario=sc,source_world=w$source_world,source_lambda=w$source_lambda,pass_scale=p$pass_scale,vacancies=J,states=nrow(v),edges=nrow(groupedE[[gid]]),pure=sum(v$pure),components=length(unique(v$component)),cyclic_components=length(unique(v$component[v$size>1])),sink_components=length(unique(v$component[v$sink])),cyclic_sinks=length(unique(v$component[v$sink&v$size>1])))
    }
   }
   n<-as.integer(w[paste0("r_",C)]);initial<-unname(U$lookup[paste(n,collapse=",")])+(match(w$source_regime,d$regimes$regime)-1L)*U$p
   for(path in paths$path_id){
    Js<-old$demand$vacancies[old$demand$scenario==sc&old$demand$path_id==path];prev<-data.frame(state=initial,ways=1);sel<-matrix(initial,3,5)
    for(t in 1:4){
     active<-any(Js[seq_len(t)]!=Js[1]);gid<-paste(prim,Js[t],sep=":");G<-get(gid,graphs);v<-G$states;steps<-list();choices<-list()
     for(r in seq_len(nrow(prev))){
      st<-prev$state[r];hit<-get0(as.character(st),G$cache,inherits=FALSE)
      if(active){
       if(is.null(hit)){ix<-ref_bfs17(G$adj,st);y<-v[ix,];hit<-list(ends=y$state[y$sink],reachable=nrow(y),pure=sum(y$pure),sink_components=length(unique(y$component[y$sink])),cycle_states=sum(y$size>1),cyclic_sinks=sum(y$sink&y$size>1));assign(as.character(st),hit,G$cache)}
      }else hit<-list(ends=st,reachable=1L,pure=as.integer(v$pure[st]),sink_components=NA_integer_,cycle_states=NA_integer_,cyclic_sinks=NA_integer_)
      check(length(hit$ends)>0,"M17_REF_NO_ENDPOINT")
      L[[length(L)+1]]<-data.frame(scenario=sc,base_environment=base,path_id=path,t=t,graph_id=gid,start=st,activated=active,prefix_count=prev$ways[r],reachable=hit$reachable,pure_reachable=hit$pure,sink_components=hit$sink_components,cycle_states=hit$cycle_states,cyclic_sink_states=hit$cyclic_sinks,endpoints=length(hit$ends))
      steps[[length(steps)+1]]<-data.frame(state=hit$ends,ways=prev$ways[r]);choices[[as.character(st)]]<-hit$ends
      if(active){key<-paste(gid,st,sep="|");if(is.null(RS[[key]]))RS[[key]]<-data.frame(graph_id=gid,start=st,end=hit$ends)}
     }
     # Independent prefix arithmetic: group the edge-extension rows by state.
     prev<-aggregate(ways~state,bnd(steps),sum);prev<-prev[order(prev$state),];ix<-prev$state
     check(all(prev$ways==floor(prev$ways)&prev$ways<2^53)&&sum(prev$ways)<2^53,"M17_REF_PREFIXES")
     LC[[length(LC)+1]]<-data.frame(scenario=sc,base_environment=base,path_id=path,t=t,graph_id=gid,activated=active,states=nrow(prev),prefixes=sum(prev$ways),pure_states=sum(v$pure[ix]),cyclic_states=sum(v$size[ix]>1&v$sink[ix]))
     for(r in seq_len(nrow(prev))){
      st<-prev$state[r];z<-v[st,];n<-as.numeric(z[C]);k<-match(z$regime,d$regimes$regime)
      for(u in which(C%in%c("L_basic","L_evidence","H_basic","H_evidence"))){
       nn<-n;nn[u]<-nn[u]+1;ans<-m(nn,k,Js[t])$y;a1<-match(C[u],A);h<-ans$H[a1]/nn[u];fl<-ans$F[a1]/nn[u]
       rr<-d$retention$retention[match(C[u],paste(d$retention$type,d$retention$action,sep="_"))]
       MK[[length(MK)+1]]<-data.frame(scenario=sc,base_environment=base,path_id=path,t=t,graph_id=gid,state=st,prefix_count=prev$ways[r],skill=substr(C[u],1,1),action=act[a1],hire=h,flag=fl,reject=1-h-fl,retain=rr,screen=ans$S[a1]/nn[u],slots=ans$slots,applications=ans$applications,intake=ans$intake)
      }
     }
     for(r in 1:3){
      ends<-sort(choices[[as.character(sel[r,t])]]);check(length(ends)>0,"M17_REF_SELECTOR")
      if(r==3&&any(v$size[ends]>1))ends<-ends[v$size[ends]>1]
      sel[r,t+1]<-ends[if(r==1)1L else if(r==2)length(ends)else ceiling(length(ends)/2)]
     }
    }
    for(r in 1:3)PS[[length(PS)+1]]<-data.frame(scenario=sc,base_environment=base,path_id=path,selector=c("least","greatest","cycle_middle")[r],environment=paste("closure",path,base,paste(sel[r,2:5],collapse="."),sep=":"))
    sequences<-unique(sel)
    ww<-old$worlds[old$worlds$scenario==sc&old$worlds$base_environment==base&old$worlds$path_id==path&old$worlds$feedback_id=="frozen",]
    for(r in seq_len(nrow(sequences))){
     seq<-sequences[r,2:5];env<-paste("closure",path,base,paste(seq,collapse="."),sep=":");ww$environment<-env;ww$feedback_id<-"closure";W[[length(W)+1]]<-ww
     for(t in 1:4){
      gid<-paste(prim,Js[t],sep=":");v<-get(gid,graphs)$states;z<-v[seq[t],];active<-any(Js[seq_len(t)]!=Js[1])
      S[[length(S)+1]]<-data.frame(scenario=sc,environment=env,t=t,path_id=path,base_environment=base,graph_id=gid,vacancies=Js[t],activated=active,start=sequences[r,t],end=seq[t],pure=z$pure,component=z$component,size=z$size,sink=z$sink)
      n<-as.numeric(z[C]);k<-match(z$regime,d$regimes$regime)
      for(u in which(C%in%c("L_basic","L_evidence","H_basic","H_evidence"))){
       nn<-n;nn[u]<-nn[u]+1;ans<-m(nn,k,Js[t])$y;a1<-match(C[u],A);h<-ans$H[a1]/nn[u];fl<-ans$F[a1]/nn[u]
       rr<-d$retention$retention[match(C[u],paste(d$retention$type,d$retention$action,sep="_"))]
       K[[length(K)+1]]<-data.frame(scenario=sc,environment=env,t=t,vacancies=Js[t],skill=substr(C[u],1,1),action=act[a1],hire=h,flag=fl,reject=1-h-fl,retain=rr,screen=ans$S[a1]/nn[u],slots=ans$slots,applications=ans$applications,intake=ans$intake)
      }
     }
    }
   }
  }
  cat("reference stage bank",sc,"\n");flush.console();rm(graphs,markets);invisible(gc())
 }
 check(setequal(used,names(groupedV))&&setequal(used,names(groupedE)),"M17_REF_STAGE_GRAPH_COVERAGE")
 list(demand=old$demand,worlds=rbind(old$worlds,bnd(W)),kernels=rbind(old$kernels,bnd(K)),trace=old$trace,closure_trace=bnd(S),reach=unique(bnd(L)),reach_states=bnd(RS),layers=bnd(LC),marginal=bnd(MK),panel_selection=bnd(PS),stage_graphs=bnd(GG))
}
