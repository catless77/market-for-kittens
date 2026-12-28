options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference24.R")
nms<-c("design","feasibility","queries","frontiers","best_pure","class_gaps","envelope_gaps","class_thresholds","dominance_intervals","ranking_intervals")
T<-setNames(lapply(nms,function(n)readt(dir,n)),nms);D<-T$design;Q<-T$queries;F<-T$frontiers;delta<-.001;margin<-1e-6
oldD<-readt("baseline/m23/expected","design");oldQ<-readt("baseline/m23/expected","queries");old22<-readt("baseline/m22/expected","queries")
dyn<-readt("baseline/m11/config","dynamics");S<-dyn$stop_reward+sum(.18*dyn$discount^(1:3))+dyn$terminal_outside*dyn$discount^4
lams<-c(0,3,6,Inf);ww<-c(0,.75,6/7,1);classes<-REFCL24
eq<-function(a,b,tol=1e-9){
 a<-as.numeric(a);b<-as.numeric(b)
 check(length(a)==length(b)&&identical(is.na(a),is.na(b))&&identical(is.infinite(a),is.infinite(b))&&all(a[is.infinite(a)]==b[is.infinite(b)])&&near_ref(a[is.finite(a)],b[is.finite(b)],tol),"REF24_REPORT_NUMBER")
}
scope<-function(a,b,k,label){check(nrow(a)==nrow(b)&&!anyDuplicated(keys(a,k))&&setequal(keys(a,k),keys(b,k)),label)}
g0<-expand.grid(cash=c(2,6),support=c("nominal","joint"),lambda=lams)
scope(T$best_pure,g0,c("cash","support","lambda"),"REF24_PURE_SCOPE")
scope(T$class_gaps,merge(g0,data.frame(class=classes),by=NULL),c("cash","support","lambda","class"),"REF24_GAP_SCOPE")
scope(T$class_thresholds,expand.grid(cash=c(2,6),support=c("nominal","joint"),class=c(classes,"flex")),c("cash","support","class"),"REF24_THRESHOLD_SCOPE")
feas<-T$feasibility;ca<-D[D$context_id%in%feas$context_id[feas$status=="FEASIBLE"],]
scope(F,rbind(merge(ca[c("cash","support","class")],data.frame(lambda=lams),by=NULL),transform(g0,class="flex")),c("cash","support","class","lambda"),"REF24_FRONTIER_SCOPE")
scope(T$envelope_gaps,merge(unique(F[c("cash","support","class")]),data.frame(segment=1:3),by=NULL),c("cash","support","class","segment"),"REF24_ENVELOPE_SCOPE")
# Independent envelope implementation in slope/intercept form. Compute
# all pairwise witness crossings, and evaluate max lower at breakpoints.
intercept<-function(z)z$U
slope<-function(z)z$E-z$U
lower<-function(z,w)max(intercept(z)+slope(z)*w)
chord<-function(z,j){m<-(z$upper[j+1]-z$upper[j])/(z$w[j+1]-z$w[j]);c(a=z$upper[j]-m*z$w[j],m=m)}
upper<-function(z,j,w){b<-chord(z,j);unname(b[1]+b[2]*w)}
# Derive open superiority regions by splitting at *every* affine root,
# then inspect cells and merge only if their touching point is strictly
# positive. This is different from unioning half-intervals in production.
ref_super<-function(a,b,j){
 l<-b$w[j];r<-b$w[j+1];c<-chord(b,j);u<-intercept(a)-c[1]-margin;v<-slope(a)-c[2]
 roots<- -u[abs(v)>1e-15]/v[abs(v)>1e-15]
 x<-sort(unique(c(l,r,roots[roots>l&roots<r])))
 out<-list()
 positive<-function(w)max(u+v*w)
 for(i in 1:(length(x)-1))if(x[i+1]-x[i]>1e-13&&positive((x[i]+x[i+1])/2)>0){
  z<-c(x[i],x[i+1]);n<-length(out)
  if(n>0&&abs(out[[n]][2]-z[1])<1e-12&&positive(z[1])>1e-12)out[[n]][2]<-z[2]else out[[n+1L]]<-z
 }
 if(!length(out))return(matrix(numeric(),0,2))
 do.call(rbind,out)
}
for(cash in c(2,6))for(sp in c("nominal","joint")){
 C<-D[D$cash==cash&D$support==sp,];cl<-C$class[C$context_id%in%feas$context_id[feas$status=="FEASIBLE"]]
 x<-F[F$cash==cash&F$support==sp,];bank<-setNames(lapply(c(cl,"flex"),function(k){z<-x[x$class==k,];z[order(z$w),]}),c(cl,"flex"))
 for(k in names(bank)){
  z<-bank[[k]];eq(z$w,ww)
  if(k!="flex"){
   q<-Q[Q$context_id==C$context_id[C$class==k],];q<-q[match(z$lambda,q$lambda),]
   check(identical(z$query_id,q$query_id)&&identical(z$status,q$status)&&all(z$origin=="M24_CLASS"),"REF24_CLASS_FRONTIER_ID")
   for(n in c("E","D","U","lower","upper"))eq(z[[n]],q[[n]])
  }else{
   q<-oldQ[oldQ$context_id==oldD$context_id[oldD$cash==cash&oldD$support==sp],];q<-q[match(z$lambda[-1],q$lambda),]
   check(identical(z$query_id[-1],q$query_id)&&identical(z$status[-1],q$status)&&all(z$origin[-1]=="M23_FLEX"),"REF24_FLEX_ID")
   for(n in c("E","D","U","lower","upper"))eq(z[[n]][-1],q[[n]])
   a<-old22[old22$context_id==(if(cash==2)"s007"else"s009")&old22$lambda==0,]
   check(z$origin[1]=="M22_STOP_AND_NESTING"&&z$status[1]=="INHERITED_ZERO"&&z$query_id[1]==a$query_id&&a$upper>=S-1e-8,"REF24_ZERO_ID")
   eq(as.numeric(z[1,c("E","D","U","lower","upper")]),c(0,0,S,S,a$upper))
  }
  eq(z$lower,z$w*z$E+(1-z$w)*z$U);check(all(z$lower<=z$upper+1e-8&z$D<=.1+1e-8),"REF24_FRONTIER_BOUNDS")
  # Full union value cannot exceed its nominal-support optimum.
  if(sp=="joint"){
   nom<-F[F$cash==cash&F$support=="nominal"&F$class==k,]
   check(all(z$lower<=nom$upper[match(z$lambda,nom$lambda)]+1e-8),"REF24_SUPPORT_ORDER")
  }
  for(j in 1:3){
   l<-z$w[j];r<-z$w[j+1];a<-intercept(z);m<-slope(z);roots<-numeric()
   for(i in 1:3)for(h in (i+1):4)if(abs(m[i]-m[h])>1e-15)roots<-c(roots,(a[h]-a[i])/(m[i]-m[h]))
   p<-c(l,r,roots[roots>l&roots<r]);gap<-vapply(p,function(t)upper(z,j,t)-lower(z,t),0.0);check(min(gap)>=-1e-7,"REF24_ENVELOPE_ORDER")
   g<-T$envelope_gaps[T$envelope_gaps$cash==cash&T$envelope_gaps$support==sp&T$envelope_gaps$class==k&T$envelope_gaps$segment==j,]
   eq(as.numeric(g[c("left","right","max_gap")]),c(l,r,max(0,max(gap))))
   check(g$at>=l-1e-12&&g$at<=r+1e-12,"REF24_ENVELOPE_LOCATION")
   eq(max(0,upper(z,j,g$at)-lower(z,g$at)),g$max_gap)
  }
  # Continuous lambda breakpoint using Lipschitz and chords in unscaled
  # lambda; independent vectorized root computation.
  e<-z$upper[4];v<-(1+z$lambda[1:3])*z$upper[1:3]-S
  if(e==0&&z$upper[1]<=S+delta){lo<-hi<-Inf;status<-"NEVER_MATERIAL"}else{
   ix<-which(v<=delta);lo<-max(c(0,z$lambda[ix]+(delta-v[ix])/e))
   for(i in 1:2)if(v[i]<=delta){
    u<-if(v[i+1]<=delta)z$lambda[i+1]else{
     m<-(v[i+1]-v[i])/(z$lambda[i+1]-z$lambda[i]);(delta-(v[i]-m*z$lambda[i]))/m
    };lo<-max(lo,u)
   }
   hi<-if(any(z$U-S>delta))0 else min(c(Inf,(S+delta-z$U[z$E>0])/z$E[z$E>0]));status<-"BOUNDED"
  }
  t<-T$class_thresholds[T$class_thresholds$cash==cash&T$class_thresholds$support==sp&T$class_thresholds$class==k,]
  eq(as.numeric(t[c("lower","upper","delta")]),c(lo,hi,delta));check(t$status==status&&lo<=hi+1e-7,"REF24_THRESHOLD")
 }
 for(k in setdiff(classes,cl)){
  t<-T$class_thresholds[T$class_thresholds$cash==cash&T$class_thresholds$support==sp&T$class_thresholds$class==k,]
  check(t$status=="INFEASIBLE"&&is.na(t$lower)&&is.na(t$upper)&&t$delta==delta,"REF24_INFEASIBLE_THRESHOLD")
 }
 for(i in 1:4){
  lam<-lams[i];q<-x[x$lambda==lam&x$class!="flex",];b<-bank$flex[i,]
  lo<-max(q$lower);hi<-max(q$upper);ml<-max(0,b$lower-hi);mu<-max(0,b$upper-lo)
  z<-T$best_pure[T$best_pure$cash==cash&T$best_pure$support==sp&T$best_pure$lambda==lam,]
  eq(as.numeric(z[c("w","pure_lower","pure_upper","flex_lower","flex_upper","mixing_gap_lower","mixing_gap_upper")]),c(b$w,lo,hi,b$lower,b$upper,ml,mu))
  check(z$eligible==paste(q$class[q$upper>=lo-margin],collapse="|")&&z$strict_mixing_advantage==(ml>margin)&&lo<=b$upper+1e-8,"REF24_PURE_RANK")
  for(k in classes){
   a<-T$class_gaps[T$class_gaps$cash==cash&T$class_gaps$support==sp&T$class_gaps$class==k&T$class_gaps$lambda==lam,]
   if(!k%in%cl){check(a$status=="INFEASIBLE"&&all(is.na(a[c("pure_gap_lower","pure_gap_upper","flex_gap_lower","flex_gap_upper")])),"REF24_INFEASIBLE_GAP");next}
   z<-q[q$class==k,];eq(as.numeric(a[c("w","pure_gap_lower","pure_gap_upper","flex_gap_lower","flex_gap_upper")]),c(b$w,max(0,lo-z$upper),max(0,hi-z$lower),max(0,b$lower-z$upper),max(0,b$upper-z$lower)))
   check(a$status==(if(z$upper<lo-margin)"PURE_INFERIOR"else"NOT_EXCLUDED"),"REF24_CLASS_RANK")
  }
 }
 I<-T$dominance_intervals[T$dominance_intervals$cash==cash&T$dominance_intervals$support==sp,]
 check(all(I$A%in%names(bank)&I$B%in%cl&I$A!=I$B&I$margin==margin&I$segment%in%1:3&I$left<I$right),"REF24_INTERVAL_DOMAIN")
 # Validate every ordered pair and segment, even those with no claimed
 # superiority. This detects both spurious admission and dropped bands.
 for(a in names(bank))for(b in setdiff(cl,a))for(j in 1:3){
  z<-I[I$A==a&I$B==b&I$segment==j,];z<-z[order(z$left,z$right),]
  p<-ref_super(bank[[a]],bank[[b]],j)
  check(nrow(z)==nrow(p),"REF24_SUPERIORITY_COUNT")
  eq(as.vector(as.matrix(z[c("left","right")])),as.vector(p),1e-10)
  if(nrow(z))for(i in seq_len(nrow(z))){
   mid<-(z$left[i]+z$right[i])/2
   check(lower(bank[[a]],mid)-upper(bank[[b]],j,mid)>margin-1e-12,"REF24_SUPERIORITY_WITNESS")
  }
 }
 pts<-sort(unique(c(ww,I$left,I$right)));p<-data.frame(left=head(pts,-1),right=tail(pts,-1));p<-p[p$right-p$left>1e-13,]
 R<-T$ranking_intervals[T$ranking_intervals$cash==cash&T$ranking_intervals$support==sp,]
 # CSV roundtrip may collapse mathematically identical endpoints at the
 # sub-ulp level, so check the partition at the declared resolution.
 check(nrow(R)==nrow(p),"REF24_RANKING_PARTITION")
 eq(R$left,p$left,1e-10);eq(R$right,p$right,1e-10);eq(sum(R$right-R$left),1,1e-10)
 for(i in seq_len(nrow(R))){
  w<-(R$left[i]+R$right[i])/2;j<-max(which(ww<w));L<-vapply(bank,lower,0.0,w=w);U<-vapply(bank,upper,0.0,j=j,w=w)
  a<-outer(L,U,"-")>margin
  # Use actual certified open interval membership at any rounding-near
  # boundary. Midpoints are within an open cell, not a closed claim.
  z<-I[I$left<w&I$right>w,]
  for(k in names(bank))for(b in setdiff(cl,k))check((a[k,b]||abs(L[k]-U[b]-margin)<1e-11)==(any(z$A==k&z$B==b)||abs(L[k]-U[b]-margin)<1e-11),"REF24_RANKING_RELATION")
  eligible<-setdiff(cl,cl[cl%in%z$B[z$A!="flex"]])
  strict<-cl[vapply(cl,function(k)all(setdiff(cl,k)%in%z$B[z$A==k]),TRUE)]
  check(R$eligible[i]==paste(eligible,collapse="|")&&R$strict_best[i]==paste(strict,collapse="|")&&R$flex_strictly_beats_all[i]==all(cl%in%z$B[z$A=="flex"]),"REF24_RANKING_LABEL")
 }
 cat("independent continuous report",cash,sp,"PASS\n")
}
cat("II-M24 independent class frontiers, all ordered pair intervals and ranking cells PASS\n")
