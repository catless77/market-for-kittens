Pnames<-paste0("p",1:4)
pkey<-function(P)do.call(paste,c(lapply(seq_len(ncol(P)),function(j)sprintf("%.17g",P[,j])),sep=","))
nodes7<-function(state,cash,ever,used,P){
  P<-as.matrix(P)
  data.frame(state=state,cash=cash,ever=as.integer(ever),used=as.integer(used),belief=pkey(P),setNames(as.data.frame(P),Pnames),check.names=FALSE)
}
nk7<-function(n)key(n,c("state","cash","ever","used","belief"))
# Build one reachable reference graph, including both recovery and inaccuracy.
# Restrict only in pricing. Wait is cheaper than search, so default availability
# does not depend on the truth restriction. Reference prior uniform on 4 worlds.
graph7<-function(d,ctx,z,cash){
  N<-list(nodes7(ctx$initial,cash,0,0,matrix(.25,1,4)));L<-list()
  gamma<-d$g$discount;H<-ctx$H
  evt<-split(z,key(z,c("t","state","action")))
  for(t in seq_len(H)){
    n<-N[[t]];pn<-as.matrix(n[Pnames]);aa<-ee<-cc<-list();last<-0L
    add<-function(ix,a,ev,forcezero=FALSE,use=FALSE){
      if(!length(ix))return(invisible(NULL))
      ac<-last+seq_along(ix);last<<-last+length(ix);aa[[length(aa)+1L]]<<-data.frame(node=ix,action=a)
      for(j in seq_len(nrow(ev))){
        prob<-as.numeric(ev[j,WORLDS]);B<-pn[ix,,drop=FALSE];joint<-sweep(B,2,prob,"*");pr<-rowSums(joint);good<-which(pr>0)
        if(!length(good))next
        O<-ix[good];B<-B[good,,drop=FALSE];joint<-joint[good,,drop=FALSE];pr<-pr[good]
        post<-joint/pr
        # Preserve belief exactly if the event has common probability on its support.
        qmin<-apply(ifelse(B>0,matrix(prob,nrow(B),4,byrow=TRUE),Inf),1,min)
        qmax<-apply(ifelse(B>0,matrix(prob,nrow(B),4,byrow=TRUE),-Inf),1,max)
        eq<-qmin==qmax
        if(any(eq))post[eq,]<-B[eq,,drop=FALSE]
        cnew<-if(forcezero)rep(0,length(O))else n$cash[O]+ev$cash_delta[j]
        state<-rep(ev$to[j],length(O));r<-rep(ev$reward[j],length(O));bad<-cnew<0
        cnew[bad]<-0;state[bad]<-"X";r[bad]<-r[bad]-d$l$distress_entry_loss
        eflag<-n$ever[O]|state=="X";u<-if(use)rep(1L,length(O))else n$used[O]
        cc[[length(cc)+1L]]<<-nodes7(state,cnew,eflag,u,post)
        ee[[length(ee)+1L]]<<-data.frame(a=ac[good],origin=O,mix=pr,reward=gamma^(t-1)*r,
             setNames(as.data.frame(matrix(prob,length(O),4,byrow=TRUE)),WORLDS))
      }
      invisible(NULL)
    }
    synthetic<-function(to,reward,delta,prob=rep(1,4)){
      cbind(data.frame(to=to,reward=reward,cash_delta=delta),setNames(as.data.frame(matrix(prob,1,4)),WORLDS))
    }
    for(s in unique(n$state)){
      ix<-which(n$state==s)
      if(s=="X"){
        add(ix,"distress",synthetic("X",-d$l$distress_flow,0),TRUE)
        eligible<-ix[n$used[ix]==0]
        q<-rep(d$bundles$recovery_success,each=2)
        add(eligible,"recover",rbind(synthetic("U0",-d$rec$attempt_loss,d$rec$grant_tokens,q),
                                     synthetic("X",-d$rec$attempt_loss,0,1-q)),FALSE,TRUE)
      }else if(startsWith(s,"E")){
        add(ix,"work",evt[[paste(t,s,"work",sep="|")]])
      }else{
        avail<-truth<-rep(FALSE,length(ix))
        for(a in c("wait","learn",search_actions)){
          ev<-evt[[paste(t,s,a,sep="|")]];gate(!is.null(ev),"M07_EVENT_MISSING")
          ok<-n$cash[ix]>=ev$upfront[1];avail<-avail|ok
          if(a!="inaccurate_search")truth<-truth|ok
          add(ix[ok],a,ev)
        }
        gate(identical(avail,truth),"M07_DEFAULT_MASK")
        add(ix[!avail],"default",synthetic("X",-d$l$distress_entry_loss,0),TRUE)
      }
    }
    act<-bind(aa);e<-bind(ee);ch<-bind(cc);k<-nk7(ch);keep<-!duplicated(k)
    e$target<-match(k,k[keep]);N[[t+1L]]<-ch[keep,]
    gate(all(abs(as.numeric(rowsum(e$mix,e$a))-1)<1e-10),"M07_GRAPH_MASS")
    P<-as.matrix(e[WORLDS])
    immediate<-rowsum(4*pn[e$origin,,drop=FALSE]*P*e$reward,e$a)
    L[[t]]<-list(a=act,e=e,P=P,imm=immediate,groups=factor(act$node,levels=seq_len(nrow(n))))
  }
  n<-N[[H+1L]];PN<-as.matrix(n[Pnames]);terminal<-setNames(c(d$tv$value,0),c(d$tv$state,"X"))[n$state]*gamma^H
  F<-cbind(terminal,as.numeric(startsWith(n$state,"E")),n$ever,as.numeric(n$state=="X"))
  T<-do.call(cbind,lapply(1:4,function(i)4*PN*F[,i]))
  list(N=N,L=L,F=F,T=T,H=H)
}
price7<-function(g,w,set,recovery){
  gate(length(w)==16&&all(is.finite(w)),"M07_PRICE_DOMAIN")
  v<-as.numeric(g$T%*%w);choice<-vector("list",g$H)
  for(t in g$H:1){
    x<-g$L[[t]]
    score<-as.numeric(x$imm%*%w[1:4])+as.numeric(rowsum(x$e$mix*v[x$e$target],x$e$a))
    if(set=="truthful")score[x$a$action=="inaccurate_search"]<- -Inf
    if(recovery=="off")score[x$a$action=="recover"]<- -Inf
    maxs<-as.numeric(tapply(score,x$groups,max))
    good<-which(score>=maxs[x$a$node]-1e-12);k<-good[!duplicated(x$a$node[good])]
    ch<-integer(length(maxs));ch[x$a$node[k]]<-k
    gate(all(ch>0)&&all(is.finite(maxs)),"M07_PRICE_CHOICE")
    v<-score[ch];choice[[t]]<-ch
  }
  list(value=v[1],choice=choice)
}
eval7<-function(g,choice){
  mass<-matrix(1,1,4);U<-numeric(4);rules<-list()
  for(t in seq_len(g$H)){
    n<-g$N[[t]];x<-g$L[[t]]
    active<-which(rowSums(mass)>0);a<-choice[[t]][active]
    gate(all(x$a$node[a]==active),"M07_POLICY_ACTION")
    rules[[t]]<-cbind(data.frame(t=t),setNames(n[active,c("state","cash","ever","used","belief")],c("state","node_cash","ever","used","belief")),action=x$a$action[a])
    ix<-which(x$e$a%in%a);e<-x$e[ix,]
    M<-mass[e$origin,,drop=FALSE]*x$P[ix,,drop=FALSE]
    U<-U+colSums(M*e$reward)
    mass<-matrix(0,nrow(g$N[[t+1L]]),4);ag<-rowsum(M,e$target)
    mass[as.integer(rownames(ag)),]<-ag
  }
  gate(close(colSums(mass),rep(1,4)),"M07_WORLD_MASS")
  v<-c(U+colSums(mass*g$F[,1]),colSums(mass*g$F[,2]),colSums(mass*g$F[,3]),colSums(mass*g$F[,4]))
  gate(all(v[5:16]>=-1e-9&v[5:16]<=1+1e-9)&&all(v[13:16]<=v[9:12]+1e-9)&&all(v[5:8]+v[13:16]<=1+1e-9),"M07_METRICS")
  list(v=setNames(v,MET7),rules=bind(rules))
}
