# Independent normalized-reference-probability tree (production stores raw
# conditional likelihood products). State encoded in a numeric array, not
# production's state-frame event overrides.
RSTATE<-c("status","skill","ready","cash","ever","used","probed") # U=1,E=2,O=3,X=4; L=1,H=2
status_ref<-c("U","E","O","X");skill_ref<-c("L","H")
ref_reward<-function(s,d){
  a<-d$dyn;v<-if(s[1]==4)a$terminal_distress else if(s[1]==3)a$terminal_outside else a$terminal_job*(s[1]==2)+a$terminal_skill*(s[2]==2)+a$terminal_evidence*s[3]
  c(v*a$discount^a$H,s[1]==2,s[5],s[1]==4,s[1]==3,s[2]==2,s[3],s[7],s[6])
}
ref_context<-function(d,B,sc){
  env<-B$worlds$environment[B$worlds$scenario==sc];K<-B$kernels[B$kernels$scenario==sc,]
  q<-function(skill,ac,col){x<-K[K$skill==skill_ref[skill]&K$action==ac,];x[[col]][match(env,x$environment)]}
  sig<-ifelse(q(1,"basic","hire")>=d$dyn$high_threshold,d$dyn$signal_accuracy,1-d$dyn$signal_accuracy)
  list(env=env,q=q,sig=sig,relative=ifelse(q(1,"basic","hire")>=mean(range(q(1,"basic","hire"))),d$dyn$signal_accuracy,1-d$dyn$signal_accuracy),W=length(env))
}
ref_events<-function(s,d,C,mode){
  a<-d$dyn;p<-d$payoff;W<-C$W;z<-list()
  # Local copy of original state, set explicit changed coordinates.
  k<-function(label,prob=1,reward=0,new=s){
    check(new[4]>=0,"REF_NEG_LIQUIDITY")
    list(label=label,p=rep(prob,length.out=W),r=reward,s=new)
  }
  if(s[1]==1){
    if(s[4]==0){n<-s;n[c(1,5)]<-c(4,1);z$default<-list(k("distress",reward=-a$default_loss,new=n));return(z)}
    n<-s;n[4]<-n[4]-1;z$wait<-list(k("wait",reward=a$wait_reward,new=n))
    if(s[2]==1&&s[4]>=a$train_tokens){
      n<-s;n[4]<-n[4]-a$train_tokens;m<-n;m[2]<-2
      z$train<-list(k("success",a$train_success,a$train_reward,m),k("fail",1-a$train_success,a$train_reward,n))
    }
    if(s[3]==0&&s[4]>=a$build_tokens){
      n<-s;n[3]<-1;n[4]<-n[4]-a$build_tokens;z$build<-list(k("ready",reward=a$build_reward,new=n))
    }
    for(ac in c("basic","evidence")){
      tokens<-if(ac=="basic")a$basic_tokens else a$evidence_tokens
      if(s[4]<tokens||(ac=="evidence"&&s[3]!=1))next
      n<-s;n[4]<-s[4]-tokens;m<-n;m[1]<-2
      cost<-if(ac=="basic")d$actions$effort[d$actions$action=="basic"]else d$slices$cost[1];r<-a$wait_reward-cost
      z[[ac]]<-list(k("hire",C$q(s[2],ac,"hire"),r,m),k("flag",C$q(s[2],ac,"flag"),r-p$worker_flag,n),k("reject",C$q(s[2],ac,"reject"),r,n))
    }
    if(startsWith(mode,"probe")&&s[7]==0){
      n<-s;n[4]<-n[4]-1;n[7]<-1;z$probe<-list(k("low",1-C$sig,a$wait_reward-a$probe_fee,n),k("high",C$sig,a$wait_reward-a$probe_fee,n))
    }
    if(s[4]>=a$stop_tokens){n<-s;n[1]<-3;n[4]<-n[4]-a$stop_tokens;z$stop<-list(k("exit",reward=a$stop_reward,new=n))}
  }else if(s[1]==2){
    n<-s;n[4]<-n[4]+a$work_net;m<-n;m[1]<-1;r<-C$q(s[2],"basic","retain")
    z$work<-list(k("stay",r,p$wage,n),k("separate",1-r,p$wage-p$worker_separation,m))
  }else if(s[1]==3){
    n<-s;n[4]<-n[4]+a$outside_net;z$outside<-list(k("outside",reward=a$outside_reward,new=n))
  }else{
    z$distress<-list(k("distress",reward=-a$distress_loss,new=s))
    if(s[6]==0){n<-s;n[6]<-1;m<-n;m[1]<-1;m[4]<-m[4]+a$recovery_grant
      z$recover<-list(k("grant",a$recovery_success,-a$recovery_loss,m),k("fail",1-a$recovery_success,-a$recovery_loss,n))}
  }
  z
}
ref_allowed<-function(ac,menu){
  if(menu=="full_no_exit")return(ac!="stop")
  if(menu=="full")return(rep(TRUE,length(ac)))
  !(ac%in%c("train",if(menu=="basic")c("build","evidence")else character()))
}
ref_graph11<-function(d,C,cash,mode){
  W<-C$W;H<-d$dyn$H;if(grepl("relative",mode))C$sig<-C$relative
  root<-if(startsWith(mode,"free"))rbind(1-C$sig,C$sig)else matrix(1,1,W)
  path<-if(startsWith(mode,"free"))c("root:low","root:high")else "root"
  keep<-rowSums(root)>0;root<-root[keep,,drop=FALSE];path<-path[keep]
  S<-list(matrix(c(1,1,0,cash,0,0,0),nrow(root),7,byrow=TRUE));B<-list(root/rowSums(root));Paths<-list(path);G<-list()
  for(t in seq_len(H)){
    s<-S[[t]];bel<-B[[t]];paths<-Paths[[t]]
    cs<-bp<-rp<-paths1<-ix<-ai<-pr<-re<-orig<-ac<-list();count<-0L
    # Explicit, independently enumerated action/observation expansion for
    # every state. Each child has a unique full history.
    for(i in seq_len(nrow(s))){
      e<-ref_events(s[i,],d,C,mode)
      for(a in names(e)){
        count<-count+1L;orig[[count]]<-i;ac[[count]]<-a
        for(j in e[[a]]){
          q<-sum(bel[i,]*j$p);if(q==0)next
          k<-length(cs)+1L;cs[[k]]<-j$s;bp[[k]]<-bel[i,]*j$p/q;rp[[k]]<-j$p
          paths1[[k]]<-paste(paths[i],paste0(a,":",j$label),sep="/");ix[[k]]<-i;ai[[k]]<-count;pr[[k]]<-q;re[[k]]<-d$dyn$discount^(t-1)*j$r
        }
      }
    }
    S[[t+1]]<-do.call(rbind,cs);B[[t+1]]<-do.call(rbind,bp);Paths[[t+1]]<-unlist(paths1,use.names=FALSE)
    p<-unlist(pr);aidx<-unlist(ai);rew<-unlist(re);node<-unlist(orig);act<-unlist(ac)
    check(!anyDuplicated(Paths[[t+1]])&&all(abs(as.vector(rowsum(p,aidx))-1)<1e-10),"REF_TREE_MASS")
    im<-rowsum(B[[t+1]]*(W*p*rew),aidx)
    # Matrix groups are independently formed by origin; no production action
    # lookup or raw conditional-likelihood products participate in pricing.
    lookup<-matrix(0L,nrow(s),length(ACTIONS));lookup[cbind(node,match(act,ACTIONS))]<-seq_along(act)
    G[[t]]<-list(node=node,action=act,aidx=aidx,origin=unlist(ix),pred=p,rew=rew,P=do.call(rbind,rp),im=im,lookup=lookup)
  }
  F<-t(vapply(seq_len(nrow(S[[H+1]])),function(i)ref_reward(S[[H+1]][i,],d),numeric(length(MET))))
  T<-do.call(cbind,lapply(seq_len(ncol(F)),function(j)W*B[[H+1]]*F[,j]))
  list(S=S,B=B,paths=Paths,G=G,F=F,T=T,root=root,H=H,W=W,env=C$env,mode=mode)
}
ref_price11<-function(g,w,menu){
  v<-as.vector(g$T%*%w)
  for(t in g$H:1){
    z<-g$G[[t]];c<-as.vector(z$im%*%w[seq_len(g$W)])+as.vector(rowsum(v*z$pred,z$aidx))
    c[!ref_allowed(z$action,menu)]<- -Inf
    # Explicit max over groups (not production max.col/selected action).
    v<-apply(matrix(c(-Inf,c)[z$lookup+1],nrow(z$lookup),ncol(z$lookup)),1,max)
    check(all(is.finite(v)),"REF_PRICE")
  }
  sum(v*rowMeans(g$root))
}
ref_replay11<-function(g,r,menu){
  W<-g$W;mass<-g$root;U<-numeric(W);first<-matrix(0,W,length(ACTIONS),dimnames=list(NULL,paste0("first_",ACTIONS)))
  check(!anyDuplicated(keys(r,c("t","path"))),"REF_RULE_DUPLICATE")
  for(t in seq_len(g$H)){
    z<-g$G[[t]];n<-g$S[[t]];path<-g$paths[[t]];ix<-which(rowSums(mass)>0)
    q<-r[r$t==t,];check(setequal(path[ix],q$path),"REF_RULE_COVERAGE")
    q<-q[match(path[ix],q$path),];s<-n[ix,,drop=FALSE]
    check(identical(q$status,status_ref[s[,1]])&&identical(q$skill,skill_ref[s[,2]])&&all(as.matrix(q[c("ready","node_cash","ever","used","probed")])==s[,3:7,drop=FALSE]),"REF_RULE_STATE")
    check(all(q$action%in%ACTIONS)&&all(ref_allowed(q$action,menu)),"REF_RULE_ACTION")
    a<-z$lookup[cbind(ix,match(q$action,ACTIONS))];check(all(a>0),"REF_RULE_AVAILABLE")
    if(t==1)for(i in seq_along(ix))first[,paste0("first_",q$action[i])]<-first[,paste0("first_",q$action[i])]+mass[ix[i],]
    j<-which(z$aidx%in%a);L<-mass[z$origin[j],,drop=FALSE]*z$P[j,,drop=FALSE]
    U<-U+colSums(L*z$rew[j])
    # Allocate the actual next-layer size, not the terminal count.
    mass<-matrix(0,nrow(g$S[[t+1]]),W);mass[j,]<-L
  }
  check(all(abs(colSums(mass)-1)<1e-10)&&all(abs(rowSums(first)-1)<1e-10),"REF_POLICY_MASS")
  v<-c(U+colSums(mass*g$F[,1]),unlist(lapply(2:ncol(g$F),function(j)colSums(mass*g$F[,j])),use.names=FALSE))
  list(v=v,first=first)
}
