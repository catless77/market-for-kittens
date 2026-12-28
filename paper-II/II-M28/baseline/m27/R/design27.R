source("baseline/m26/R/design26.R")
source("R/graph27.R")
source("R/lp27.R")
MET11<-c(MET11,"J","C","T","L")
# Core joint stress keeps every M26 cash token. A bounded nominal control
# fixes cash 3 (the predeclared M25 participation/mixing boundary).
panels27<-function()data.frame(panel=c("prefix3","base4","hold5","rebound5","hold5_duration","rebound5_duration"),H=c(3L,4L,5L,5L,5L,5L),tail=c("none","none","last","first","last","first"),rho=c(1,1,1,1,.85,.85))
design27<-function(){
 P<-panels27();z<-expand.grid(cash=2:6,support=c("joint","nominal"),panel=P$panel,stringsAsFactors=FALSE)
 z<-z[z$support=="joint"|z$cash==3,];z<-cbind(z,P[match(z$panel,P$panel),c("H","tail","rho")]);z$context_id<-sprintf("d%02d",seq_len(nrow(z)));z$scenario<-SC23;z$outside_reward<-.18;z$train_tokens<-2;z$bridge_net<-1;z$bridge_reward<-.12;z$recovery<-"enabled";z$cap<-.1
 z
}
OUT27<-c("E","J","C","T")
metrics27<-c("E","J","C","T","D","U","X","R","L")
min27<-c("E","J","C","T","U");max27<-c("D","X","R","L")
objectives27<-function(){
 z<-expand.grid(objective=OUT27,lambda=c(6,Inf),stringsAsFactors=FALSE)
 z<-rbind(z,data.frame(objective="balanced",lambda=6));z$w<-ifelse(is.infinite(z$lambda),1,z$lambda/(1+z$lambda))
 for(k in OUT27)z[[paste0("weight_",k)]]<-ifelse(z$objective=="balanced",z$w/4,ifelse(z$objective==k,z$w,0))
 z$weight_U<-1-z$w;z$objective_id<-sprintf("o%02d",seq_len(nrow(z)));z
}
weights27<-function(q)setNames(as.numeric(q[paste0("weight_",c(OUT27,"U"))]),c(OUT27,"U"))
score27<-function(v,a)sum(v[names(a)]*a)
bounds27<-function(M)setNames(vapply(metrics27,function(k)if(k%in%min27)min(M[,k])else max(M[,k]),0.0),metrics27)
seed27<-function(sp){
 D<-rd11("baseline/m26/expected","design");M<-rd11("baseline/m26/expected","master")
 unique(c(seed26(sp),M$environment[M$context_id%in%D$context_id[D$support==sp]]))
}
# generalized robust objective: a weighted sum of separate worst-world
# metric minima. Every positive weight receives its own LP auxiliary.
spec27<-function(g,a,cap){
 use<-a[a>0];W<-g$W;i<-seq_len(W);sh<-setNames(c(rep(0,4),LOW11),c(OUT27,"U"))
 rows<-c("sum",paste0("cap:",g$env));idx<-c(1L,(match("D",MET11)-1L)*W+i);sgn<-c(0,rep(1,W));rhs<-c(1,rep(cap,W));aux<-matrix(0,length(rows),length(use))
 for(k in names(use)){
  rows<-c(rows,paste0(k,":",g$env));idx<-c(idx,(match(k,MET11)-1L)*W+i);sgn<-c(sgn,rep(-1,W));rhs<-c(rhs,rep(-sh[k],W));z<-matrix(0,W,length(use));z[,match(k,names(use))]<-1;aux<-rbind(aux,z)
 }
 list(rows=rows,index=idx,sgn=sgn,b=rhs,aux=aux,obj=unname(use),shift=sum(use*sh[names(use)]),weights=a,cap=cap)
}
phase27<-function(p,s){
 for(it in seq_len(200)){
  n<-nrow(p$V);A<-t(p$V[,s$index,drop=FALSE])*s$sgn;A[1,]<-1
  z<-lp27(cbind(A,s$aux),s$b,c(rep(0,n),s$obj));gate9(z$status=="OPTIMAL","M27_MASTER")
  y<-z$y;y[-1]<-pmax(0,y[-1])
  for(j in seq_along(s$obj)){ix<-which(s$aux[,j]>0);gap<-s$obj[j]-sum(y[ix]);if(gap>0)y[ix[1]]<-y[ix[1]]+gap}
  ww<-dualw15(s,y,ncol(p$V));q<-price11(p$g,ww,p$menu);y[1]<-q$value+1e-9*(1+abs(q$value))
  upper<-sum(y*s$b)+s$shift;lam<-z$x[seq_len(n)];v<-as.numeric(crossprod(lam,p$V));G<-bounds27(matrix11(v,p$g));lower<-score27(G,s$weights);gap<-upper-lower
  gate9(abs(lower-(z$value+s$shift))<=1e-7&&abs(sum(lam)-1)<1e-8&&min(lam)>=-1e-10&&G["D"]<=s$cap+EPS20,"M27_PRIMAL")
  if(gap>TOL11){gate9(add11(p,ww,q),"M27_DUPLICATE_PRICE");next}
  gate9(gap>=-TOL11,"M27_GAP")
  ix<-which(lam>1e-12);ids<-rownames(p$V)[ix];first<-Reduce("+",lapply(ix,function(i)lam[i]*p$F[[rownames(p$V)[i]]]))
  return(list(lower=lower,upper=upper,gap=gap,price=q$value,y=y,lambda=lam[ix],ids=ids,v=v,first=first,iterations=it,columns=n,spec=s,G=G))
 };stop("M27_PRICE_LIMIT",call.=FALSE)
}
# Grouped polynomial pattern encodes event code and the observed spell
# length: code=cat+12*spell (0 reserved for non-application).
terms27<-function(g,r,train,ret,rec){
 active<-1L;pat<-matrix(0L,1,g$H);mass<-matrix(1,1,length(train));rw<-0
 for(t in seq_len(g$H)){
  z<-g$G[[t]];n<-g$N[[t]];q<-r[r$t==t,];idx<-match(n$path[active],q$path)
  gate9(length(active)==nrow(q)&&!anyNA(idx),"M27_RULE_TOTAL")
  ac<-q$action[idx];chosen<-z$lookup[cbind(active,match(ac,ACTION11))];gate9(!anyNA(chosen)&&all(chosen>0),"M27_RULE_ACTION")
  e<-z$e[z$e$a%in%chosen,];parent<-z$a$node[e$a];pi<-match(parent,active);nextactive<-e$target
  actions<-z$a$action[e$a];lab<-sub("^[^:]+:","",e$label)
  pat<-pat[pi,,drop=FALSE];p<-matrix(1,nrow(e),length(train))
  for(i in seq_len(nrow(e))){
   if(actions[i]%in%c("basic","evidence"))pat[i,t]<-match(paste(n$skill[parent[i]],actions[i],lab[i]),CATS18)+12L*n$spell[parent[i]]
   else if(actions[i]=="train")p[i,]<-if(lab[i]=="success")train else 1-train
   else if(actions[i]=="work"){v<-ret[match(n$skill[parent[i]],c("L","H"))];p[i,]<-if(lab[i]=="stay")v else 1-v}
   else if(actions[i]=="recover")p[i,]<-if(lab[i]=="grant")rec else 1-rec
  }
  gate9(!anyNA(pat)&&!anyNA(pi),"M27_PATTERN")
  mass<-mass[pi,,drop=FALSE]*p;rw<-rw[pi]+e$reward;active<-nextactive
 }
 F<-g$F[active,,drop=FALSE];v<-setNames(lapply(metrics27,function(k)F[,match(k,MET11)]),metrics27);v$U<-rw+F[,1];c(list(pat=pat,mass=mass),v)
}
eval27<-function(g,b,r,rules,sup,train,ret,rec,rho){
 x<-lapply(seq_len(nrow(sup)),function(j){q<-terms27(g,rules[rules$column==sup$column[j],],train*r$training,ret*r$retention,rec);q$mass<-q$mass*sup$lambda[j];q})
 pat<-do.call(rbind,lapply(x,`[[`,"pat"));key<-apply(pat,1,paste,collapse=":");m<-do.call(rbind,lapply(x,`[[`,"mass"));a<-function(metric)rowsum(m*unlist(lapply(x,`[[`,metric)),key,reorder=FALSE)
 p<-lapply(metrics27,a);names(p)<-metrics27;p$pat<-pat[match(unique(key),key),,drop=FALSE];p$mass<-rowsum(m,key,reorder=FALSE)
 N<-length(b$ids);out<-matrix(0,N,length(metrics27)+1L,dimnames=list(NULL,c("mass",metrics27)))
 for(a0 in seq.int(1L,N,by=20000L)){
  i<-a0:min(a0+19999L,N);j<-b$group[i]
  for(k in seq_len(nrow(p$pat))){
   pp<-rep(1,length(i))
   for(t in which(p$pat[k,]>0)){
    code<-p$pat[k,t];c<-(code-1L)%%12L+1L;spell<-(code-1L)%/%12L;h<-b$H[[t]];v<-h[i,c];scale<-r$screen*rho^spell
    if(c<=4)v<-v*scale else if(c>=9)v<-v+(1-scale)*h[i,c-8L];pp<-pp*v
   }
   m<-do.call(cbind,c(list(p$mass[k,j]),lapply(metrics27,function(metric)p[[metric]][k,j])))
   out[i,]<-out[i,]+m*pp
  }
 }
 err<-max(abs(out[,"mass"]-1));M<-out[,metrics27,drop=FALSE]
 gate9(err<1e-10&&all(M[,setdiff(metrics27,"U")]>=-1e-10&M[,setdiff(metrics27,"U")]<=1+1e-10)&&max(abs(M[,"J"]-M[,"E"]-M[,"L"]))<1e-10&&all(M[,"C"]<=M[,"T"]+1e-10&M[,"T"]<=M[,"J"]+1e-10),"M27_FULL_MASS")
 list(v=M,error=err)
}
