# Public state and full observation/action history. Conditional likelihood
# vectors are raw products; no posterior merging or belief discretization.
root11<-function(cash,mode,sig){
  W<-length(sig);L<-if(startsWith(mode,"free"))rbind(1-sig,sig)else matrix(1,1,W)
  path<-if(startsWith(mode,"free"))c("root:low","root:high")else "root"
  keep<-rowSums(L)>0;L<-L[keep,,drop=FALSE];path<-path[keep]
  list(n=data.frame(path=path,status="U",skill="L",ready=0L,cash=cash,ever=0L,used=0L,probed=0L),L=L)
}
# Events are named observable labels. A flagged rejection is observable by
# assumption. Reward, time, cash and public state are common within a label.
event11<-function(label,prob=1,delta=0,reward=0,status=NULL,skill=NULL,ready=NULL,used=NULL,probed=NULL){
  list(label=label,p=prob,cash=delta,r=reward,status=status,skill=skill,ready=ready,used=used,probed=probed)
}
make_graph11<-function(d,B,sc,cash,mode){
  env<-B$worlds$environment[B$worlds$scenario==sc];W<-length(env)
  K<-B$kernels[B$kernels$scenario==sc,]
  kv<-function(skill,action,col){
    x<-K[K$skill==skill&K$action==action,];x[[col]][match(env,x$environment)]
  }
  a<-d$dyn;h<-kv("L","basic","hire");threshold<-if(grepl("relative",mode))(min(h)+max(h))/2 else a$high_threshold
  sig<-ifelse(h>=threshold,a$signal_accuracy,1-a$signal_accuracy)
  root<-root11(cash,mode,sig);N<-list(root$n);M<-list(root$L);G<-list()
  ev<-event11
  for(t in seq_len(a$H)){
    n<-N[[t]];L<-M[[t]];actions<-children<-likelihood<-edges<-list();last<-0L;chlast<-0L
    add<-function(ix,action,events){
      if(!length(ix))return(invisible(NULL))
      ac<-last+seq_along(ix);last<<-last+length(ix);actions[[length(actions)+1L]]<<-data.frame(node=ix,action=action)
      for(e in events){
        pro<-rep(e$p,length.out=W);joint<-sweep(L[ix,,drop=FALSE],2,pro,"*");good<-which(rowSums(joint)>0)
        if(!length(good))next
        j<-ix[good];q<-n[j,,drop=FALSE];q$path<-paste(q$path,paste0(action,":",e$label),sep="/");q$cash<-q$cash+e$cash
        for(k in c("status","skill","ready","used","probed"))if(!is.null(e[[k]]))q[[k]]<-rep(e[[k]],nrow(q))
        q$ever<-as.integer(q$ever==1|q$status=="X")
        gate9(all(q$cash>=0),"M11_NEG_CASH")
        children[[length(children)+1L]]<<-q;likelihood[[length(likelihood)+1L]]<<-joint[good,,drop=FALSE]
        target<-chlast+seq_along(good);chlast<<-chlast+length(good)
        edges[[length(edges)+1L]]<<-data.frame(a=ac[good],target=target,reward=rep(a$discount^(t-1)*e$r,length(good)),label=e$label)
      }
      invisible(NULL)
    }
    U<-which(n$status=="U")
    # All optional skill/evidence/probe actions require a period and cash.
    add(U[n$cash[U]>=1],"wait",list(ev("wait",delta=-1,reward=a$wait_reward)))
    add(U[n$cash[U]>=a$train_tokens&n$skill[U]=="L"],"train",list(ev("success",a$train_success,-a$train_tokens,a$train_reward,skill="H"),
      ev("fail",1-a$train_success,-a$train_tokens,a$train_reward)))
    add(U[n$cash[U]>=a$build_tokens&n$ready[U]==0],"build",list(ev("ready",delta=-a$build_tokens,reward=a$build_reward,ready=1L)))
    for(skill in c("L","H"))for(ac in c("basic","evidence")){
      cost<-if(ac=="basic")d$a$effort[d$a$action=="basic"]else d$slices$cost[1];tokens<-if(ac=="basic")a$basic_tokens else a$evidence_tokens
      ix<-U[n$skill[U]==skill&n$cash[U]>=tokens&(ac=="basic"|n$ready[U]==1)]
      rw<-a$wait_reward-cost
      add(ix,ac,list(ev("hire",kv(skill,ac,"hire"),-tokens,rw,status="E"),
        ev("flag",kv(skill,ac,"flag"),-tokens,rw-d$p$worker_flag),ev("reject",kv(skill,ac,"reject"),-tokens,rw)))
    }
    if(startsWith(mode,"probe"))add(U[n$cash[U]>=1&n$probed[U]==0],"probe",list(ev("low",1-sig,-1,a$wait_reward-a$probe_fee,probed=1L),ev("high",sig,-1,a$wait_reward-a$probe_fee,probed=1L)))
    add(U[n$cash[U]>=a$stop_tokens],"stop",list(ev("exit",delta=-a$stop_tokens,reward=a$stop_reward,status="O")))
    add(U[n$cash[U]==0],"default",list(ev("distress",reward=-a$default_loss,status="X")))
    for(skill in c("L","H")){
      ix<-which(n$status=="E"&n$skill==skill);r<-d$retain[match(skill,c("L","H"))]
      add(ix,"work",list(ev("stay",r,a$work_net,d$p$wage),ev("separate",1-r,a$work_net,d$p$wage-d$p$worker_separation,status="U")))
    }
    add(which(n$status=="O"),"outside",list(ev("outside",delta=a$outside_net,reward=a$outside_reward)))
    X<-which(n$status=="X")
    add(X,"distress",list(ev("distress",reward=-a$distress_loss)))
    add(X[n$used[X]==0],"recover",list(ev("grant",a$recovery_success,a$recovery_grant,-a$recovery_loss,status="U",used=1L),
      ev("fail",1-a$recovery_success,0,-a$recovery_loss,used=1L)))
    act<-bind9(actions);child<-bind9(children);P<-do.call(rbind,likelihood);ed<-bind9(edges)
    gate9(!anyDuplicated(child$path)&&nrow(P)==nrow(child)&&identical(ed$target,seq_len(nrow(P))),"M11_TREE_ID")
    # Sums of raw conditional likelihoods of an action's children equal the
    # incoming likelihood for every environment, before policy selection.
    mass<-rowsum(P,ed$a,reorder=TRUE);gate9(near9(as.vector(mass),as.vector(L[act$node,,drop=FALSE])),"M11_TREE_MASS")
    im<-rowsum(P*ed$reward,ed$a,reorder=TRUE)
    lookup<-matrix(0L,nrow(n),length(ACTION11));lookup[cbind(act$node,match(act$action,ACTION11))]<-seq_len(nrow(act))
    G[[t]]<-list(a=act,e=ed,im=im,lookup=lookup)
    N[[t+1L]]<-child;M[[t+1L]]<-P
  }
  n<-N[[a$H+1L]];L<-M[[a$H+1L]]
  term<-ifelse(n$status=="X",a$terminal_distress,ifelse(n$status=="O",a$terminal_outside,
    a$terminal_job*(n$status=="E")+a$terminal_skill*(n$skill=="H")+a$terminal_evidence*n$ready))*a$discount^a$H
  F<-cbind(term,as.numeric(n$status=="E"),n$ever,as.numeric(n$status=="X"),as.numeric(n$status=="O"),as.numeric(n$skill=="H"),n$ready,n$probed,n$used)
  T<-do.call(cbind,lapply(seq_len(ncol(F)),function(j)L*F[,j]))
  list(N=N,M=M,G=G,F=F,T=T,H=a$H,W=W,env=env,mode=mode,signal=sig)
}
mask11<-function(a,menu){
  if(menu=="full")return(rep(TRUE,length(a)))
  if(menu=="full_no_exit")return(a!="stop")
  !a%in%c("train",if(menu=="basic")c("build","evidence")else character())
}
price11<-function(g,w,menu){
  W<-g$W;gate9(length(w)==W*length(MET11)&&all(is.finite(w)),"M11_PRICE_DOMAIN")
  v<-as.vector(g$T%*%w);choice<-vector("list",g$H)
  for(t in g$H:1){
    z<-g$G[[t]];s<-as.vector(z$im%*%w[seq_len(W)])+as.vector(rowsum(v[z$e$target],z$e$a,reorder=TRUE))
    s[!mask11(z$a$action,menu)]<- -Inf
    x<-matrix(c(-Inf,s)[z$lookup+1L],nrow(z$lookup),ncol(z$lookup))
    i<-max.col(x,ties.method="first");j<-z$lookup[cbind(seq_len(nrow(x)),i)]
    gate9(all(j>0)&&all(is.finite(s[j])),"M11_PRICE_ACTION")
    v<-s[j];choice[[t]]<-j
  }
  list(value=sum(v),choice=choice)
}
eval11<-function(g,ch,menu){
  active<-seq_len(nrow(g$N[[1]]));U<-numeric(g$W);I<-matrix(0,g$W,length(ACTION11),dimnames=list(NULL,paste0("first_",ACTION11)));rules<-list()
  for(t in seq_len(g$H)){
    z<-g$G[[t]];ix<-ch[[t]][active];ac<-z$a$action[ix]
    gate9(all(z$a$node[ix]==active)&&all(mask11(ac,menu)),"M11_POLICY")
    if(t==1)for(i in seq_along(active))I[,paste0("first_",ac[i])]<-I[,paste0("first_",ac[i])]+g$M[[1]][active[i],]
    state<-g$N[[t]][active,];names(state)[names(state)=="cash"]<-"node_cash";rules[[t]]<-cbind(data.frame(t=t),state,action=ac)
    U<-U+colSums(z$im[ix,,drop=FALSE])
    active<-z$e$target[z$e$a%in%ix]
  }
  L<-g$M[[g$H+1L]][active,,drop=FALSE];F<-g$F[active,,drop=FALSE]
  gate9(near9(colSums(L),rep(1,g$W))&&near9(rowSums(I),rep(1,g$W)),"M11_POLICY_MASS")
  v<-c(U+colSums(L*F[,1]),unlist(lapply(2:ncol(F),function(j)colSums(L*F[,j])),use.names=FALSE))
  gate9(all(v[-seq_len(g$W)]>=-1e-10&v[-seq_len(g$W)]<=1+1e-10),"M11_METRICS")
  list(v=v,first=I,rules=bind9(rules))
}
