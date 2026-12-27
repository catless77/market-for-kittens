# Independent unmerged action-observation history tree. Raw fixed-world
# likelihood products, not posterior occupancy, determine scalar pricing.
assert<-function(x,msg){if(!isTRUE(x))stop(msg,call.=FALSE)}
near<-function(a,b,tol=1e-8){
  if(length(a)!=length(b))return(FALSE)
  if(!identical(as.vector(is.na(a)),as.vector(is.na(b))))return(FALSE)
  a<-a[!is.na(a)];b<-b[!is.na(b)]
  all(is.finite(a)&is.finite(b)&abs(a-b)<=tol*pmax(1,abs(b)))
}
rd<-function(dir,n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE,check.names=FALSE)
keys<-function(d,cs)do.call(paste,c(lapply(d[cs],as.character),sep="|"))
num<-function(d,cs)as.numeric(unlist(d[cs],use.names=FALSE))
W<-c("base_L","base_R","adverse_L","adverse_R")
MET<-as.vector(sapply(c("U","E","D","X","O","P"),function(k)paste(k,W,sep="_")))
EN<-c("worst_utility","worst_employment","worst_ever_distress","worst_terminal_distress","min_exit","max_exit","min_probe","max_probe")
NK<-c("state","cash","ever","used","probed","belief")
BM<-paste0("b",1:4);LM<-paste0("l",1:4)
pkey<-function(p)do.call(paste,c(lapply(1:4,function(i)sprintf("%.17g",p[,i])),sep=","))
# Validate the joint diagnostic channel independently from marginal accuracies.
signal_check<-function(tab,info){
  assert(identical(tab$signal,W),"SIGNAL_LABEL")
  Q<-sapply(W,function(w)as.numeric(tab[[paste0("hex_",w)]]));row.names(Q)<-W
  B<-grepl("^base",W);L<-grepl("_L$",W)
  expected<-ifelse(outer(B,B,"=="),info$bundle_accuracy,1-info$bundle_accuracy)*
     ifelse(outer(L,L,"=="),info$market_accuracy,1-info$market_accuracy)
  assert(near(as.numeric(Q),as.numeric(as.matrix(tab[W])))&&all(is.finite(Q)&Q>=0&Q<=1),"SIGNAL_ENCODING")
  assert(near(as.numeric(Q),as.numeric(expected))&&near(colSums(Q),rep(1,4)),"SIGNAL_CHANNEL")
  Q
}
read_events<-function(){
  e<-rd("baseline","m07-events")
  for(w in W){
    v<-as.numeric(e[[paste0("hex_",w)]]);assert(near(v,e[[w]])&&all(v>=0&v<=1),"BASE_ENCODING");e[[w]]<-v
  }
  g<-split(seq_len(nrow(e)),keys(e,c("context","t","state","action")))
  assert(all(vapply(g,function(ix)near(colSums(e[ix,W]),rep(1,4)),logical(1))),"BASE_EVENT_MASS")
  w<-e[e$action=="wait",]
  assert(all(w$reward==.12&w$upfront==1&w$cash_delta== -1&w$to==w$state)&&all(as.matrix(w[W])==1),"BASE_WAIT")
  e
}
mk_node<-function(s,c,d,u,pb,p,l){
  data.frame(state=s,cash=c,ever=as.integer(d),used=as.integer(u),probed=as.integer(pb),belief=pkey(p),
    setNames(as.data.frame(p),BM),setNames(as.data.frame(l),LM),check.names=FALSE)
}
tree8<-function(ctx,cash,family,events,bundles,rec,liq,tv,gamma,outside,Q){
  initial<-switch(family,none=matrix(1,1,4),probe=matrix(1,1,4),free=Q,perfect=diag(4))
  initial<-initial[rowSums(initial)>0,,drop=FALSE]
  N<-list(mk_node(rep(ctx$initial,nrow(initial)),rep(cash,nrow(initial)),rep(0,nrow(initial)),rep(0,nrow(initial)),
    rep(0,nrow(initial)),initial/rowSums(initial),initial))
  L<-list();totalA<-totalE<-0L
  for(t in seq_len(ctx$H)){
    n<-N[[t]];bel<-as.matrix(n[BM]);lik<-as.matrix(n[LM]);actions<-edges<-children<-list();offset<-0L
    extend<-function(ix,a,z,forced=FALSE,attempt=FALSE,probe=FALSE){
      if(!length(ix))return(invisible(NULL))
      ac<-offset+seq_along(ix);offset<<-offset+length(ix);actions[[length(actions)+1L]]<<-data.frame(node=ix,action=a)
      for(j in seq_len(nrow(z))){
        prob<-as.numeric(z[j,W]);P<-bel[ix,,drop=FALSE];joint<-sweep(P,2,prob,"*");q<-rowSums(joint);yes<-which(q>0)
        if(!length(yes))next
        O<-ix[yes];post<-joint[yes,,drop=FALSE]/q[yes]
        supported<-P[yes,,drop=FALSE]>0
        # Independently test common likelihood by min/max over support.
        mm<-matrix(prob,length(O),4,byrow=TRUE)
        lo<-pmin(ifelse(supported[,1],mm[,1],Inf),ifelse(supported[,2],mm[,2],Inf),ifelse(supported[,3],mm[,3],Inf),ifelse(supported[,4],mm[,4],Inf))
        hi<-pmax(ifelse(supported[,1],mm[,1],-Inf),ifelse(supported[,2],mm[,2],-Inf),ifelse(supported[,3],mm[,3],-Inf),ifelse(supported[,4],mm[,4],-Inf))
        eq<-lo==hi
        if(any(eq))post[eq,]<-P[yes[eq],,drop=FALSE]
        nextlik<-sweep(lik[O,,drop=FALSE],2,prob,"*")
        c1<-if(forced)rep(0,length(O))else n$cash[O]+z$cash_delta[j]
        state<-rep(z$to[j],length(O));r<-rep(z$reward[j],length(O));bad<-c1<0
        state[bad]<-"X";c1[bad]<-0;r[bad]<-r[bad]-liq$distress_entry_loss
        node<-mk_node(state,c1,n$ever[O]==1|state=="X",if(attempt)rep(1,length(O))else n$used[O],
          if(probe)rep(1,length(O))else n$probed[O],post,nextlik)
        children[[length(children)+1L]]<<-node
        edges[[length(edges)+1L]]<<-data.frame(a=ac[yes],origin=O,branch=j,reward=gamma^(t-1)*r)
      }
    }
    mk<-function(to,reward,delta,prob=rep(1,4))cbind(data.frame(to=to,reward=reward,cash_delta=delta),setNames(as.data.frame(matrix(prob,1,4)),W))
    for(s in unique(n$state)){
      ix<-which(n$state==s)
      if(s=="X"){
        extend(ix,"distress",mk("X",-liq$distress_flow,0),TRUE)
        p<-rep(bundles$recovery_success,each=2)
        extend(ix[n$used[ix]==0],"recover",rbind(mk("U0",-rec$attempt_loss,rec$grant_tokens,p),mk("X",-rec$attempt_loss,0,1-p)),attempt=TRUE)
      }else if(s=="O"){
        extend(ix,"outside_work",mk("O",outside$flow_reward,outside$net_tokens))
      }else{
        z<-events[events$t==t&events$state==s,]
        if(startsWith(s,"E")){assert(all(z$action=="work"),"TREE_WORK");extend(ix,"work",z);next}
        afford<-allowTruth<-rep(FALSE,length(ix))
        for(a in unique(z$action)){
          ev<-z[z$action==a,];ok<-n$cash[ix]>=ev$upfront[1];afford<-afford|ok;if(a!="inaccurate_search")allowTruth<-allowTruth|ok
          extend(ix[ok],a,ev)
        }
        assert(identical(afford,allowTruth),"TREE_DEFAULT")
        if(family=="probe"){
          ev<-cbind(data.frame(to=rep(s,4),reward=.12,cash_delta=-1),setNames(as.data.frame(Q),W))
          extend(ix[n$cash[ix]>=1&n$probed[ix]==0],"probe",ev,probe=TRUE)
        }
        extend(ix[n$cash[ix]>=outside$activation_tokens],"stop",mk("O",outside$activation_reward,-outside$activation_tokens))
        extend(ix[!afford],"default",mk("X",-liq$distress_entry_loss,0),TRUE)
      }
    }
    a<-do.call(rbind,actions);e<-do.call(rbind,edges);ch<-do.call(rbind,children);N[[t+1L]]<-ch
    childlik<-as.matrix(ch[LM]);imm<-rowsum(childlik*e$reward,e$a)
    # Independent pricing groups by action name, not a node×action lookup matrix.
    # A conditional path includes the initial signal probability.
    groups<-split(seq_len(nrow(a)),a$action)
    feew<-lik[a$node,,drop=FALSE]*as.numeric(a$action=="probe")*gamma^(t-1)
    L[[t]]<-list(a=a,e=e,imm=imm,groups=groups,action_keys=paste(a$node,a$action),feew=feew,proberow=as.numeric(a$action[e$a]=="probe")*gamma^(t-1))
    nk<-keys(n,NK);ak<-paste(nk[a$node],a$action,sep="|")
    totalA<-totalA+length(unique(ak));totalE<-totalE+length(unique(paste(ak[e$a],e$branch,sep="|")))
  }
  n<-tail(N,1)[[1]];v<-setNames(c(tv$value,0,outside$terminal_value),c(tv$state,"X","O"))[n$state]*gamma^ctx$H
  f<-cbind(v,as.numeric(startsWith(n$state,"E")),n$ever,as.numeric(n$state=="X"),as.numeric(n$state=="O"),n$probed)
  lik<-as.matrix(n[LM]);term<-do.call(cbind,lapply(1:6,function(i)lik*f[,i]))
  list(N=N,L=L,F=f,term=term,family=family,
    counts=c(sum(vapply(N,function(n)length(unique(keys(n,NK))),1L)),totalA,totalE,length(unique(keys(n,NK))),length(unique(keys(N[[1]],NK)))),
    tree_nodes=sum(vapply(N,nrow,1L)))
}
refprice<-function(g,w,set,stopflag,fee){
  v<-as.numeric(g$term%*%w)
  for(t in rev(seq_along(g$L))){
    x<-g$L[[t]];s<-as.numeric(x$imm%*%w[1:4])-fee*as.numeric(x$feew%*%w[1:4])+as.numeric(rowsum(v,x$e$a))
    best<-rep(-Inf,nrow(g$N[[t]]))
    for(a in names(x$groups)){
      if(set=="truthful"&&a=="inaccurate_search"||stopflag=="off"&&a=="stop")next
      j<-x$groups[[a]];k<-x$a$node[j];best[k]<-pmax(best[k],s[j])
    }
    assert(all(is.finite(best)),"TREE_PRICE");v<-best
  }
  sum(v)
}
refpolicy<-function(g,r,set,stopflag,fee){
  r$cash<-r$node_cash
  assert(nrow(r)>0&&all(r$t%in%seq_along(g$L))&&!anyDuplicated(keys(r,c("t",NK))),"POLICY_KEYS")
  assert(set=="all"||all(r$action!="inaccurate_search"),"POLICY_TRUTHFUL")
  assert(stopflag=="on"||all(r$action!="stop"),"POLICY_STOP")
  assert(all(r$action!="recover"|r$state=="X"&r$used==0&r$ever==1),"POLICY_RECOVERY")
  assert(all(r$action!="probe"|g$family=="probe"&r$probed==0&r$state%in%c("U0","U1")),"POLICY_PROBE")
  assert(all(r$state!="O"|r$action=="outside_work"),"POLICY_EXIT")
  active<-seq_len(nrow(g$N[[1]]));U<-numeric(4)
  for(t in seq_along(g$L)){
    n<-g$N[[t]];x<-g$L[[t]];rr<-r[r$t==t,];nkey<-keys(n[active,],NK);rk<-keys(rr,NK);j<-match(nkey,rk)
    assert(!anyNA(j)&&setequal(nkey,rk),"POLICY_REACHABILITY")
    a<-match(paste(active,rr$action[j]),x$action_keys);assert(!anyNA(a),"POLICY_ACTION")
    take<-which(x$e$a%in%a);n1<-g$N[[t+1L]];lik<-as.matrix(n1[take,LM])
    U<-U+colSums(lik*(x$e$reward[take]-fee*x$proberow[take]));active<-take
  }
  n<-tail(g$N,1)[[1]];lik<-as.matrix(n[active,LM]);assert(near(colSums(lik),rep(1,4)),"POLICY_WORLD_MASS")
  v<-c(U+colSums(lik*g$F[active,1]),unlist(lapply(2:6,function(i)colSums(lik*g$F[active,i])),use.names=FALSE))
  assert(all(v[9:12]>=v[13:16]-1e-10)&&all(v[5:8]+v[13:16]+v[17:20]<=1+1e-10),"POLICY_TERMINAL")
  v
}
extreme<-function(v,P){
  q<-P%*%matrix(v,4,6);c(min(q[,1]),min(q[,2]),max(q[,3]),max(q[,4]),min(q[,5]),max(q[,5]),min(q[,6]),max(q[,6]))
}
phase_check<-function(s,c,d,p,cols,g,P,mand,fee,cache=NULL){
  k<-nrow(P);z<-matrix(0,k,4);phase<-c$phase
  W0<-rbind(rep(0,24),cbind(z,-P,z,z,z,z),cbind(z,z,P,z,z,z))
  rhs<-c(1,rep(-mand$min_employment,k),rep(mand$max_distress,k))
  rn<-c("sum",paste0("E:",rownames(P)),paste0("D:",rownames(P)))
  if(phase==2){W0<-rbind(W0,cbind(-P,z,z,z,z,z));rhs<-c(rhs,rep(10,k));rn<-c(rn,paste0("U:",rownames(P)))}
  assert(identical(d$row,rn)&&near(d$rhs,rhs),"CERT_ROW")
  y<-d$multiplier;assert(all(is.finite(y))&&all(y[-1]>=-1e-12),"CERT_SIGN")
  assert(if(phase==1)sum(y[-1])<=1+1e-12 else sum(tail(y,k))>=1-1e-12,"CERT_AUX_DUAL")
  ix<-match(p$column,cols$column)
  assert(nrow(p)>0&&!anyNA(ix)&&!anyDuplicated(ix)&&all(p$lambda>0)&&near(sum(p$lambda),1),"CERT_SUPPORT")
  assert(c$columns>=max(ix)&&c$columns<=nrow(cols)&&c$iterations>=1&&c$iterations<=150,"CERT_DIAGNOSTIC")
  v<-as.numeric(crossprod(p$lambda,as.matrix(cols[ix,MET])));e<-extreme(v,P)
  slack<-max(0,mand$min_employment-e[2],e[3]-mand$max_distress)
  if(phase==1)assert(near(c$aux,slack)&&near(c$primal,-slack),"CERT_PHASE1")
  else assert(slack<=1e-7&&near(c$aux,e[1]+10)&&near(c$primal,e[1]),"CERT_PHASE2")
  w<- -as.numeric(crossprod(y,W0));ck<-paste(s$set,s$stop,s$information,paste(sprintf("%a",w),collapse=","),sep="|")
  q<-if(!is.null(cache))get0(ck,cache,inherits=FALSE)else NULL
  if(is.null(q)){q<-refprice(g,w,s$set,s$stop,fee);if(!is.null(cache))assign(ck,q,cache)}
  assert(near(c$price,q)&&y[1]+1e-10>=q,"CERT_PRICE")
  upper<-sum(y*rhs)-if(phase==2)10 else 0
  gap<-upper-c$primal
  assert(near(c$upper,upper)&&near(c$gap,gap)&&gap>=-1e-8&&gap<=1e-7,"CERT_BOUND")
  list(v=v,e=e,slack=slack)
}
