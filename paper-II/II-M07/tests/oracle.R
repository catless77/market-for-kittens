# Independent oracle. Enumerates the UNMERGED action-observation history tree.
# Pricing uses accumulated fixed-world likelihoods, not posterior occupancy.
# Posterior string is reconstructed only to look up supplied policy decisions.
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
MET<-as.vector(sapply(c("U","E","D","X"),function(k)paste(k,W,sep="_")))
EN<-c("worst_utility","worst_employment","worst_ever_distress","worst_terminal_distress","min_recovered","max_recovered")
NK<-c("state","cash","ever","used","belief")
prob_key<-function(p)do.call(paste,c(lapply(seq_len(4),function(i)sprintf("%.17g",p[,i])),sep=","))
# Validate transformation independently, including base preservation and
# exact encoded probabilities used for executable rule-key correspondence.
verify_events<-function(out,baseline,ctx,adverse){
  e<-out[out$context==ctx$context,]
  z<-baseline[baseline$pair==ctx$pair&baseline$t<=ctx$H,]
  fields<-c("t","state","action","observation","to")
  assert(!anyDuplicated(keys(e,fields))&&identical(keys(e,fields),keys(z,fields)),"EVENT_COVERAGE")
  search<-grepl("search",z$action)
  assert(near(e$reward,z$reward-ctx$search_extra_loss*search)&&near(e$cash_delta,z$cash_delta-ctx$search_extra_tokens*search)&&near(e$upfront,z$upfront+ctx$search_extra_tokens*search),"EVENT_COST")
  exact<-sapply(W,function(n)as.numeric(e[[paste0("hex_",n)]]))
  assert(near(as.numeric(exact),as.numeric(as.matrix(e[W])))&&all(is.finite(exact))&&all(exact>=0&exact<=1),"EVENT_ENCODING")
  orig<-as.matrix(z[c("p_left","p_right")]);assert(identical(as.numeric(exact[,1:2]),as.numeric(orig)),"EVENT_BASE")
  groups<-split(seq_len(nrow(z)),keys(z,c("t","state","action")))
  for(ix in groups){
    g<-z[ix,];p<-orig[ix,,drop=FALSE];q<-exact[ix,3:4,drop=FALSE]
    hit<-if(g$action[1]=="learn"&&g$state[1]=="U0")g$to=="U1"else if(grepl("search",g$action[1]))g$observation!="none"else if(g$action[1]=="work")startsWith(g$to,"E")else rep(FALSE,nrow(g))
    scale<-if(g$action[1]=="learn")adverse$learn_multiplier else if(grepl("search",g$action[1]))adverse$opportunity_multiplier else if(g$action[1]=="work")adverse$retention_multiplier else 1
    want<-p
    if(any(hit)){
      want[hit,]<-p[hit,,drop=FALSE]*scale
      for(j in 1:2){
        den<-sum(p[!hit,j]);r<-if(den>0)p[!hit,j]/den else c(1,rep(0,sum(!hit)-1))
        want[!hit,j]<-p[!hit,j]+sum(p[hit,j])*(1-scale)*r
      }
    }
    assert(near(as.numeric(q),as.numeric(want))&&near(colSums(exact[ix,,drop=FALSE]),rep(1,4)),"EVENT_STRUCTURAL")
  }
  # The exact input values are independently validated above; take them to
  # avoid decimal parser rounding differences when looking up belief keys.
  e[W]<-as.data.frame(exact);e$reward<-z$reward-ctx$search_extra_loss*search
  e
}
make_node<-function(s,c,d,u,p,l){
  data.frame(state=s,cash=c,ever=as.integer(d),used=as.integer(u),belief=prob_key(p),
    setNames(as.data.frame(p),paste0("b",1:4)),setNames(as.data.frame(l),paste0("l",1:4)),check.names=FALSE)
}
tree<-function(ctx,cash,events,bundles,rec,liq,tv,gamma){
  L<-list();N<-list(make_node(ctx$initial,cash,0,0,matrix(.25,1,4),matrix(1,1,4)))
  totalA<-totalE<-0L
  for(t in seq_len(ctx$H)){
    n<-N[[t]];bel<-as.matrix(n[paste0("b",1:4)]);lik<-as.matrix(n[paste0("l",1:4)])
    actions<-edges<-children<-list();offset<-0L
    # Vectorized explicit history extension; no node interning.
    extend<-function(ix,a,z,forced=FALSE,attempt=FALSE){
      if(!length(ix))return(invisible(NULL))
      ac<-offset+seq_along(ix);offset<<-offset+length(ix);actions[[length(actions)+1L]]<<-data.frame(node=ix,action=a)
      for(j in seq_len(nrow(z))){
        prob<-as.numeric(z[j,W]);P<-bel[ix,,drop=FALSE]
        joint<-sweep(P,2,prob,"*");q<-rowSums(joint);yes<-which(q>0)
        if(!length(yes))next
        O<-ix[yes];post<-joint[yes,,drop=FALSE]/q[yes]
        # Check equal likelihood by testing each positive-support world against
        # the first supported likelihood (same numerical normalization).
        supp<-P[yes,,drop=FALSE]>0
        first<-max.col(supp,ties.method="first");eq<-rowSums(supp & (matrix(prob,length(O),4,byrow=TRUE)!=prob[first]))==0
        if(any(eq))post[eq,]<-P[yes[eq],,drop=FALSE]
        nextlik<-sweep(lik[O,,drop=FALSE],2,prob,"*")
        c1<-if(forced)rep(0,length(O))else n$cash[O]+z$cash_delta[j]
        state<-rep(z$to[j],length(O));r<-rep(z$reward[j],length(O))
        bad<-c1<0;state[bad]<-"X";c1[bad]<-0;r[bad]<-r[bad]-liq$distress_entry_loss
        node<-make_node(state,c1,n$ever[O]==1|state=="X",if(attempt)rep(1,length(O))else n$used[O],post,nextlik)
        children[[length(children)+1L]]<<-node
        edges[[length(edges)+1L]]<<-data.frame(a=ac[yes],origin=O,branch=j,reward=gamma^(t-1)*r)
      }
    }
    mk<-function(to,reward,delta,prob=rep(1,4))cbind(data.frame(to=to,reward=reward,cash_delta=delta),setNames(as.data.frame(matrix(prob,1,4)),W))
    for(s in unique(n$state)){
      ix<-which(n$state==s)
      if(s=="X"){
        extend(ix,"distress",mk("X",-liq$distress_flow,0),TRUE)
        # One attempt per history, regardless of success.
        p<-rep(bundles$recovery_success,each=2)
        extend(ix[n$used[ix]==0],"recover",rbind(mk("U0",-rec$attempt_loss,rec$grant_tokens,p),mk("X",-rec$attempt_loss,0,1-p)),attempt=TRUE)
      } else {
        z<-events[events$t==t&events$state==s,]
        if(startsWith(s,"E")){assert(all(z$action=="work"),"TREE_WORK");extend(ix,"work",z);next}
        afford<-allowTruth<-rep(FALSE,length(ix))
        for(a in unique(z$action)){
          ev<-z[z$action==a,];ok<-n$cash[ix]>=ev$upfront[1];afford<-afford|ok;if(a!="inaccurate_search")allowTruth<-allowTruth|ok
          extend(ix[ok],a,ev)
        }
        assert(identical(afford,allowTruth),"TREE_DEFAULT_MASK")
        extend(ix[!afford],"default",mk("X",-liq$distress_entry_loss,0),TRUE)
      }
    }
    a<-do.call(rbind,actions);e<-do.call(rbind,edges);ch<-do.call(rbind,children)
    N[[t+1L]]<-ch;childlik<-as.matrix(ch[paste0("l",1:4)])
    # All child rows are in the same order as the corresponding edges.
    imm<-rowsum(childlik*e$reward,e$a)
    L[[t]]<-list(a=a,e=e,imm=imm,groups=factor(a$node,levels=seq_len(nrow(n))))
    nk<-keys(n,NK);ak<-paste(nk[a$node],a$action,sep="|")
    totalA<-totalA+length(unique(ak));totalE<-totalE+length(unique(paste(ak[e$a],e$branch,sep="|")))
  }
  n<-tail(N,1)[[1]]
  v<-setNames(c(tv$value,0),c(tv$state,"X"))[n$state]*gamma^ctx$H
  f<-cbind(v,as.numeric(startsWith(n$state,"E")),n$ever,as.numeric(n$state=="X"))
  endlik<-as.matrix(n[paste0("l",1:4)])
  list(N=N,L=L,F=f,term=do.call(cbind,lapply(1:4,function(i)endlik*f[,i])),
    counts=c(sum(vapply(N,function(n)length(unique(keys(n,NK))),1L)),totalA,totalE,length(unique(keys(n,NK)))),
    tree_nodes=sum(vapply(N,nrow,1L)))
}
refprice<-function(g,w,set,recovery){
  v<-as.numeric(g$term%*%w)
  for(t in rev(seq_along(g$L))){
    x<-g$L[[t]];s<-as.numeric(x$imm%*%w[1:4])+as.numeric(rowsum(v,x$e$a))
    if(set=="truthful")s[x$a$action=="inaccurate_search"]<- -Inf
    if(recovery=="off")s[x$a$action=="recover"]<- -Inf
    v<-as.numeric(tapply(s,x$groups,max))
    assert(all(is.finite(v)),"TREE_PRICE")
  }
  v[1]
}
refpolicy<-function(g,r,set,recovery){
  r$cash<-r$node_cash;
  assert(nrow(r)>0&&all(r$t%in%seq_along(g$L))&&!anyDuplicated(keys(r,c("t",NK))),"POLICY_KEYS")
  assert(set=="all"||all(r$action!="inaccurate_search"),"POLICY_TRUTHFUL")
  assert(recovery=="on"||all(r$action!="recover"),"POLICY_RECOVERY")
  assert(all(r$action!="recover"|r$state=="X"&r$used==0&r$ever==1),"POLICY_ATTEMPT")
  active<-1L;U<-numeric(4)
  for(t in seq_along(g$L)){
    n<-g$N[[t]];x<-g$L[[t]];rr<-r[r$t==t,]
    nkey<-keys(n[active,],NK);rk<-keys(rr,NK);j<-match(nkey,rk)
    assert(!anyNA(j)&&setequal(nkey,rk),"POLICY_REACHABILITY")
    a<-match(paste(active,rr$action[j]),paste(x$a$node,x$a$action))
    assert(!anyNA(a),"POLICY_ACTION")
    take<-which(x$e$a%in%a);n1<-g$N[[t+1L]];lik<-as.matrix(n1[take,paste0("l",1:4)])
    U<-U+colSums(lik*x$e$reward[take]);active<-take
  }
  n<-tail(g$N,1)[[1]];lik<-as.matrix(n[active,paste0("l",1:4)])
  assert(near(colSums(lik),rep(1,4)),"POLICY_WORLD_MASS")
  v<-c(U+colSums(lik*g$F[active,1]),colSums(lik*g$F[active,2]),colSums(lik*g$F[active,3]),colSums(lik*g$F[active,4]))
  assert(all(v[9:12]>=v[13:16]-1e-10),"POLICY_EVER_DISTRESS")
  v
}
extreme<-function(v,P){
  q<-P%*%matrix(v,4,4);c(min(q[,1]),min(q[,2]),max(q[,3]),max(q[,4]),min(q[,3]-q[,4]),max(q[,3]-q[,4]))
}
phase_check<-function(s,c,d,p,cols,g,P,mand,cache=NULL){
  k<-nrow(P);z<-matrix(0,k,4);phase<-c$phase
  W0<-rbind(rep(0,16),cbind(z,-P,z,z),cbind(z,z,P,z))
  rhs<-c(1,rep(-mand$min_employment,k),rep(mand$max_distress,k))
  rn<-c("sum",paste0("E:",rownames(P)),paste0("D:",rownames(P)))
  if(phase==2){W0<-rbind(W0,cbind(-P,z,z,z));rhs<-c(rhs,rep(10,k));rn<-c(rn,paste0("U:",rownames(P)))}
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
  w<- -as.numeric(crossprod(y,W0));ck<-paste(s$set,s$recovery,paste(sprintf("%a",w),collapse=","),sep="|")
  q<-if(!is.null(cache))get0(ck,cache,inherits=FALSE)else NULL
  if(is.null(q)){q<-refprice(g,w,s$set,s$recovery);if(!is.null(cache))assign(ck,q,cache)}
  assert(near(c$price,q)&&y[1]+1e-10>=q,"CERT_PRICE")
  upper<-sum(y*rhs)-if(phase==2)10 else 0
  gap<-upper-c$primal
  assert(near(c$upper,upper)&&near(c$gap,gap)&&gap>=-1e-8&&gap<=1e-7,"CERT_BOUND")
  list(v=v,e=e,slack=slack)
}
