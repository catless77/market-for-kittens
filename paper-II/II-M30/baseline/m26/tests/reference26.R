source("baseline/m25/tests/reference25.R")
MET<-c(MET,"apply5")
# Independent model: original four-period rows are retained and lookup
# chooses the corresponding source period for each requested model time.
ref_period26<-function(ca,t)if(t<=4)t else if(ca$tail=="last")4L else 1L
ref_context26<-function(d,A,ca,path_ids){
 sc<-ca$scenario;w<-A$worlds[A$worlds$scenario==sc&A$worlds$path_id%in%path_ids,];K<-A$kernels[A$kernels$scenario==sc,]
 a<-readt("baseline/m11/config","dynamics");d$dyn<-as.list(a)
 for(k in c("H","outside_reward","train_tokens","bridge_net","bridge_reward"))d$dyn[[k]]<-ca[[k]]
 d$dyn$train_success<-w$train_success
 L<-lapply(seq_len(ca$H),function(t){
  j<-ref_period26(ca,t);q<-list()
  for(skill in 1:2)for(ac in c("basic","evidence")){
   x<-K[K$t==j&K$skill==skill_ref[skill]&K$action==ac,];m<-match(w$environment,x$environment);check(!anyNA(m),"REF26_KERNEL_KEY")
   for(col in c("hire","flag","reject","retain"))q[[paste(skill,ac,col)]]<-x[[col]][m]
  };q
 })
 q<-function(skill,ac,col,t)L[[t]][[paste(skill,ac,col)]]
 list(d=d,w=w,q=q,W=nrow(w),env=w$environment)
}
ref_extra26<-function(path){
 z<-strsplit(path,"/",fixed=TRUE)[[1]][-1];ap<-logical(5);first<-0L;pretrain<-prebuild<-bridge<-FALSE
 for(t in seq_along(z)){
  a<-strsplit(z[t],":",fixed=TRUE)[[1]][1]
  if(a=="bridge")bridge<-TRUE
  if(first==0L&&a%in%c("basic","evidence")){first<-t;ap[t]<-TRUE}
  if(first==0L){if(a=="train")pretrain<-TRUE;if(a=="build")prebuild<-TRUE}
 }
 as.numeric(c(ap[1:4],first==0,bridge,first>0&&pretrain,first>0&&prebuild,ap[5]))
}
ref_graph26<-function(d,A,ca,path_ids,mode){
  C<-ref_context26(d,A,ca,path_ids);d<-C$d;W<-C$W;H<-d$dyn$H
  root<-matrix(1,1,W);S<-list(matrix(c(1,1,0,ca$cash,0,0,0),1,7));B<-list(root/W);Paths<-list("root");G<-list()
  for(t in seq_len(H)){
    s<-S[[t]];bel<-B[[t]];paths<-Paths[[t]];cs<-bp<-rp<-paths1<-ix<-ai<-pr<-re<-orig<-ac<-list();count<-0L
    Q<-list(W=W,q=function(skill,ac,col)C$q(skill,ac,col,t))
    for(i in seq_len(nrow(s))){
      e<-ref_events(s[i,],d,Q,"none");if(ca$recovery=="disabled")e$recover<-NULL
      if(s[i,1]==1&&s[i,4]>=1){
        n<-s[i,];n[4]<-n[4]+ca$bridge_net;e$bridge<-list(list(label="bridge",p=rep(1,W),r=ca$bridge_reward,s=n))
      }
      for(a in names(e)){
        count<-count+1L;orig[[count]]<-i;ac[[count]]<-a
        for(j in e[[a]]){
          # Construct observable next history by independently splitting
          # outcome probability on the contemporaneous vacancy label.
          obs<-NA_integer_
          for(o in obs){
            p<-j$p;if(!is.na(o))p[C$J[,t+1]!=o]<-0
            q<-sum(bel[i,]*p);if(q==0)next
            k<-length(cs)+1L;cs[[k]]<-j$s;bp[[k]]<-bel[i,]*p/q;rp[[k]]<-p
            paths1[[k]]<-paste(paths[i],paste0(a,":",j$label,if(!is.na(o))paste0("@J",o)else""),sep="/");ix[[k]]<-i;ai[[k]]<-count;pr[[k]]<-q;re[[k]]<-d$dyn$discount^(t-1)*j$r
          }
        }
      }
    }
    S[[t+1]]<-do.call(rbind,cs);B[[t+1]]<-do.call(rbind,bp);Paths[[t+1]]<-unlist(paths1,use.names=FALSE)
    p<-unlist(pr);aidx<-unlist(ai);rew<-unlist(re);node<-unlist(orig);act<-unlist(ac)
    check(!anyDuplicated(Paths[[t+1]])&&all(abs(as.vector(rowsum(p,aidx))-1)<1e-10),"M15_REF_TREE_MASS")
    im<-rowsum(B[[t+1]]*(W*p*rew),aidx);lookup<-matrix(0L,nrow(s),length(ACTIONS));lookup[cbind(node,match(act,ACTIONS))]<-seq_along(act)
    G[[t]]<-list(node=node,action=act,aidx=aidx,origin=unlist(ix),pred=p,rew=rew,P=do.call(rbind,rp),im=im,lookup=lookup)
  }
  F<-t(vapply(seq_len(nrow(S[[H+1]])),function(i)c(ref_reward(S[[H+1]][i,],d),ref_extra26(Paths[[H+1]][i])),numeric(length(MET))))
  # Keep the reference posterior matrix and terminal features separately.
  # Pricing multiplies only nonzero metric weights, independent of production's
  # pre-expanded raw-likelihood terminal matrix.
  list(S=S,B=B,paths=Paths,G=G,F=F,root=root,H=H,W=W,env=C$env,mode=mode,worlds=C$w)
}
ref_replay15<-function(g,r,menu,transfer=FALSE){
  W<-g$W;mass<-g$root;U<-numeric(W);first<-matrix(0,W,length(ACTIONS),dimnames=list(NULL,paste0("first_",ACTIONS)))
  check(!anyDuplicated(keys(r,c("t","path"))),"M15_REF_RULE_DUP")
  for(t in seq_len(g$H)){
    z<-g$G[[t]];n<-g$S[[t]];path<-g$paths[[t]];ix<-which(rowSums(mass)>0);q<-r[r$t==t,]
    if(transfer&&!setequal(path[ix],q$path))return(NULL)
    check(setequal(path[ix],q$path),"M15_REF_RULE_COVERAGE")
    q<-q[match(path[ix],q$path),];s<-n[ix,,drop=FALSE]
    check(identical(q$status,status_ref[s[,1]])&&identical(q$skill,skill_ref[s[,2]])&&all(as.matrix(q[c("ready","node_cash","ever","used","probed")])==s[,3:7,drop=FALSE]),"M15_REF_RULE_STATE")
    check(all(q$action%in%ACTIONS)&&all(allowed_ref15(q$action,menu,t)),"M15_REF_RULE_ACTION")
    a<-z$lookup[cbind(ix,match(q$action,ACTIONS))];check(all(a>0),"M15_REF_RULE_AVAILABLE")
    if(t==1)for(i in seq_along(ix))first[,paste0("first_",q$action[i])]<-first[,paste0("first_",q$action[i])]+mass[ix[i],]
    j<-which(z$aidx%in%a);L<-mass[z$origin[j],,drop=FALSE]*z$P[j,,drop=FALSE];U<-U+colSums(L*z$rew[j])
    mass<-matrix(0,nrow(g$S[[t+1]]),W);mass[j,]<-L
  }
  check(all(abs(colSums(mass)-1)<1e-10)&&all(abs(rowSums(first)-1)<1e-10),"M15_REF_POLICY_MASS")
  v<-c(U+colSums(mass*g$F[,1]),unlist(lapply(2:ncol(g$F),function(j)colSums(mass*g$F[,j])),use.names=FALSE))
  m<-mat_ref(v,W);check(all(m[,-1]>=-1e-10&m[,-1]<=1+1e-10)&&all(abs(rowSums(m[,c("apply1","apply2","apply3","apply4","apply5","never_apply")])-1)<1e-9),"M15_REF_TIMING_MASS")
  list(v=v,first=first)
}
# Forward over every actual trajectory, independent of production's
# grouped monomial coefficients. For stochastic non-application actions
# derive conditional probabilities from the original primitives.
ref_full26<-function(g,b,r,ca,rule,sup,grouptrain,ret,rec){
 n<-length(b$ids);tr<-grouptrain[b$seq$group]*r$training;v<-matrix(0,n,6,dimnames=list(NULL,c("mass","E","D","U","X","R")))
 for(j in seq_len(nrow(sup))){
  q<-rule[rule$column==sup$column[j],];F<-g$F
  visit<-function(t,node,m,reward){
   if(t>ca$H){v<<-v+tcrossprod(m,c(1,F[node,2],F[node,3],reward+F[node,1],F[node,4],F[node,9]));return(invisible(NULL))}
   z<-g$G[[t]];path<-g$paths[[t]][node];a<-q$action[match(path,q$path)];check(length(a)==1&&!is.na(a),"REF26_RULE_TOTAL")
   ai<-z$lookup[node,match(a,ACTIONS)];check(length(ai)==1&&ai>0,"REF26_ACTION")
   skill<-g$S[[t]][node,2]
   for(e in which(z$aidx==ai)){
    label<-sub("^.*:","",g$paths[[t+1]][e])
    p<-if(a%in%c("basic","evidence"))b$P[[ref_period26(ca,t)]][[paste(skill_ref[skill],a,label)]] else if(a=="train")if(label=="success")tr else 1-tr else if(a=="work")if(label=="stay")ret[skill]*r$retention else 1-ret[skill]*r$retention else if(a=="recover")if(label=="grant")rec else 1-rec else 1
    check(length(p)%in%c(1,n)&&all(p>0&p<=1),"REF26_EVENT")
    visit(t+1,e,m*p,reward+z$rew[e])
   }
  }
  visit(1,1,rep(sup$lambda[j],n),0)
 }
 check(max(abs(v[,"mass"]-1))<1e-10,"REF26_FORWARD_MASS")
 v[,c("E","D","U","X","R"),drop=FALSE]
}
ref_ext26<-function(v)c(E=min(v[,"E"]),D=max(v[,"D"]),U=min(v[,"U"]),X=max(v[,"X"]),R=max(v[,"R"]))
