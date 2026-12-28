source("baseline/m14/R/frontier.R")
# These are new optional diagnostics and actions; immutable predecessors remain untouched.
MET11<-c(MET11,"apply1","apply2","apply3","apply4","never_apply","bridge_ever","train_before","build_before")
ACTION11<-c(ACTION11,"bridge")
MENUS15<-c("legacy","flex","enter_now","prepare_first","bridge_first","wait_first","exit_first","no_exit")
EPS15<-1e-6
read15<-function(){
  X<-read14();D<-read.csv("config/timing.csv",stringsAsFactors=FALSE);Pth<-read.csv("config/paths.csv",stringsAsFactors=FALSE)
  gate9(nrow(D)==12&&identical(D$context_id,sprintf("k%03d",1:12))&&all(D$scenario%in%X$d$sc$scenario)&&all(D$cash%in%c(2,4,6))&&all(D$H==4&D$outside_reward==.18&D$train_tokens==2)&&all(D$panel%in%c("base","weak_bridge"))&&all(D$bridge_net%in%0:1)&&all(D$bridge_reward%in%c(.03,.12)),"M15_DESIGN")
  gate9(identical(Pth$path_id,c("flat","early","late_deep","middle","pulse"))&&all(as.matrix(Pth[-1])==matrix(as.integer(c(0,0,0,0,0,0,-1,0,0,-1,0,-1,0,-1,0,0,-1,-2,-1,-1)),5,4)),"M15_PATHS")
  list(d=X$d,D=D,P=X$P,paths=Pth,old=X$D)
}
# Recompute the exact tagged queue for each distinct vacancy level, using
# the frozen original strategic source, same rivals, same screening budget,
# and persistent pass scale. No re-equilibration after contraction.
build15<-function(d,B,P,paths,scenarios){
  J<-list();K<-list();W<-list();Q<-cache11()
  for(sc in scenarios){
    s<-d$sc[d$sc$scenario==sc,];a<-B$base$worlds[B$base$worlds$scenario==sc,]
    v<-pmax(0,s$vacancies+as.matrix(paths[-1]));dim(v)<-c(nrow(paths),4)
    for(i in seq_len(nrow(paths)))for(t in 1:4)J[[length(J)+1]]<-data.frame(scenario=sc,path_id=paths$path_id[i],t=t,vacancies=v[i,t],budget=s$budget)
    for(j in seq_len(nrow(P))){
      p<-P[j,]
      for(i in seq_len(nrow(a))){
        w<-a[i,];trm<-terms11(d,d$worlds[d$worlds$world==w$source_world,],d$g[d$g$regime==w$source_regime,])
        lost<-(1-p$pass_scale)*trm$pass;trm$pass<-p$pass_scale*trm$pass;trm$flag<-trm$flag+.25*lost
        gate9(prob9(trm$pass)&&prob9(trm$flag)&&all(trm$pass+trm$flag<=1+1e-12),"M15_SCREEN")
        r<-as.numeric(w[paste0("r_",C11)]);q<-Q(trm);base<-paste(p$parameter_id,w$environment,sep=":")
        for(level in sort(unique(as.vector(v))))for(ac in c(2,3,6,7)){
          nn<-r;nn[ac]<-nn[ac]+1;z<-s;z$vacancies<-level
          ans<-queue_row11(nn,z,trm,d$p,q);k<-match(ac,ACTIVE9);h<-ans$H[k]/nn[ac];f<-ans$F[k]/nn[ac]
          gate9(h>=0&&f>=0&&h+f<=1+1e-12,"M15_QUEUE_MASS")
          K[[length(K)+1]]<-data.frame(scenario=sc,base_environment=base,vacancies=level,skill=TYPE9[ac],action=if(ACT9[ac]=="basic")"basic"else"evidence",hire=h,flag=f,reject=1-h-f,retain=d$retain[match(TYPE9[ac],c("L","H"))],screen=ans$S[k]/nn[ac],slots=ans$slots,applications=ans$apps,intake=ans$intake)
        }
        for(k in seq_len(nrow(paths)))W[[length(W)+1]]<-data.frame(scenario=sc,environment=paste(paths$path_id[k],base,sep=":"),base_environment=base,path_id=paths$path_id[k],parameter_id=p$parameter_id,train_success=p$train_success,pass_scale=p$pass_scale,source_environment=w$environment)
      }
    }
  }
  list(demand=bind9(J),kernels=bind9(K),worlds=bind9(W))
}
context15<-function(d,A,ca,path_ids){
  sc<-ca$scenario;w<-A$worlds[A$worlds$scenario==sc&A$worlds$path_id%in%path_ids,]
  z<-A$demand[A$demand$scenario==sc,];J<-sapply(1:4,function(t){q<-z[z$t==t,];q$vacancies[match(w$path_id,q$path_id)]})
  k<-A$kernels[A$kernels$scenario==sc,]
  a<-as.list(d$dyn);for(n in c("H","outside_reward","train_tokens","bridge_net","bridge_reward"))a[[n]]<-ca[[n]]
  a$train_success<-w$train_success
  kv<-function(t,skill,action,col){x<-k[k$skill==skill&k$action==action,];x[[col]][match(paste(w$base_environment,J[,t]),paste(x$base_environment,x$vacancies))]}
  gate9(!anyNA(J)&&length(unique(J[,1]))==1,"M15_PATH_DOMAIN")
  list(a=a,w=w,J=J,kv=kv)
}
# Production history tree. At a public-current-capacity regime, append
# the deterministic next-period vacancy observation to each action outcome;
# retain only the worlds consistent with that observation. No future signal.
extra15<-function(paths){
  a<-strsplit(paths,"/",fixed=TRUE);res<-t(vapply(a,function(z){
    z<-sub(":.*","",z[-1]);at<-which(z%in%c("basic","evidence"));first<-if(length(at))at[1]else 5L
    before<-if(first<=4&&first>1)z[seq_len(first-1)]else character()
    c(as.numeric(seq_len(5)==first),as.numeric("bridge"%in%z),as.numeric("train"%in%before),as.numeric("build"%in%before))
  },numeric(8)));res
}
graph15<-function(d,A,ca,path_ids,mode){
  C<-context15(d,A,ca,path_ids);a<-C$a;W<-nrow(C$w);env<-C$w$environment;H<-a$H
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
  T<-do.call(cbind,lapply(seq_len(ncol(F)),function(j)L*F[,j]));gate9(ncol(F)==length(MET11),"M15_METRICS")
  list(N=N,M=M,G=G,F=F,T=T,H=H,W=W,env=env,mode=mode,worlds=C$w)
}
allowed15<-function(ac,menu,t){
  if(menu=="legacy")return(ac!="bridge")
  if(menu=="no_exit")return(ac!="stop")
  if(t>1||menu=="flex")return(rep(TRUE,length(ac)))
  ac%in%switch(menu,enter_now="basic",prepare_first=c("build","train"),bridge_first="bridge",wait_first="wait",exit_first="stop",stop("M15_BAD_MENU"))
}
# Use M11's exact deterministic pricing/replay structure with time-dependent
# root action masks. All subsequent actions remain adaptive.
price11<-function(g,w,menu){
  gate9(length(w)==g$W*length(MET11)&&all(is.finite(w)),"M15_PRICE_DOMAIN")
  v<-as.vector(g$T%*%w);choice<-vector("list",g$H)
  for(t in g$H:1){
    z<-g$G[[t]];s<-as.vector(z$im%*%w[seq_len(g$W)])+as.vector(rowsum(v[z$e$target],z$e$a,reorder=TRUE));s[!allowed15(z$a$action,menu,t)]<- -Inf
    x<-matrix(c(-Inf,s)[z$lookup+1L],nrow(z$lookup),ncol(z$lookup));i<-max.col(x,ties.method="first");j<-z$lookup[cbind(seq_len(nrow(x)),i)]
    gate9(all(j>0)&&all(is.finite(s[j])),"M15_PRICE_ACTION");v<-s[j];choice[[t]]<-j
  };list(value=sum(v),choice=choice)
}
eval11<-function(g,ch,menu){
  active<-seq_len(nrow(g$N[[1]]));U<-numeric(g$W);I<-matrix(0,g$W,length(ACTION11),dimnames=list(NULL,paste0("first_",ACTION11)));rules<-list()
  for(t in seq_len(g$H)){
    z<-g$G[[t]];ix<-ch[[t]][active];ac<-z$a$action[ix];gate9(all(z$a$node[ix]==active)&&all(allowed15(ac,menu,t)),"M15_POLICY")
    if(t==1)for(i in seq_along(active))I[,paste0("first_",ac[i])]<-I[,paste0("first_",ac[i])]+g$M[[1]][active[i],]
    state<-g$N[[t]][active,];names(state)[names(state)=="cash"]<-"node_cash";rules[[t]]<-cbind(data.frame(t=t),state,action=ac)
    U<-U+colSums(z$im[ix,,drop=FALSE]);active<-z$e$target[z$e$a%in%ix]
  }
  L<-g$M[[g$H+1]][active,,drop=FALSE];F<-g$F[active,,drop=FALSE];gate9(near9(colSums(L),rep(1,g$W))&&near9(rowSums(I),rep(1,g$W)),"M15_POLICY_MASS")
  v<-c(U+colSums(L*F[,1]),unlist(lapply(2:ncol(F),function(j)colSums(L*F[,j])),use.names=FALSE));m<-matrix11(v,g)
  gate9(all(m[,-1]>=-1e-10&m[,-1]<=1+1e-10)&&all(abs(rowSums(m[,c("apply1","apply2","apply3","apply4","never_apply")])-1)<1e-9),"M15_TIMING_MASS")
  list(v=v,first=I,rules=bind9(rules))
}
