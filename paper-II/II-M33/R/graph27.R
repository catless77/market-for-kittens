graph27<-function(d,A,ca,path_ids,mode){
  C<-context16(d,A,ca,path_ids);a<-C$a;W<-nrow(C$w);env<-C$w$environment;H<-a$H
  gate9(mode=="hidden"&&ca$rho>0&&ca$rho<=1,"M27_DOMAIN");root<-root11(ca$cash,"none",rep(.5,W));root$n$spell<-0L;root$n$first_hire<-0L;root$n$career_periods<-0L;N<-list(root$n);M<-list(root$L);G<-list();ev<-event11
  for(t in seq_len(H)){
    n<-N[[t]];L<-M[[t]];acts<-children<-likelihood<-edges<-list();last<-chlast<-0L
    obs<-if(mode=="current"&&t<H)sort(unique(C$J[,t+1]))else NA_integer_
    add<-function(ix,action,events){
      if(!length(ix))return(invisible(NULL))
      ac<-last+seq_along(ix);last<<-last+length(ix);acts[[length(acts)+1]]<<-data.frame(node=ix,action=action)
      for(e in events)for(o in obs){
        pro<-rep(e$p,length.out=W);if(!is.na(o))pro<-pro*as.numeric(C$J[,t+1]==o)
        if(action%in%c("basic","evidence")){
          h<-C$kv(t,n$skill[ix[1]],action,"hire");f<-ca$rho^n$spell[ix]
          gate9(length(unique(n$skill[ix]))==1,"M27_SKILL_GROUP")
          prob<-if(e$label=="hire")outer(f,h)else if(e$label=="reject")matrix(pro,length(ix),W,byrow=TRUE)+outer(1-f,h)else matrix(pro,length(ix),W,byrow=TRUE)
          gate9(all(prob>0&prob<1),"M27_APPLICATION_DOMAIN")
          joint<-L[ix,,drop=FALSE]*prob
        }else joint<-sweep(L[ix,,drop=FALSE],2,pro,"*")
        good<-which(rowSums(joint)>0);if(!length(good))next
        j<-ix[good];q<-n[j,,drop=FALSE];label<-paste0(action,":",e$label,if(!is.na(o))paste0("@J",o)else"")
        q$path<-paste(q$path,label,sep="/");q$cash<-q$cash+e$cash
        for(k in c("status","skill","ready","used","probed"))if(!is.null(e[[k]]))q[[k]]<-rep(e[[k]],nrow(q))
        q$ever<-as.integer(q$ever==1|q$status=="X")
        q$first_hire<-as.integer(ifelse(q$first_hire==0L&q$status=="E",t,q$first_hire))
        q$career_periods<-as.integer(q$career_periods+(q$status=="E"))
        q$spell<-as.integer(ifelse(q$status=="E",0,q$spell+1L))
        gate9(all(q$cash>=0),"M15_NEG_CASH")
        children[[length(children)+1]]<<-q;likelihood[[length(likelihood)+1]]<<-joint[good,,drop=FALSE]
        target<-chlast+seq_along(good);chlast<<-chlast+length(good)
        edges[[length(edges)+1]]<<-data.frame(a=ac[good],target=target,reward=rep(a$discount^(t-1)*e$r,length(good)),label=label)
      }
    }
    U<-which(n$status=="U")
    add(U[n$cash[U]>=1],"wait",list(ev("wait",delta=-1,reward=a$wait_reward)))
    add(U[n$cash[U]>=a$train_tokens&n$skill[U]=="L"],"train",list(ev("success",a$train_success,-a$train_tokens,a$train_reward,skill="H"),ev("fail",1-a$train_success,-a$train_tokens,a$train_reward)))
    add(U[n$cash[U]>=a$build_tokens&n$ready[U]==0],"build",list(ev("ready",delta=-a$build_tokens,reward=a$build_reward,ready=1L)))
    for(skill in c("L","H"))for(ac in c("basic","evidence")){
      cost<-if(ac=="basic")d$a$effort[d$a$action=="basic"]else d$slices$cost[1];tokens<-if(ac=="basic")a$basic_tokens else a$evidence_tokens
      ix<-U[n$skill[U]==skill&n$cash[U]>=tokens&(ac=="basic"|n$ready[U]==1)];rw<-a$wait_reward-cost
      add(ix,ac,list(ev("hire",C$kv(t,skill,ac,"hire"),-tokens,rw,status="E"),ev("flag",C$kv(t,skill,ac,"flag"),-tokens,rw-d$p$worker_flag),ev("reject",C$kv(t,skill,ac,"reject"),-tokens,rw)))
    }
    add(U[n$cash[U]>=a$stop_tokens],"stop",list(ev("exit",delta=-a$stop_tokens,reward=a$stop_reward,status="O")))
    add(U[n$cash[U]>=1],"bridge",list(ev("bridge",delta=a$bridge_net,reward=a$bridge_reward)))
    add(U[n$cash[U]==0],"default",list(ev("distress",reward=-a$default_loss,status="X")))
    for(skill in c("L","H")){
      ix<-which(n$status=="E"&n$skill==skill);r<-d$retain[match(skill,c("L","H"))]*C$w$retention_factor
      add(ix,"work",list(ev("stay",r,a$work_net,d$p$wage),ev("separate",1-r,a$work_net,d$p$wage-d$p$worker_separation,status="U")))
    }
    add(which(n$status=="O"),"outside",list(ev("outside",delta=a$outside_net,reward=a$outside_reward)))
    X<-which(n$status=="X");add(X,"distress",list(ev("distress",reward=-a$distress_loss)))
    add(X[n$used[X]==0&ca$recovery=="enabled"],"recover",list(ev("grant",a$recovery_success,a$recovery_grant,-a$recovery_loss,status="U",used=1L),ev("fail",1-a$recovery_success,0,-a$recovery_loss,used=1L)))
    act<-bind9(acts);child<-bind9(children);P<-do.call(rbind,likelihood);ed<-bind9(edges)
    gate9(!anyDuplicated(child$path)&&nrow(P)==nrow(child)&&identical(ed$target,seq_len(nrow(P))),"M15_TREE_ID")
    mass<-rowsum(P,ed$a,reorder=TRUE);gate9(near9(as.vector(mass),as.vector(L[act$node,,drop=FALSE])),"M15_TREE_MASS")
    im<-rowsum(P*ed$reward,ed$a,reorder=TRUE);lookup<-matrix(0L,nrow(n),length(ACTION11));lookup[cbind(act$node,match(act$action,ACTION11))]<-seq_len(nrow(act))
    G[[t]]<-list(a=act,e=ed,im=im,lookup=lookup);N[[t+1]]<-child;M[[t+1]]<-P
  }
  n<-N[[H+1]];L<-M[[H+1]];term<-ifelse(n$status=="X",a$terminal_distress,ifelse(n$status=="O",a$terminal_outside,a$terminal_job*(n$status=="E")+a$terminal_skill*(n$skill=="H")+a$terminal_evidence*n$ready))*a$discount^H
  F<-cbind(term,as.numeric(n$status=="E"),n$ever,as.numeric(n$status=="X"),as.numeric(n$status=="O"),as.numeric(n$skill=="H"),n$ready,n$probed,n$used,extra26(n$path),
      as.numeric(n$first_hire>0),n$career_periods/H,ifelse(n$first_hire>0,(H+1-n$first_hire)/H,0),
      as.numeric(n$first_hire>0&n$status!="E"))
  gate9(all(F[,match("C",MET11)]<=F[,match("T",MET11)]+1e-12&F[,match("T",MET11)]<=F[,match("J",MET11)]&F[,match("E",MET11)]<=F[,match("J",MET11)]),"M27_ENDPOINT_ORDER")
  T<-NULL;gate9(ncol(F)==length(MET11),"M15_METRICS")
  list(N=N,M=M,G=G,F=F,T=T,H=H,W=W,env=env,mode=mode,worlds=C$w)
}
