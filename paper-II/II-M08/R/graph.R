P8<-paste0("p",1:4)
NK8<-c("state","cash","ever","used","probed","belief")
ACT8<-c("wait","learn",SEARCH8,"probe","stop","work","default","distress","recover","outside_work")
belief8<-function(P)do.call(paste,c(lapply(1:4,function(i)sprintf("%.17g",P[,i])),sep=","))
node8<-function(s,c,d,u,pb,P){
  P<-as.matrix(P)
  data.frame(state=s,cash=c,ever=as.integer(d),used=as.integer(u),probed=as.integer(pb),belief=belief8(P),
    setNames(as.data.frame(P),P8),check.names=FALSE)
}
# Initial signal is an exogenous observation, not an action. Conditional root
# masses sum to 1 for every fixed world. Equal posteriors are pooled.
roots8<-function(d,ctx,cash,family){
  L<-if(family=="free")d$Q else if(family=="perfect")diag(4) else matrix(1,1,4)
  m<-rowSums(L);L<-L[m>0,,drop=FALSE];m<-m[m>0]
  P<-L/m
  n<-node8(rep(ctx$initial,nrow(P)),rep(cash,nrow(P)),rep(0,nrow(P)),rep(0,nrow(P)),rep(0,nrow(P)),P)
  k<-key(n,NK8);keep<-!duplicated(k);R<-rowsum(L,match(k,k[keep]));n<-n[keep,]
  gate(close(colSums(R),rep(1,4)),"M08_ROOT_MASS")
  list(n=n,R=R)
}
graph8<-function(d,ctx,cash,family){
  root<-roots8(d,ctx,cash,family);N<-list(root$n);L<-list();gamma<-d$g$discount;H<-ctx$H
  z<-d$ev[d$ev$context==ctx$context,];evt<-split(z,key(z,c("t","state","action")))
  for(t in seq_len(H)){
    n<-N[[t]];pn<-as.matrix(n[P8]);aa<-ee<-cc<-list();last<-0L
    add<-function(ix,a,ev,forcezero=FALSE,use=FALSE,probe=FALSE){
      if(!length(ix))return(invisible(NULL))
      ac<-last+seq_along(ix);last<<-last+length(ix);aa[[length(aa)+1L]]<<-data.frame(node=ix,action=a)
      for(j in seq_len(nrow(ev))){
        prob<-as.numeric(ev[j,W8]);B<-pn[ix,,drop=FALSE];joint<-sweep(B,2,prob,"*");pr<-rowSums(joint);good<-which(pr>0)
        if(!length(good))next
        O<-ix[good];B<-B[good,,drop=FALSE];pr<-pr[good];post<-joint[good,,drop=FALSE]/pr
        supp<-B>0;first<-max.col(supp,ties.method="first");eq<-rowSums(supp & (matrix(prob,length(O),4,byrow=TRUE)!=prob[first]))==0
        if(any(eq))post[eq,]<-B[eq,,drop=FALSE]
        cnew<-if(forcezero)rep(0,length(O))else n$cash[O]+ev$cash_delta[j]
        state<-rep(ev$to[j],length(O));r<-rep(ev$reward[j],length(O));bad<-cnew<0
        cnew[bad]<-0;state[bad]<-"X";r[bad]<-r[bad]-d$l$distress_entry_loss
        eflag<-n$ever[O]|state=="X";u<-if(use)rep(1L,length(O))else n$used[O];pb<-if(probe)rep(1L,length(O))else n$probed[O]
        cc[[length(cc)+1L]]<<-node8(state,cnew,eflag,u,pb,post)
        ee[[length(ee)+1L]]<<-data.frame(a=ac[good],origin=O,mix=pr,reward=gamma^(t-1)*r,setNames(as.data.frame(matrix(prob,length(O),4,byrow=TRUE)),W8))
      }
      invisible(NULL)
    }
    mk<-function(to,reward,delta,prob=rep(1,4))cbind(data.frame(to=to,reward=reward,cash_delta=delta),setNames(as.data.frame(matrix(prob,1,4)),W8))
    for(s in unique(n$state)){
      ix<-which(n$state==s)
      if(s=="X"){
        add(ix,"distress",mk("X",-d$l$distress_flow,0),TRUE)
        q<-rep(d$bu$recovery_success,each=2)
        add(ix[n$used[ix]==0],"recover",rbind(mk("U0",-d$rec$attempt_loss,d$rec$grant_tokens,q),mk("X",-d$rec$attempt_loss,0,1-q)),FALSE,TRUE)
      }else if(s=="O"){
        add(ix,"outside_work",mk("O",d$o$flow_reward,d$o$net_tokens))
      }else if(startsWith(s,"E")){
        add(ix,"work",evt[[paste(t,s,"work",sep="|")]])
      }else{
        avail<-truth<-rep(FALSE,length(ix))
        for(a in c("wait","learn",SEARCH8)){
          ev<-evt[[paste(t,s,a,sep="|")]];gate(!is.null(ev),"M08_EVENTS")
          ok<-n$cash[ix]>=ev$upfront[1];avail<-avail|ok;if(a!="inaccurate_search")truth<-truth|ok
          add(ix[ok],a,ev)
        }
        gate(identical(avail,truth),"M08_DEFAULT_MASK")
        if(family=="probe"){
          ev<-cbind(data.frame(to=rep(s,4),reward=.12,cash_delta=-1),setNames(as.data.frame(d$Q),W8))
          add(ix[n$cash[ix]>=1&n$probed[ix]==0],"probe",ev,probe=TRUE)
        }
        add(ix[n$cash[ix]>=d$o$activation_tokens],"stop",mk("O",d$o$activation_reward,-d$o$activation_tokens))
        add(ix[!avail],"default",mk("X",-d$l$distress_entry_loss,0),TRUE)
      }
    }
    act<-bind(aa);e<-bind(ee);ch<-bind(cc);k<-key(ch,NK8);keep<-!duplicated(k);e$target<-match(k,k[keep]);N[[t+1L]]<-ch[keep,]
    gate(all(abs(as.numeric(rowsum(e$mix,e$a))-1)<1e-10),"M08_GRAPH_MASS")
    P<-as.matrix(e[W8]);immediate<-rowsum(4*pn[e$origin,,drop=FALSE]*P*e$reward,e$a)
    lookup<-matrix(0L,nrow(n),length(ACT8));lookup[cbind(act$node,match(act$action,ACT8))]<-seq_len(nrow(act))
    feeweight<-4*pn[act$node,,drop=FALSE]*as.numeric(act$action=="probe")*gamma^(t-1)
    L[[t]]<-list(a=act,e=e,P=P,imm=immediate,lookup=lookup,feeweight=feeweight,
      probeedge=as.numeric(act$action[e$a]=="probe")*gamma^(t-1))
  }
  n<-N[[H+1L]];PN<-as.matrix(n[P8]);v<-setNames(c(d$tv$value,0,d$o$terminal_value),c(d$tv$state,"X","O"))[n$state]*gamma^H
  F<-cbind(v,as.numeric(startsWith(n$state,"E")),n$ever,as.numeric(n$state=="X"),as.numeric(n$state=="O"),n$probed)
  T<-do.call(cbind,lapply(1:6,function(i)4*PN*F[,i]))
  list(N=N,L=L,F=F,T=T,H=H,R=root$R,rootmix=rowMeans(root$R),family=family)
}
price8<-function(g,w,set,stopflag,fee){
  gate(length(w)==24&&all(is.finite(w)),"M08_PRICE_DOMAIN")
  v<-as.numeric(g$T%*%w);choice<-vector("list",g$H)
  for(t in g$H:1){
    x<-g$L[[t]]
    score<-as.numeric((x$imm-fee*x$feeweight)%*%w[1:4])+as.numeric(rowsum(x$e$mix*v[x$e$target],x$e$a))
    if(set=="truthful")score[x$a$action=="inaccurate_search"]<- -Inf
    if(stopflag=="off")score[x$a$action=="stop"]<- -Inf
    z<-matrix(c(-Inf,score)[x$lookup+1L],nrow(x$lookup),ncol(x$lookup))
    ix<-max.col(z,ties.method="first");ch<-x$lookup[cbind(seq_len(nrow(z)),ix)]
    gate(all(ch>0)&&all(is.finite(score[ch])),"M08_PRICE_ACTION")
    v<-score[ch];choice[[t]]<-ch
  }
  list(value=sum(g$rootmix*v),choice=choice)
}
eval8<-function(g,choice,fee){
  mass<-g$R;U<-numeric(4);rules<-list()
  for(t in seq_len(g$H)){
    n<-g$N[[t]];x<-g$L[[t]];active<-which(rowSums(mass)>0);a<-choice[[t]][active]
    gate(all(x$a$node[a]==active),"M08_POLICY_ACTION")
    rules[[t]]<-cbind(data.frame(t=t),setNames(n[active,NK8],c("state","node_cash","ever","used","probed","belief")),action=x$a$action[a])
    ix<-which(x$e$a%in%a);e<-x$e[ix,];M<-mass[e$origin,,drop=FALSE]*x$P[ix,,drop=FALSE]
    U<-U+colSums(M*(e$reward-fee*x$probeedge[ix]))
    mass<-matrix(0,nrow(g$N[[t+1L]]),4);ag<-rowsum(M,e$target);mass[as.integer(rownames(ag)),]<-ag
  }
  gate(close(colSums(mass),rep(1,4)),"M08_WORLD_MASS")
  v<-c(U+colSums(mass*g$F[,1]),unlist(lapply(2:6,function(i)colSums(mass*g$F[,i])),use.names=FALSE))
  gate(all(v[5:24]>=-1e-9&v[5:24]<=1+1e-9)&&all(v[13:16]<=v[9:12]+1e-9)&&
    all(v[5:8]+v[13:16]+v[17:20]<=1+1e-9),"M08_METRIC")
  list(v=setNames(v,MET8),rules=bind(rules))
}
