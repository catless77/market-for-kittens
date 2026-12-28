source("baseline/m30/R/design30.R")
MARGIN31<-1e-6
budget31<-function()data.frame(global_price_budget=PRICE29,new_full_replay_budget=0L,max_questions=2L,close_tolerance=TOL24,material_margin=MARGIN31)
old31<-function(n)rd11("baseline/m30/expected",n)
vertices31<-function(){
 V<-vertices30()
 for(i in 1:2){
  a<-V[V$objective_id==sprintf("m%02d",i),];b<-V[V$objective_id==sprintf("m%02d",i+2L),]
  v<-a;v$objective_id<-sprintf("m%02d",8L+i);v$w<-(a$w+b$w)/2
  v[paste0("weight_",min27)]<-(a[paste0("weight_",min27)]+b[paste0("weight_",min27)])/2
  v$parent1<-a$objective_id;v$parent2<-b$objective_id;V<-rbind(V,v)
 }
 rownames(V)<-NULL;V
}
# The two within-career halfspaces slice disjoint pairs of coordinates.
# The total-weight halfspace slices the product of the career simplex with
# the total-weight interval. Its new pair midpoints are m09 and m10.
paircells31<-function(){
 v<-vertices31();out<-list()
 for(pid in PREF28){
  qs<-questions30()$question_id[questions30()[[pid]]]
  for(qs2 in combn(qs,2,simplify=FALSE))for(a in c("Y","N"))for(b in c("Y","N")){
   q1<-qs2[1];q2<-qs2[2]
   pool<-if(q2=="q03"){
    if(q1=="q01")c(sprintf("o%02d",1:8),"m01","m03",sprintf("m%02d",5:9))else c(sprintf("o%02d",1:8),"m02","m04",sprintf("m%02d",5:8),"m10")
   }else if(pid=="p01")c(sprintf("o%02d",1:4),"m01","m02")else c(sprintf("o%02d",1:8),sprintf("m%02d",1:4))
   u<-v[match(pool,v$objective_id),]
   h<-function(q) switch(q,q01=u$weight_E-u$weight_J,q02=u$weight_C-u$weight_T,q03=u$w-13/14)
   keep<-(if(a=="Y")h(q1)>=-1e-12 else h(q1)<=1e-12)&(if(b=="Y")h(q2)>=-1e-12 else h(q2)<=1e-12)
   if(q2=="q03"){wl<-if(b=="Y")13/14 else 6/7;wu<-if(b=="Y")1 else 13/14;keep<-keep&(abs(u$w-wl)<1e-12|abs(u$w-wu)<1e-12)}
   n<-if(pid=="p01")4L else if(q2=="q03")8L else 8L
   gate9(sum(keep)==n,"M31_PAIR_SIZE")
   out[[length(out)+1L]]<-data.frame(preference_id=pid,q1=q1,a1=a,q2=q2,a2=b,cell_id=paste(pid,q1,a,q2,b,sep=":"),objective_id=u$objective_id[keep])
  }
 }
 bind9(out)
}
pairkey31<-function(pid,q,a,r,b)if(q<r)paste(pid,q,a,r,b,sep=":")else paste(pid,r,b,q,a,sep=":")
# STOP root, otherwise choose a first question and independently stop or
# ask any unused question for each observed answer. Deterministic trees.
trees31<-function(){
 z<-list()
 for(pid in PREF28){
  qs<-questions30()$question_id[questions30()[[pid]]]
  z[[length(z)+1L]]<-data.frame(preference_id=pid,tree_id=paste(pid,"STOP",sep=":"),first="STOP",after_Y="STOP",after_N="STOP",class="STOP")
  for(q in qs)for(y in c("STOP",setdiff(qs,q)))for(n in c("STOP",setdiff(qs,q))){
   cls<-if(y==n&&y=="STOP")"ONE"else if(y==n)"FIXED_TWO"else"ADAPTIVE"
   z[[length(z)+1L]]<-data.frame(preference_id=pid,tree_id=paste(pid,q,y,n,sep=":"),first=q,after_Y=y,after_N=n,class=cls)
  }
 }
 bind9(z)
}
leaves31<-function(){
 z<-list();T<-trees31()
 for(i in seq_len(nrow(T))){
  t<-T[i,];p<-t$preference_id;q<-t$first
  add<-function(path,depth,cell)z[[length(z)+1L]]<<-data.frame(preference_id=p,tree_id=t$tree_id,path=path,depth=depth,cell_id=cell)
  if(q=="STOP")add("ROOT",0L,p)else for(a in c("Y","N")){
   r<-t[[paste0("after_",a)]]
   if(r=="STOP")add(a,1L,paste(p,q,a,sep=":"))else for(b in c("Y","N"))add(paste0(a,b),2L,pairkey31(p,q,a,r,b))
  }
 }
 bind9(z)
}
costs31<-function()data.frame(cost_id=sprintf("c%02d",1:13),cost=c(0,.000025,.0001,.00025,.0005,.001,.002,.003,.004,.006,.008,.016,.032))
# Conservative mixture over previously full-verified feasible candidates:
# coordinate minima are concave and risk maxima convex in policy mixtures.
# Optimize against upper anchors in the finite *guaranteed* score hull.
# The recomputed witness (not the solver objective) certifies an upper bound.
# Deterministic exact line-intersection search over pairs when the finite
# hull simplex is numerically unresolved. The result remains a feasible
# upper witness, not a certificate of the entire finite hull optimum.
pair_witness31<-function(loss){
 n<-ncol(loss);v<-apply(loss,2,max);j<-which.min(v);best<-v[j];lam<-numeric(n);lam[j]<-1
 if(n>1L)for(j in 1:(n-1L))for(k in (j+1L):n){
  base<-loss[,k];slope<-loss[,j]-base;den<-outer(slope,slope,"-");num<-outer(base,base,function(a,b)b-a)
  t<-num[upper.tri(den)&abs(den)>1e-15]/den[upper.tri(den)&abs(den)>1e-15];t<-c(0,1,t[is.finite(t)&t>0&t<1])
  vv<-apply(outer(slope,t,"*")+base,2,max);q<-which.min(vv)
  if(vv[q]<best){best<-vv[q];lam<-numeric(n);lam[j]<-t[q];lam[k]<-1-t[q]}
 }
 lam
}
mix_hull31<-function(cc,b){
 cc<-cc[cc$feasible,];ids<-cc$candidate_id;G<-as.matrix(cc[metrics27]);rownames(G)<-ids
 loss<-sweep(-weightmat28(b)%*%t(G[,min27,drop=FALSE]),1,b$upper,"+")
 off<-max(0,max(loss))+.01
 A<-rbind(c(rep(1,nrow(G)),0),cbind(loss,1))
 rhs<-c(1,rep(off,nrow(b)));obj<-c(rep(0,nrow(G)),1)
 diagnosed<-function(e)grepl("singular|M06_SIMPLEX_(PRIMAL|UNBOUNDED|ITERATION)|M27_RETRY_(NO_STABLE_PIVOT|BASIS|UNBOUNDED|ITERATION_LIMIT|ARTIFICIAL|CERTIFICATE)",conditionMessage(e))
 z<-tryCatch(tryCatch(lp27_dense_primary(A,rhs,obj),error=function(e){if(!diagnosed(e))stop(e);lp27_dense(A,rhs,obj)}),error=function(e){if(!diagnosed(e))stop(e);cat("M31_HULL_PAIR_FALLBACK:",conditionMessage(e),"\n");NULL})
 if(is.null(z)){
  lam<-pair_witness31(loss);status<-"PAIR_FALLBACK";dual<-data.frame(row=character(),rhs=numeric(),multiplier=numeric())
 }else{
  gate9(z$status=="OPTIMAL"&&all(z$x>=-1e-8)&&abs(sum(head(z$x,nrow(G)))-1)<1e-8,"M31_HULL_LP")
  lam<-pmax(head(z$x,nrow(G)),0);lam<-lam/sum(lam);status<-"HULL_LP"
  gate9(all(z$y[-1]>=-1e-8)&&all(as.numeric(crossprod(z$y,A))>=obj-1e-7),"M31_HULL_DUAL")
  dual<-data.frame(row=c("sum",b$objective_id),rhs=rhs,multiplier=z$y)
 }
 ix<-which(lam>0);g<-setNames(as.numeric(crossprod(lam,G)),metrics27);upper<-regret28(g,b)["upper"]
 if(!is.null(z))gate9(abs(off-upper-z$value)<1e-7&&abs(sum(z$y*rhs)-z$value)<1e-7,"M31_HULL_MATCH")
 list(support=data.frame(candidate_id=ids[ix],lambda=lam[ix]),G=g,upper=unname(upper),hull_payoff=off-unname(upper),offset=off,status=status,dual=dual)
}
