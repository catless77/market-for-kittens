source("baseline/m26/tests/reference26.R")
MET<-c(MET,"J","C","T","L")
RMET27<-c("E","J","C","T","D","U","X","R","L")
RMIN27<-c("E","J","C","T","U")
ROUT27<-c("E","J","C","T")
# Derive endpoints by inspecting the complete public outcome history,
# not the production counters or endpoint construction.
ref_endpoint27<-function(path,H){
 e<-strsplit(path,"/",fixed=TRUE)[[1]][-1]
 hired<-which(endsWith(e,":hire"))
 endcareer<-endsWith(e,":hire")|e=="work:stay"
 first<-if(length(hired))hired[1]else H+1
 c(as.numeric(first<=H),sum(endcareer)/H,(H+1-first)/H,as.numeric(first<=H&&!endcareer[H]))
}
ref_ext27<-function(v)setNames(vapply(RMET27,function(k)if(k%in%RMIN27)min(v[,k])else max(v[,k]),0.0),RMET27)
ref_weights27<-function(q)setNames(as.numeric(q[paste0("weight_",c(ROUT27,"U"))]),c(ROUT27,"U"))
ref_graph27<-function(d,A,ca,path_ids,mode){
  C<-ref_context26(d,A,ca,path_ids);d<-C$d;W<-C$W;H<-d$dyn$H
  root<-matrix(1,1,W);S<-list(matrix(c(1,1,0,ca$cash,0,0,0,0,0,0),1,10));B<-list(root/W);Paths<-list("root");G<-list()
  for(t in seq_len(H)){
    s<-S[[t]];bel<-B[[t]];paths<-Paths[[t]];cs<-bp<-rp<-paths1<-ix<-ai<-pr<-re<-orig<-ac<-list();count<-0L
    Q<-list(W=W,q=function(skill,ac,col)C$q(skill,ac,col,t))
    for(i in seq_len(nrow(s))){
      e<-ref_events(s[i,1:7],d,Q,"none");if(ca$recovery=="disabled")e$recover<-NULL
      if(s[i,1]==1&&s[i,4]>=1){
        n<-s[i,1:7];n[4]<-n[4]+ca$bridge_net;e$bridge<-list(list(label="bridge",p=rep(1,W),r=ca$bridge_reward,s=n))
      }
      for(a in names(e)){
        count<-count+1L;orig[[count]]<-i;ac[[count]]<-a
        for(j in e[[a]]){
          # Construct observable next history by independently splitting
          # outcome probability on the contemporaneous vacancy label.
          obs<-NA_integer_
          for(o in obs){
            p<-j$p
            if(a%in%c("basic","evidence")){
              h<-C$q(s[i,2],a,"hire",t);factor<-ca$rho^s[i,8];if(j$label=="hire")p<-h*factor
              if(j$label=="reject")p<-p+h*(1-factor)
            }
            q<-sum(bel[i,]*p);if(q==0)next
            k<-length(cs)+1L;endE<-j$s[1]==2;first<-s[i,9];if(first==0&&endE)first<-t
            cs[[k]]<-c(j$s,if(endE)0 else s[i,8]+1,first,s[i,10]+endE);bp[[k]]<-bel[i,]*p/q;rp[[k]]<-p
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
  F<-t(vapply(seq_len(nrow(S[[H+1]])),function(i)c(ref_reward(S[[H+1]][i,],d),ref_extra26(Paths[[H+1]][i]),ref_endpoint27(Paths[[H+1]][i],H)),numeric(length(MET))))
  check(all(F[,match("J",MET)]==as.numeric(S[[H+1]][,9]>0))&&all(abs(F[,match("C",MET)]-S[[H+1]][,10]/H)<1e-12),"REF27_PATH_COUNTER")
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
    check(all(as.matrix(q[c("spell","first_hire","career_periods")])==s[,8:10,drop=FALSE]),"REF27_RULE_DURATION_STATE")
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
ref_full27<-function(g,b,r,ca,rule,sup,grouptrain,ret,rec){
 n<-length(b$ids);tr<-grouptrain[b$seq$group]*r$training
 # Sparse direct forward accumulation: each terminal path contributes
 # to individual endpoint vectors. No grouping or monomial reuse.
 acc<-new.env(parent=emptyenv());for(k in c("mass",RMET27))acc[[k]]<-numeric(n)
 for(j in seq_len(nrow(sup))){
  q<-rule[rule$column==sup$column[j],];F<-g$F
  visit<-function(t,node,m,reward){
   if(t>ca$H){
    end<-F[node,match(RMET27,MET)];end[match("U",RMET27)]<-end[match("U",RMET27)]+reward
    acc$mass<-acc$mass+m
    for(i in which(end!=0)){k<-RMET27[i];acc[[k]]<-acc[[k]]+if(end[i]==1)m else m*end[i]}
    return(invisible(NULL))
   }
   z<-g$G[[t]];path<-g$paths[[t]][node];a<-q$action[match(path,q$path)];check(length(a)==1&&!is.na(a),"REF26_RULE_TOTAL")
   ai<-z$lookup[node,match(a,ACTIONS)];check(length(ai)==1&&ai>0,"REF26_ACTION")
   skill<-g$S[[t]][node,2]
   for(e in which(z$aidx==ai)){
    label<-sub("^.*:","",g$paths[[t+1]][e])
    p<-if(a%in%c("basic","evidence"))b$P[[ref_period26(ca,t)]][[paste(skill_ref[skill],a,label)]] else if(a=="train")if(label=="success")tr else 1-tr else if(a=="work")if(label=="stay")ret[skill]*r$retention else 1-ret[skill]*r$retention else if(a=="recover")if(label=="grant")rec else 1-rec else 1
    if(a%in%c("basic","evidence")){
      h<-b$P[[ref_period26(ca,t)]][[paste(skill_ref[skill],a,"hire")]]
      factor<-ca$rho^g$S[[t]][node,8];if(label=="hire")p<-p*factor
      if(label=="reject")p<-p+h*(1-factor)
    }
    check(length(p)%in%c(1,n)&&all(p>0&p<=1),"REF26_EVENT")
    visit(t+1,e,m*p,reward+z$rew[e])
   }
  }
  visit(1,1,rep(sup$lambda[j],n),0)
 }
 check(max(abs(acc$mass-1))<1e-10,"REF26_FORWARD_MASS")
 z<-do.call(cbind,lapply(RMET27,function(k)acc[[k]]));colnames(z)<-RMET27
 check(max(abs(z[,"J"]-z[,"E"]-z[,"L"]))<1e-10&&all(z[,"C"]<=z[,"T"]+1e-10&z[,"T"]<=z[,"J"]+1e-10),"REF27_FORWARD_ENDPOINTS")
 z
}
ref_master27<-function(g,s,sup,rule,du,first,a){
 check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-10&&setequal(rule$column,sup$column),"REF27_SUPPORT")
 z<-lapply(sup$column,function(c)ref_replay15(g,rule[rule$column==c,],"flex"))
 v<-Reduce("+",Map(function(a,l)a$v*l,z,sup$lambda));m<-mat_ref(v,g$W)
 f<-Reduce("+",Map(function(a,l)a$first*l,z,sup$lambda))
 check(nrow(first)==length(ACTIONS)&&setequal(first$action,ACTIONS)&&near_ref(first$probability,as.numeric(f[1,match(paste0("first_",first$action),colnames(f))]),1e-9),"REF27_FIRST")
 G<-ref_ext27(m)
 check(near_ref(as.numeric(s[paste0("restricted_",RMET27)]),G,1e-8)&&G["D"]<=s$cap+1e-8,"REF27_RESTRICTED_PRIMAL")
 lo<-sum(a*G[names(a)]);check(near_ref(lo,s$restricted_lower,1e-8),"REF27_SCORE")
 W<-g$W;rows<-c("sum",paste0("cap:",g$env));rhs<-c(1,rep(s$cap,W))
 use<-a[a>0];sh<-c(E=0,J=0,C=0,T=0,U=-20);shift<-sum(use*sh[names(use)])
 for(k in names(use)){rows<-c(rows,paste0(k,":",g$env));rhs<-c(rhs,rep(-sh[k],W))}
 check(nrow(du)==length(rows)&&!anyDuplicated(du$row)&&setequal(rows,du$row),"REF27_DUAL_ROWS")
 du<-du[match(rows,du$row),];y<-du$multiplier
 check(near_ref(du$rhs,rhs,1e-12)&&all(is.finite(y))&&all(y[-1]>=-1e-10),"REF27_DUAL_DOMAIN")
 w<-numeric(length(v));off<-1L
 w[(match("D",MET)-1L)*W+seq_len(W)]<- -y[off+seq_len(W)];off<-off+W
 for(k in names(use)){
  j<-(match(k,MET)-1L)*W+seq_len(W);yy<-y[off+seq_len(W)];off<-off+W
  check(sum(yy)>=use[k]-1e-10,"REF27_DUAL_AUX")
  w[j]<-w[j]+yy
 }
 price<-ref_price15(g,w,"flex");ub<-sum(y*rhs)+shift
 check(near_ref(price,s$price,2e-8)&&y[1]+1e-8>=price&&near_ref(ub,s$restricted_upper,1e-8)&&ub-lo>=-1e-7&&ub-lo<=1.1e-7,"REF27_GLOBAL_PRICE")
 m
}
