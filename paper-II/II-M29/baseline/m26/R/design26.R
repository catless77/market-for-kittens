source("baseline/m25/R/design25.R")
source("baseline/m25/R/adaptive25.R")
source("R/graph26.R")
# 4 panels all 5 cash levels, plus a bounded no-recovery comparison at 2,3,4.
panels26<-function()data.frame(panel=c("prefix3","base4","hold5","rebound5","hold5_no_recovery"),H=c(3L,4L,5L,5L,5L),tail=c("none","none","last","first","last"),recovery=c(rep("enabled",4),"disabled"))
design26<-function(){
 P<-panels26();z<-expand.grid(cash=2:6,support=c("nominal","joint"),panel=P$panel,stringsAsFactors=FALSE)
 z<-z[z$panel!="hold5_no_recovery"|z$cash<=4,];z<-cbind(z,P[match(z$panel,P$panel),c("H","tail","recovery")]);z$context_id<-sprintf("c%02d",seq_len(nrow(z)));z$scenario<-SC23;z$outside_reward<-.18;z$train_tokens<-2;z$bridge_net<-1;z$bridge_reward<-.12;z$cap<-.1
 z
}
# Predeclared pure-root challenge: two decision boundaries from M25,
# compared at all genuinely different horizons/tails, not chosen ex post.
focus26<-function(D){
 z<-D[D$panel%in%c("prefix3","hold5","rebound5")&((D$cash==3&D$support=="nominal")|(D$cash==4&D$support=="joint")),]
 bind9(lapply(seq_len(nrow(z)),function(i)data.frame(context_id=z$context_id[i],class=CL24,lambda=if(z$cash[i]==3)3 else 6)))
}
W26<-c(0,.75,6/7,1);TB26<-2L;TARGET26<-.10
stop26<-function(d,ca)d$dyn$stop_reward+sum(ca$outside_reward*d$dyn$discount^seq_len(ca$H-1))+d$dyn$terminal_outside*d$dyn$discount^ca$H
# Retain fixed world IDs, prefix projected or one-step deterministic tail
# copied from t=4/t=1 of the SAME world. No new closure or transition draw.
extend26<-function(A,ca){
 if(ca$H>4){
  t<-if(ca$tail=="last")4L else 1L
  k<-A$kernels[A$kernels$t==t,];k$t<-5L
  A$kernels<-rbind(A$kernels,k)
  q<-A$demand[A$demand$t==t,];q$t<-5L
  A$demand<-rbind(A$demand,q)
 }
 A
}
bank26<-function(b,ca){
 if(ca$H>4)b$H[[5]]<-b$H[[if(ca$tail=="last")4 else 1]]
 b
}
seed26<-function(sp){
 D<-rd11("baseline/m24/expected","design");M<-rd11("baseline/m24/expected","master")
 D1<-rd11("baseline/m25/expected","design");M1<-rd11("baseline/m25/expected","master")
 unique(c(M$environment[M$context_id%in%D$context_id[D$support==sp]],M1$environment[M1$context_id%in%D1$context_id[D1$support==sp]]))
}
# Expand the timing partition with the newly observable first application
# in period 5. All optimization metrics preserve their inherited offsets.
MET11<-c(MET11,"apply5")
extra26<-function(paths){
 res<-t(vapply(strsplit(paths,"/",fixed=TRUE),function(z){
  z<-sub(":.*","",z[-1]);at<-which(z%in%c("basic","evidence"));first<-if(length(at))at[1]else Inf
  before<-if(is.finite(first)&&first>1)z[seq_len(first-1)]else character()
  c(as.numeric(seq_len(4)==first),as.numeric(!is.finite(first)),as.numeric("bridge"%in%z),as.numeric("train"%in%before),as.numeric("build"%in%before),as.numeric(first==5))
 },numeric(9)));res
}
# Exact grouped polynomial extraction from a UNIVERSAL public tree (two
# representative actual rows suffice for topology). Nonapplication
# coefficients are explicitly evaluated for every base/path group.
terms26<-function(g,r,train,ret,rec){
 active<-1L;pat<-matrix(0L,1,g$H);mass<-matrix(1,1,length(train));rw<-0
 for(t in seq_len(g$H)){
  z<-g$G[[t]];n<-g$N[[t]];q<-r[r$t==t,];idx<-match(n$path[active],q$path)
  gate9(length(active)==nrow(q)&&!anyNA(idx),"M26_RULE_TOTAL")
  ac<-q$action[idx];chosen<-z$lookup[cbind(active,match(ac,ACTION11))];gate9(!anyNA(chosen)&&all(chosen>0),"M26_RULE_ACTION")
  e<-z$e[z$e$a%in%chosen,];parent<-z$a$node[e$a];pi<-match(parent,active);nextactive<-e$target
  actions<-z$a$action[e$a];lab<-sub("^[^:]+:","",e$label)
  pat<-pat[pi,,drop=FALSE];p<-matrix(1,nrow(e),length(train))
  for(i in seq_len(nrow(e))){
   if(actions[i]%in%c("basic","evidence")){
    pat[i,t]<-match(paste(n$skill[parent[i]],actions[i],lab[i]),CATS18)
   }else if(actions[i]=="train")p[i,]<-if(lab[i]=="success")train else 1-train
   else if(actions[i]=="work"){v<-ret[match(n$skill[parent[i]],c("L","H"))];p[i,]<-if(lab[i]=="stay")v else 1-v}
   else if(actions[i]=="recover")p[i,]<-if(lab[i]=="grant")rec else 1-rec
  }
  gate9(!anyNA(pat)&&!anyNA(pi),"M26_PATTERN")
  mass<-mass[pi,,drop=FALSE]*p;rw<-rw[pi]+e$reward;active<-nextactive
 }
 F<-g$F[active,,drop=FALSE];list(pat=pat,mass=mass,E=F[,2],D=F[,3],U=rw+F[,1],X=F[,4],R=F[,9])
}
eval26<-function(g,b,r,rules,sup,train,ret,rec){
 x<-lapply(seq_len(nrow(sup)),function(j){
  q<-terms26(g,rules[rules$column==sup$column[j],],train*r$training,ret*r$retention,rec);q$mass<-q$mass*sup$lambda[j];q
 })
 pat<-do.call(rbind,lapply(x,`[[`,"pat"));key<-apply(pat,1,paste,collapse=":");m<-do.call(rbind,lapply(x,`[[`,"mass"));a<-function(metric)rowsum(m*unlist(lapply(x,`[[`,metric)),key,reorder=FALSE)
 p<-list(pat=pat[match(unique(key),key),,drop=FALSE],mass=rowsum(m,key,reorder=FALSE),E=a("E"),D=a("D"),U=a("U"),X=a("X"),R=a("R"))
 N<-length(b$ids);out<-matrix(0,N,6,dimnames=list(NULL,c("mass","E","D","U","X","R")))
 for(a0 in seq.int(1L,N,by=20000L)){
  i<-a0:min(a0+19999L,N);j<-b$group[i]
  for(k in seq_len(nrow(p$pat))){
   pp<-rep(1,length(i))
   for(t in which(p$pat[k,]>0)){c<-p$pat[k,t];h<-b$H[[t]];v<-h[i,c];if(c<=4)v<-v*r$screen else if(c>=9)v<-v+(1-r$screen)*h[i,c-8L];pp<-pp*v}
   out[i,]<-out[i,]+cbind(p$mass[k,j],p$E[k,j],p$D[k,j],p$U[k,j],p$X[k,j],p$R[k,j])*pp
  }
 }
 err<-max(abs(out[,"mass"]-1));gate9(err<1e-10&&all(out[,c("E","D")]>=-1e-10&out[,c("E","D")]<=1+1e-10),"M26_FULL_MASS")
 list(v=out[,c("E","D","U","X","R"),drop=FALSE],error=err)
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
  gate9(all(m[,-1]>=-1e-10&m[,-1]<=1+1e-10)&&all(abs(rowSums(m[,c("apply1","apply2","apply3","apply4","apply5","never_apply")])-1)<1e-9),"M15_TIMING_MASS")
  list(v=v,first=I,rules=bind9(rules))
}
