source("baseline/m15/R/design15.R")
source("baseline/m15/R/solve15.R")
FB16<-c("frozen","worker_first","firm_first")
FTOL16<-1e-8
read16<-function(){
  X<-read15();D<-rd11("config","feedback-contexts");F<-rd11("config","feedback")
  gate9(identical(D,X$D[X$D$panel=="base"&X$D$cash%in%c(2,6),])||identical(as.list(D),as.list(X$D[X$D$panel=="base"&X$D$cash%in%c(2,6),])),"M16_CONTEXT")
  gate9(identical(F$feedback_id,FB16)&&identical(F$order,c("none","worker_then_firm","firm_then_worker"))&&identical(F$trigger,c("never","first_vacancy_change","first_vacancy_change"))&&all(F$worker_moves==c(0,1,1)&F$firm_moves==c(0,1,1)),"M16_RULE")
  X$D<-D;X
}
# Same two-flow payoffs and resource costs as M10, with persistent M15 pass stress.
market16<-function(d,w,p,sc,Q){
  price<-d$p;g<-d$g;trm<-lapply(seq_len(nrow(g)),function(i){
    t<-terms11(d,d$worlds[d$worlds$world==w$source_world,],g[i,])
    lost<-(1-p$pass_scale)*t$pass;t$pass<-p$pass_scale*t$pass;t$flag<-t$flag+.25*lost
    rr<-t$retain;inc<-ACT11=="inaccurate";ev<-ACT11=="evidence"
    rr[inc]<-rr[ev]-w$source_lambda*(rr[ev]-rr[inc])
    prod<-d$t$productivity[match(TYPE11,d$t$type)]
    t$private_hire<-price$wage+price$discount*(rr*price$wage-(1-rr)*price$worker_separation)
    t$firm_hire<-prod-price$wage+price$discount*(rr*(prod-price$wage)-(1-rr)*price$firm_separation)
    t$effort[ev]<-d$slices$cost[1];t
  });qs<-lapply(trm,Q);memo<-new.env(parent=emptyenv())
  stage<-function(n,i,J){
    key<-paste(c(n,i,J),collapse=":");z<-get0(key,memo,inherits=FALSE);if(!is.null(z))return(z)
    s<-sc;s$vacancies<-J;t<-trm[[i]];q<-queue_row11(n,s,t,price,qs[[i]])
    pay<-rep(0,8);x<-n[ACTIVE9];pay[ACTIVE9]<-ifelse(x>0,(q$H*t$private_hire-q$F*price$worker_flag)/pmax(x,1)-t$effort,NA_real_)
    f<-sum(q$H*t$firm_hire-q$F*t$flagcost)-price$intake_cost*q$intake-t$eval_cost*sum(q$S)
    z<-list(pay=pay,firm=f,q=q);assign(key,z,memo);z
  }
  # Best positive same-type deviation evaluated in the neighbor profile.
  worker<-function(n,i,J){
    old<-stage(n,i,J)$pay;gain<-numeric();moves<-matrix(integer(),0,2)
    for(a in which(n>0))for(b in which(TYPE9==TYPE9[a]&seq_along(n)!=a)){
      nextn<-n;nextn[a]<-nextn[a]-1;nextn[b]<-nextn[b]+1
      gain<-c(gain,stage(nextn,i,J)$pay[b]-old[a]);moves<-rbind(moves,c(a,b))
    }
    best<-max(c(0,gain));if(best<=FTOL16)return(list(n=n,from="none",to="none",gain=0,residual=best))
    ix<-which(gain>=best-FTOL16&gain>FTOL16)[1];a<-moves[ix,1];b<-moves[ix,2];n[a]<-n[a]-1;n[b]<-n[b]+1
    list(n=n,from=C11[a],to=C11[b],gain=gain[ix],residual=best)
  }
  firm<-function(n,i,J){
    v<-vapply(seq_len(nrow(g)),function(k)stage(n,k,J)$firm,0.0);gain<-v-v[i];b<-max(gain)
    if(b<=FTOL16)return(list(i=i,gain=0,residual=b))
    j<-which(gain>=b-FTOL16&gain>FTOL16)[1];list(i=j,gain=gain[j],residual=b)
  }
  kernel<-function(n,i,J){
    t<-trm[[i]];bind9(lapply(c(2,3,6,7),function(a){
      nn<-n;nn[a]<-nn[a]+1;z<-stage(nn,i,J)$q;k<-match(a,ACTIVE9);h<-z$H[k]/nn[a];f<-z$F[k]/nn[a]
      gate9(h>=0&&f>=0&&h+f<=1+1e-12,"M16_KERNEL")
      data.frame(skill=TYPE9[a],action=ACT9[a],hire=h,flag=f,reject=1-h-f,retain=d$retain[match(TYPE9[a],c("L","H"))],screen=z$S[k]/nn[a],slots=z$slots,applications=z$apps,intake=z$intake)
    }))
  }
  list(worker=worker,firm=firm,kernel=kernel,stage=stage)
}
build16<-function(d,B,P,paths,scenarios){
  A<-build15(d,B,P,paths,scenarios);W<-K<-S<-list();Q<-cache11()
  for(sc in scenarios){
    s<-d$sc[d$sc$scenario==sc,];a<-B$base$worlds[B$base$worlds$scenario==sc,]
    for(j in seq_len(nrow(P)))for(i in seq_len(nrow(a))){
      p<-P[j,];w<-a[i,];m<-market16(d,w,p,s,Q);base<-paste(p$parameter_id,w$environment,sep=":")
      for(path in paths$path_id)for(f in FB16){
        old<-A$worlds[A$worlds$scenario==sc&A$worlds$base_environment==base&A$worlds$path_id==path,];env<-paste(f,old$environment,sep=":");old$environment<-env
        W[[length(W)+1]]<-cbind(old,feedback_id=f)
        n<-as.numeric(w[paste0("r_",C11)]);g<-match(w$source_regime,d$g$regime);Js<-A$demand$vacancies[A$demand$scenario==sc&A$demand$path_id==path];active<-FALSE
        for(t in 1:4){
          J<-Js[t];active<-active||J!=Js[1];start<-n;ig<-g;wf<-list(n=n,from="none",to="none",gain=0);ff<-list(i=g,gain=0)
          if(active&&f=="worker_first"){wf<-m$worker(n,g,J);n<-wf$n;ff<-m$firm(n,g,J);g<-ff$i}
          if(active&&f=="firm_first"){ff<-m$firm(n,g,J);g<-ff$i;wf<-m$worker(n,g,J);n<-wf$n}
          wr<-m$worker(n,g,J)$residual;fr<-m$firm(n,g,J)$residual
          gate9(all(n>=0)&&sum(n[1:4])==sum(start[1:4])&&sum(n[5:8])==sum(start[5:8])&&sum(abs(n-start))<=2,"M16_CONSERVATION")
          key<-data.frame(scenario=sc,environment=env,t=t,vacancies=J)
          S[[length(S)+1]]<-cbind(key,feedback_id=f,path_id=path,activated=active&&f!="frozen",initial_regime=d$g$regime[ig],regime=d$g$regime[g],
            worker_from=wf$from,worker_to=wf$to,worker_gain=wf$gain,firm_gain=ff$gain,worker_residual=wr,firm_residual=fr,
            stationary=wr<=FTOL16&&fr<=FTOL16,as.data.frame(as.list(setNames(start,paste0("before_",C11)))),as.data.frame(as.list(setNames(n,paste0("after_",C11)))))
          K[[length(K)+1]]<-cbind(key,m$kernel(n,g,J))
        }
      }
    }
  };list(demand=A$demand,worlds=bind9(W),kernels=bind9(K),trace=bind9(S))
}
subset16<-function(A,f,path=NULL){
  w<-A$worlds[A$worlds$feedback_id%in%f&(is.null(path)|A$worlds$path_id%in%path),]
  z<-paste(w$scenario,w$environment);list(worlds=w,demand=A$demand,kernels=A$kernels[paste(A$kernels$scenario,A$kernels$environment)%in%z,])
}
context16<-function(d,A,ca,path_ids){
  sc<-ca$scenario;w<-A$worlds[A$worlds$scenario==sc&A$worlds$path_id%in%path_ids,]
  z<-A$demand[A$demand$scenario==sc,];J<-sapply(1:4,function(t){q<-z[z$t==t,];q$vacancies[match(w$path_id,q$path_id)]})
  k<-A$kernels[A$kernels$scenario==sc,]
  a<-as.list(d$dyn);for(n in c("H","outside_reward","train_tokens","bridge_net","bridge_reward"))a[[n]]<-ca[[n]]
  a$train_success<-w$train_success
  kv<-function(t,skill,action,col){x<-k[k$t==t&k$skill==skill&k$action==action,];ix<-match(w$environment,x$environment);gate9(!anyNA(ix),"M16_KERNEL_LOOKUP");x[[col]][ix]}
  gate9(nrow(w)>0&&!anyNA(J)&&length(unique(J[,1]))==1,"M16_PATH_DOMAIN")
  list(a=a,w=w,J=J,kv=kv)
}
graph16<-function(d,A,ca,path_ids,mode){
  C<-context16(d,A,ca,path_ids);a<-C$a;W<-nrow(C$w);env<-C$w$environment;H<-a$H
  root<-root11(ca$cash,"none",rep(.5,W));N<-list(root$n);M<-list(root$L);G<-list();ev<-event11
  for(t in seq_len(H)){
    n<-N[[t]];L<-M[[t]];acts<-children<-likelihood<-edges<-list();last<-chlast<-0L
    obs<-if(mode=="current"&&t<H)sort(unique(C$J[,t+1]))else NA_integer_
    add<-function(ix,action,events){
      if(!length(ix))return(invisible(NULL))
      ac<-last+seq_along(ix);last<<-last+length(ix);acts[[length(acts)+1]]<<-data.frame(node=ix,action=action)
      for(e in events)for(o in obs){
        pro<-rep(e$p,length.out=W);if(!is.na(o))pro<-pro*as.numeric(C$J[,t+1]==o)
        joint<-sweep(L[ix,,drop=FALSE],2,pro,"*");good<-which(rowSums(joint)>0);if(!length(good))next
        j<-ix[good];q<-n[j,,drop=FALSE];label<-paste0(action,":",e$label,if(!is.na(o))paste0("@J",o)else"")
        q$path<-paste(q$path,label,sep="/");q$cash<-q$cash+e$cash
        for(k in c("status","skill","ready","used","probed"))if(!is.null(e[[k]]))q[[k]]<-rep(e[[k]],nrow(q))
        q$ever<-as.integer(q$ever==1|q$status=="X");gate9(all(q$cash>=0),"M15_NEG_CASH")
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
      ix<-which(n$status=="E"&n$skill==skill);r<-d$retain[match(skill,c("L","H"))]
      add(ix,"work",list(ev("stay",r,a$work_net,d$p$wage),ev("separate",1-r,a$work_net,d$p$wage-d$p$worker_separation,status="U")))
    }
    add(which(n$status=="O"),"outside",list(ev("outside",delta=a$outside_net,reward=a$outside_reward)))
    X<-which(n$status=="X");add(X,"distress",list(ev("distress",reward=-a$distress_loss)))
    add(X[n$used[X]==0],"recover",list(ev("grant",a$recovery_success,a$recovery_grant,-a$recovery_loss,status="U",used=1L),ev("fail",1-a$recovery_success,0,-a$recovery_loss,used=1L)))
    act<-bind9(acts);child<-bind9(children);P<-do.call(rbind,likelihood);ed<-bind9(edges)
    gate9(!anyDuplicated(child$path)&&nrow(P)==nrow(child)&&identical(ed$target,seq_len(nrow(P))),"M15_TREE_ID")
    mass<-rowsum(P,ed$a,reorder=TRUE);gate9(near9(as.vector(mass),as.vector(L[act$node,,drop=FALSE])),"M15_TREE_MASS")
    im<-rowsum(P*ed$reward,ed$a,reorder=TRUE);lookup<-matrix(0L,nrow(n),length(ACTION11));lookup[cbind(act$node,match(act$action,ACTION11))]<-seq_len(nrow(act))
    G[[t]]<-list(a=act,e=ed,im=im,lookup=lookup);N[[t+1]]<-child;M[[t+1]]<-P
  }
  n<-N[[H+1]];L<-M[[H+1]];term<-ifelse(n$status=="X",a$terminal_distress,ifelse(n$status=="O",a$terminal_outside,a$terminal_job*(n$status=="E")+a$terminal_skill*(n$skill=="H")+a$terminal_evidence*n$ready))*a$discount^H
  F<-cbind(term,as.numeric(n$status=="E"),n$ever,as.numeric(n$status=="X"),as.numeric(n$status=="O"),as.numeric(n$skill=="H"),n$ready,n$probed,n$used,extra15(n$path))
  T<-NULL;gate9(ncol(F)==length(MET11),"M15_METRICS")
  list(N=N,M=M,G=G,F=F,T=T,H=H,W=W,env=env,mode=mode,worlds=C$w)
}
price11<-function(g,w,menu){
  gate9(length(w)==g$W*length(MET11)&&all(is.finite(w)),"M15_PRICE_DOMAIN")
  v<-numeric(nrow(g$F));L<-g$M[[g$H+1]];for(k in seq_along(MET11)){ix<-which(w[(k-1)*g$W+seq_len(g$W)]!=0);if(length(ix))v<-v+g$F[,k]*as.vector(L[,ix,drop=FALSE]%*%w[(k-1)*g$W+ix])};choice<-vector("list",g$H)
  for(t in g$H:1){
    z<-g$G[[t]];ixu<-which(w[seq_len(g$W)]!=0);s<-(if(length(ixu))as.vector(z$im[,ixu,drop=FALSE]%*%w[ixu])else rep(0,nrow(z$a)))+as.vector(rowsum(v[z$e$target],z$e$a,reorder=TRUE));s[!allowed15(z$a$action,menu,t)]<- -Inf
    x<-matrix(c(-Inf,s)[z$lookup+1L],nrow(z$lookup),ncol(z$lookup));i<-max.col(x,ties.method="first");j<-z$lookup[cbind(seq_len(nrow(x)),i)]
    gate9(all(j>0)&&all(is.finite(s[j])),"M15_PRICE_ACTION");v<-s[j];choice[[t]]<-j
  };list(value=sum(v),choice=choice)
}
pools16<-function(D)bind9(lapply(seq_len(nrow(D)),function(i)tag11(D[i,"context_id",drop=FALSE],data.frame(information="hidden",group=c(FB16,"joint"),menu="flex"))))
