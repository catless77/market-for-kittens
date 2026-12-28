source("baseline/m16/R/design16.R")
F17<-c(FB16,"closure")
ETOL17<-1e-8
read17<-function(){
 X<-read16();D<-rd11("config","equilibrium-contexts");E<-rd11("config","equilibrium")
 gate9(identical(D,X$D)&&identical(E$protocol,F17)&&identical(E$trigger,c("never",rep("first_vacancy_change",3)))&&identical(E$revision,c("none","one_ordered_sweep","one_ordered_sweep","reachable_sink_selector_panel")),"M17_DESIGN");F<-rd11("config","selectors");gate9(identical(F$selector,c("least","greatest","cycle_middle"))&&identical(F$rule,c("least_state","greatest_state","lower_median_cyclic_if_available_else_all")),"M17_SELECTORS");X
}
# All count profiles for the background N-1; profile order is lexicographic
# within each type. Four regime blocks; state = profile + (regime-1)*P.
universe17<-function(sc,d){
 l<-comps9(sc$low-1);h<-comps9(sc$high)
 n<-cbind(l[rep(seq_len(nrow(l)),each=nrow(h)),,drop=FALSE],h[rep(seq_len(nrow(h)),times=nrow(l)),,drop=FALSE]);colnames(n)<-C11
 P<-nrow(n); nr<-nrow(d$g)
 map<-setNames(seq_len(P),apply(n,1,paste,collapse=":"));nbr<-list()
 for(a in 1:8)for(b in which(TYPE9==TYPE9[a]&seq_len(8)!=a)){
  i<-which(n[,a]>0);nn<-n[i,,drop=FALSE];nn[,a]<-nn[,a]-1;nn[,b]<-nn[,b]+1
  j<-unname(map[apply(nn,1,paste,collapse=":")]);gate9(!anyNA(j),"M17_NEIGHBOR")
  nbr[[length(nbr)+1L]]<-data.frame(src=i,dst=j,from=a,to=b)
 }
 list(n=n,P=P,nr=nr,map=map,nbr=bind9(nbr))
}
# Iterative two-pass SCC decomposition, canonicalized by least state id.
scc17<-function(N,e){
 adj<-split(e$dst,factor(e$src,levels=seq_len(N)));rev<-split(e$src,factor(e$dst,levels=seq_len(N)))
 seen<-rep(FALSE,N);finish<-integer(N);nf<-0L
 for(root in seq_len(N))if(!seen[root]){
  todo<-root;pos<-1L;seen[root]<-TRUE
  while(length(todo)){
   last<-length(todo);u<-todo[last];i<-pos[last]
   if(i<=length(adj[[u]])){v<-adj[[u]][i];pos[last]<-i+1L;if(!seen[v]){seen[v]<-TRUE;todo<-c(todo,v);pos<-c(pos,1L)}}
   else{nf<-nf+1L;finish[nf]<-u;length(todo)<-last-1L;length(pos)<-last-1L}
  }
 }
 comp<-integer(N)
 for(root in rev(finish))if(comp[root]==0L){
  q<-root;comp[root]<-root;i<-1L
  while(i<=length(q)){v<-rev[[q[i]]];v<-v[comp[v]==0L];if(length(v)){comp[v]<-root;q<-c(q,v)};i<-i+1L}
  comp[q]<-min(q)
 }
 size<-tabulate(comp,nbins=N)[comp];cross<-comp[e$src]!=comp[e$dst]
 sink<-!comp%in%comp[e$src[cross]]
 list(comp=comp,size=size,sink=sink,adj=adj)
}
# Direct batch evaluation of the same static M16 payoff equations. Reuse the
# exact recursive queue cache, avoid per-profile data.frame construction.
market17<-function(d,w,p,sc,Q){
 old<-market16(d,w,p,sc,Q);price<-d$p;g<-d$g
 terms<-lapply(seq_len(nrow(g)),function(i){
  t<-terms11(d,d$worlds[d$worlds$world==w$source_world,],g[i,]);lost<-(1-p$pass_scale)*t$pass;t$pass<-p$pass_scale*t$pass;t$flag<-t$flag+.25*lost
  rr<-t$retain;inc<-ACT11=="inaccurate";ev<-ACT11=="evidence";rr[inc]<-rr[ev]-w$source_lambda*(rr[ev]-rr[inc])
  prod<-d$t$productivity[match(TYPE11,d$t$type)]
  t$private_hire<-price$wage+price$discount*(rr*price$wage-(1-rr)*price$worker_separation)
  t$firm_hire<-prod-price$wage+price$discount*(rr*(prod-price$wage)-(1-rr)*price$firm_separation);t$effort[ev]<-d$slices$cost[1];t
 });qs<-lapply(terms,Q)
 batch<-function(n,J){
  X<-n[,ACTIVE9,drop=FALSE];P<-nrow(X);N<-P*nrow(g);pay<-matrix(0,N,8);firm<-numeric(N)
  for(i in seq_len(nrow(g))){
   t<-terms[[i]];intake<-as.vector(X%*%t$intake);B<-pmax(0,floor((sc$budget-price$intake_tokens*intake)/t$eval_tokens));q<-qs[[i]]
   Y<-if(J==0)matrix(0,P,12)else t(vapply(seq_len(P),function(u)q(X[u,],J,B[u]),numeric(12)))
   S<-Y[,1:6,drop=FALSE];H<-Y[,7:12,drop=FALSE];F<-sweep(S,2,t$flag,"*")
   gate9(all(S>=-1e-10&S<=X+1e-10)&&all(abs(H-sweep(S,2,t$pass,"*"))<1e-9)&&all(rowSums(H)<=J+1e-10)&&all(rowSums(S)<=B+1e-10),"M17_BATCH_QUEUE")
   V<-(sweep(H,2,t$private_hire,"*")-F*price$worker_flag)/pmax(X,1)-matrix(t$effort,P,6,byrow=TRUE);V[X==0]<-NA_real_
   ids<-seq_len(P)+(i-1L)*P;pay[ids,ACTIVE9]<-V;firm[ids]<-rowSums(sweep(H,2,t$firm_hire,"*")-sweep(F,2,t$flagcost,"*"))-price$intake_cost*intake-t$eval_cost*rowSums(S)
  };list(pay=pay,firm=firm)
 };list(batch=batch,kernel=old$kernel,stage=old$stage)
}
make_graph17<-function(d,U,m,J){
 P<-U$P;N<-P*U$nr;z<-m$batch(U$n,J);pay<-z$pay;firm<-z$firm
 E<-list();wr<-fr<-numeric(N)
 for(g in seq_len(U$nr)){
  v<-U$nbr;v$src<-v$src+(g-1L)*P;v$dst<-v$dst+(g-1L)*P
  v$gain<-pay[cbind(v$dst,v$to)]-pay[cbind(v$src,v$from)]
  # Every occupied category is a possible mover. Retain all of its strictly
  # profitable best responses (within tolerance) rather than one global winner.
  k<-paste(v$src,v$from);mx<-ave(v$gain,k,FUN=max);wmax<-tapply(v$gain,v$src,max);wr[as.integer(names(wmax))]<-pmax(0,wmax)
  v<-v[v$gain>ETOL17&v$gain>=mx-ETOL17,];v$actor<-"worker";E[[length(E)+1]]<-v
  ids<-seq_len(P)+(g-1L)*P
  ff<-sapply(seq_len(U$nr),function(k)firm[seq_len(P)+(k-1L)*P]-firm[ids]);best<-apply(ff,1,max);fr[ids]<-best
  ix<-which(ff>ETOL17&ff>=best-ETOL17,arr.ind=TRUE)
  if(nrow(ix))E[[length(E)+1]]<-data.frame(src=ids[ix[,1]],dst=ix[,1]+(ix[,2]-1L)*P,from=0L,to=0L,gain=ff[ix],actor="firm")
 }
 e<-bind9(E);e<-e[order(e$src,e$dst,e$actor,e$from,e$to),];rownames(e)<-NULL
 cc<-scc17(N,e);pure<-wr<=ETOL17&fr<=ETOL17
 gate9(identical(pure,!seq_len(N)%in%e$src)&&all(!pure|cc$sink&cc$size==1),"M17_PURE")
 states<-data.frame(state=seq_len(N),regime=rep(d$g$regime,each=P),U$n[rep(seq_len(P),U$nr),,drop=FALSE],worker_residual=wr,firm_residual=fr,pure=pure,component=cc$comp,size=cc$size,sink=cc$sink)
 list(states=states,edges=e,adj=cc$adj,m=m,cache=new.env(parent=emptyenv()))
}
reach17<-function(G,start){
 key<-as.character(start);z<-get0(key,G$cache,inherits=FALSE);if(!is.null(z))return(z)
 seen<-logical(nrow(G$states));q<-start;seen[start]<-TRUE;i<-1L
 while(i<=length(q)){x<-G$adj[[q[i]]];x<-x[!seen[x]];if(length(x)){seen[x]<-TRUE;q<-c(q,x)};i<-i+1L}
 v<-G$states[seen,];e<-v$state[v$sink];gate9(length(e)>0,"M17_NO_SINK")
 z<-list(ends=e,reachable=nrow(v),pure=sum(v$pure),sink_components=length(unique(v$component[v$sink])),cycle_states=sum(v$size>1),cyclic_sinks=sum(v$sink&v$size>1))
 assign(key,z,G$cache);z
}
# Build each distinct static primitive graph only once (training success has
# no influence on the stage game). Enumerate all pathwise sink-state endpoints
# after activation, preserving source and parameter labels.
build17<-function(d,B,P,paths,scenarios){
 old<-build16(d,B,P,paths,scenarios);W<-K<-S<-L<-GS<-GE<-GG<-RS<-LC<-MK<-PS<-list();Q<-cache11()
 for(sc in scenarios){
  s<-d$sc[d$sc$scenario==sc,];a<-B$base$worlds[B$base$worlds$scenario==sc,];U<-universe17(s,d);graphs<-new.env(parent=emptyenv());markets<-new.env(parent=emptyenv())
  levels<-sort(unique(old$demand$vacancies[old$demand$scenario==sc]))
  for(i in seq_len(nrow(a)))for(j in seq_len(nrow(P))){
   w<-a[i,];p<-P[j,];base<-paste(p$parameter_id,w$environment,sep=":");primitive<-paste(sc,w$source_world,w$source_lambda,p$pass_scale,sep=":")
   m<-get0(primitive,markets,inherits=FALSE)
   if(is.null(m)){m<-market17(d,w,p,s,Q);assign(primitive,m,markets)}
   for(J in levels){
    gid<-paste(primitive,J,sep=":")
    if(is.null(get0(gid,graphs,inherits=FALSE))){
     G<-make_graph17(d,U,m,J);assign(gid,G,graphs);GS[[length(GS)+1]]<-cbind(graph_id=gid,G$states);GE[[length(GE)+1]]<-cbind(graph_id=gid,G$edges)
     v<-G$states;GG[[length(GG)+1]]<-data.frame(graph_id=gid,scenario=sc,source_world=w$source_world,source_lambda=w$source_lambda,pass_scale=p$pass_scale,vacancies=J,states=nrow(v),edges=nrow(G$edges),pure=sum(v$pure),components=length(unique(v$component)),cyclic_components=length(unique(v$component[v$size>1])),sink_components=length(unique(v$component[v$sink])),cyclic_sinks=length(unique(v$component[v$sink&v$size>1])))
     cat("graph",gid,"states",nrow(v),"pure",sum(v$pure),"cyclic sinks",sum(v$sink&v$size>1),"\n");flush.console()
    }
   }
   n<-as.numeric(w[paste0("r_",C11)]);g<-match(w$source_regime,d$g$regime);initial<-unname(U$map[paste(n,collapse=":")])+(g-1L)*U$P
   for(path in paths$path_id){
    Js<-old$demand$vacancies[old$demand$scenario==sc&old$demand$path_id==path];active<-cummax(as.integer(Js!=Js[1]))>0
    # Layered closure: aggregate integer prefix counts by last state.
    # This represents every sequence without enumerating their product.
    counts<-setNames(1,initial);selectors<-matrix(0L,3,4);selstate<-rep(initial,3)
    for(t in 1:4){
     gid<-paste(primitive,Js[t],sep=":");G<-get(gid,graphs);v<-G$states;nextcounts<-numeric(nrow(v))
     for(st in as.integer(names(counts))){
      reach<-if(active[t])reach17(G,st)else list(ends=st,reachable=1L,pure=as.integer(v$pure[st]),sink_components=NA_integer_,cycle_states=NA_integer_,cyclic_sinks=NA_integer_)
      nextcounts[reach$ends]<-nextcounts[reach$ends]+counts[as.character(st)]
      L[[length(L)+1]]<-data.frame(scenario=sc,base_environment=base,path_id=path,t=t,graph_id=gid,start=st,activated=active[t],prefix_count=unname(counts[as.character(st)]),reachable=reach$reachable,pure_reachable=reach$pure,sink_components=reach$sink_components,cycle_states=reach$cycle_states,cyclic_sink_states=reach$cyclic_sinks,endpoints=length(reach$ends))
      if(active[t]){key<-paste(gid,st,sep="|");if(!key%in%names(RS))RS[[key]]<-data.frame(graph_id=gid,start=st,end=reach$ends)}
     }
     idx<-which(nextcounts>0);counts<-setNames(nextcounts[idx],idx);gate9(all(is.finite(counts)&counts==floor(counts)&counts<2^53)&&sum(counts)<2^53,"M17_EXACT_PREFIX_COUNTS")
     LC[[length(LC)+1]]<-data.frame(scenario=sc,base_environment=base,path_id=path,t=t,graph_id=gid,activated=active[t],states=length(idx),prefixes=sum(counts),pure_states=sum(v$pure[idx]),cyclic_states=sum(v$size[idx]>1&v$sink[idx]))
     # Full marginal kernel bank supports a history-adaptive rectangular outer
     # relaxation of the exact layered closure. Never use prefix counts as weights.
     for(st in idx){
      z<-v[st,];nn<-as.numeric(z[C11]);gg<-match(z$regime,d$g$regime)
      MK[[length(MK)+1]]<-cbind(data.frame(scenario=sc,base_environment=base,path_id=path,t=t,graph_id=gid,state=st,prefix_count=unname(counts[as.character(st)])),m$kernel(nn,gg,Js[t]))
     }
     for(r in 1:3){
      ends<-if(active[t])reach17(G,selstate[r])$ends else selstate[r]
      if(r==3){cy<-ends[v$size[ends]>1];if(length(cy))ends<-cy}
      selstate[r]<-if(r==1)min(ends)else if(r==2)max(ends)else sort(ends)[ceiling(length(ends)/2)]
      selectors[r,t]<-selstate[r]
     }
    }
    seqs<-lapply(seq_len(nrow(unique(selectors))),function(k)as.integer(unique(selectors)[k,]))
    for(r in 1:3)PS[[length(PS)+1]]<-data.frame(scenario=sc,base_environment=base,path_id=path,selector=c("least","greatest","cycle_middle")[r],environment=paste("closure",path,base,paste(selectors[r,],collapse="."),sep=":"))
    # Deduplicated panel trajectories; layered graph separately covers every sequence.
    ww<-old$worlds[old$worlds$scenario==sc&old$worlds$base_environment==base&old$worlds$path_id==path&old$worlds$feedback_id=="frozen",]
    for(k in seq_along(seqs)){
     seq<-seqs[[k]];env<-paste("closure",path,base,paste(seq,collapse="."),sep=":");ww$environment<-env;ww$feedback_id<-"closure";W[[length(W)+1]]<-ww
     for(t in 1:4){
      gid<-paste(primitive,Js[t],sep=":");G<-get(gid,graphs);v<-seq[t];u<-if(t==1)initial else seq[t-1];z<-G$states[v,]
      S[[length(S)+1]]<-data.frame(scenario=sc,environment=env,t=t,path_id=path,base_environment=base,graph_id=gid,vacancies=Js[t],activated=active[t],start=u,end=v,pure=z$pure,component=z$component,size=z$size,sink=z$sink)
      n<-as.numeric(z[C11]);g<-match(z$regime,d$g$regime)
      K[[length(K)+1]]<-cbind(data.frame(scenario=sc,environment=env,t=t,vacancies=Js[t]),m$kernel(n,g,Js[t]))
     }
    }
   }
   cat("source",sc,base,"closure cumulative",length(W),"\n");flush.console()
  }
  cat("stage bank",sc,"closure worlds",sum(vapply(W,function(z)z$scenario==sc,logical(1))),"graphs",length(ls(graphs)),"\n");flush.console();rm(graphs,markets);invisible(gc())
 }
 list(demand=old$demand,worlds=rbind(old$worlds,bind9(W)),kernels=rbind(old$kernels,bind9(K)),trace=old$trace,closure_trace=bind9(S),reach=unique(bind9(L)),reach_states=bind9(RS),layers=bind9(LC),marginal=bind9(MK),panel_selection=bind9(PS),stage_graphs=bind9(GG),stage_states=bind9(GS),stage_edges=bind9(GE))
}
