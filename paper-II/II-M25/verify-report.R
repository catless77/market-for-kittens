options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
source("tests/reference25.R")
nms<-c("design","feasibility","queries","base_frontiers","frontiers","adaptive","refinement","best_pure","class_thresholds","liquidity_summary","liquidity_states","liquidity_cutoffs","dominance_intervals","ranking_intervals","ranking_summary")
T<-setNames(lapply(nms,function(n)readt(dest,n)),nms);D<-T$design;Q<-T$queries;F<-T$frontiers;B<-T$base_frontiers;delta<-.001;margin<-1e-6
dyn<-readt("baseline/m11/config","dynamics");S<-dyn$stop_reward+sum(.18*dyn$discount^(1:3))+dyn$terminal_outside*dyn$discount^4
ww<-c(0,.75,6/7,1);lams<-c(0,3,6,Inf);classes<-REFCL25
eq<-function(a,b,tol=1e-9){
 a<-as.numeric(a);b<-as.numeric(b)
 check(length(a)==length(b)&&identical(is.na(a),is.na(b))&&identical(is.infinite(a),is.infinite(b))&&all(a[is.infinite(a)]==b[is.infinite(b)])&&near_ref(a[is.finite(a)],b[is.finite(b)],tol),"REF25_REPORT_NUMBER")
}
scope<-function(a,b,k,label){check(nrow(a)==nrow(b)&&!anyDuplicated(keys(a,k))&&setequal(keys(a,k),keys(b,k)),label)}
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
  if(n>0&&abs(out[[n]][2]-z[1])<1e-12&&positive(z[1])>0)out[[n]][2]<-z[2]else out[[n+1L]]<-z
 }
 if(!length(out))return(matrix(numeric(),0,2))
 do.call(rbind,out)
}
bank_of<-function(x)setNames(lapply(classes[classes%in%x$class],function(k){z<-x[x$class==k,];z[order(z$w),]}),classes[classes%in%x$class])
ref_threshold<-function(z,old=c(0,Inf)){
 z<-z[order(z$w),];e<-tail(z$upper,1);f<-z[is.finite(z$lambda),];v<-(1+f$lambda)*f$upper-S
 if(e==0&&f$upper[1]<=S+delta)return(c(Inf,Inf))
 lo<-0
 if(e>0){ix<-which(v<=delta);lo<-max(c(0,f$lambda[ix]+(delta-v[ix])/e))}
 for(i in seq_len(nrow(f)-1L))if(v[i]<=delta){
  lim<-if(v[i+1]<=delta)f$lambda[i+1]else{
   m<-(v[i+1]-v[i])/(f$lambda[i+1]-f$lambda[i]);(delta-(v[i]-m*f$lambda[i]))/m
  };lo<-max(lo,lim)
 }
 hi<-if(any(z$U-S>delta))0 else min(c(Inf,(S+delta-z$U[z$E>0])/z$E[z$E>0]))
 c(max(lo,old[1]),min(hi,old[2]))
}
ref_gap<-function(b,kind){
 k<-if(kind=="pure")setdiff(names(b),"flex")else"flex"
 z<-do.call(rbind,b[k]);m<-slope(z);a<-intercept(z);dm<-outer(m,m,"-");da<-outer(a,a,"-")
 roots<-(-da/dm)[upper.tri(dm)&abs(dm)>1e-15];roots<-roots[roots>0&roots<1]
 g<--Inf
 for(k0 in k){q<-b[[k0]];for(j in seq_len(nrow(q)-1L)){
  l<-q$w[j];r<-q$w[j+1];p<-c(l,r,roots[roots>l&roots<r]);g<-max(g,max(vapply(p,function(w)upper(q,j,w)-lower(z,w),0.0)))
 }}
 max(0,g)
}
ref_rank<-function(b,cash,sp){
 cl<-setdiff(names(b),"flex");out<-list()
 for(a in names(b))for(c in setdiff(cl,a))for(j in seq_len(nrow(b[[c]])-1L)){
  p<-ref_super(b[[a]],b[[c]],j)
  if(nrow(p))out[[length(out)+1L]]<-data.frame(cash=cash,support=sp,A=a,B=c,segment=j,left=p[,1],right=p[,2],margin=margin)
 }
 I<-do.call(rbind,out);pts<-sort(unique(c(unlist(lapply(b,function(z)z$w)),I$left,I$right)))
 P<-data.frame(left=head(pts,-1),right=tail(pts,-1));P<-P[P$right-P$left>1e-13,]
 P$eligible<-P$strict_best<-"";P$flex_strictly_beats_all<-FALSE
 for(i in seq_len(nrow(P))){
  w<-(P$left[i]+P$right[i])/2;z<-I[I$left<w&I$right>w,]
  P$eligible[i]<-paste(setdiff(cl,cl[cl%in%z$B[z$A!="flex"]]),collapse="|")
  P$strict_best[i]<-paste(cl[vapply(cl,function(k)all(setdiff(cl,k)%in%z$B[z$A==k]),TRUE)],collapse="|")
  P$flex_strictly_beats_all[i]<-all(cl%in%z$B[z$A=="flex"])
 }
 wid<-P$right-P$left;eq(sum(wid),1,1e-10)
 list(I=I,P=P,width=c(sum(wid[P$strict_best!=""]),sum(wid[P$strict_best==""]),sum(wid[P$flex_strictly_beats_all])))
}
oldF<-readt("baseline/m24/expected","frontiers");oldT<-readt("baseline/m22/expected","tightened_thresholds")
feas<-T$feasibility;ca<-D[D$context_id%in%feas$context_id[feas$status=="FEASIBLE"],]
g0<-expand.grid(cash=2:6,support=c("nominal","joint"))
scope(B,merge(ca[c("cash","support","class")],data.frame(lambda=lams),by=NULL),c("cash","support","class","lambda"),"REF25_BASE_SCOPE")
check(nrow(B)==272&&sum(B$origin=="M24_INHERITED")==104&&sum(B$origin=="M25_STOP")==24&&sum(B$origin=="M25_base")==144,"REF25_ORIGIN_SCOPE")
check(!anyDuplicated(F[c("cash","support","class","w")])&&nrow(F)==nrow(B)+nrow(T$adaptive)&&!anyDuplicated(T$adaptive$query_id)&&setequal(Q$query_id,c(B$query_id[B$origin=="M25_base"],T$adaptive$query_id)),"REF25_FRONTIER_SCOPE")
scope(T$refinement,g0,c("cash","support"),"REF25_REFINEMENT_SCOPE")
scope(T$ranking_summary,g0,c("cash","support"),"REF25_RANK_SCOPE")
scope(T$liquidity_summary,g0,c("cash","support"),"REF25_LIQUIDITY_SCOPE")
scope(T$best_pure,merge(g0,data.frame(lambda=lams),by=NULL),c("cash","support","lambda"),"REF25_BEST_SCOPE")
scope(T$class_thresholds,merge(g0,data.frame(class=classes),by=NULL),c("cash","support","class"),"REF25_CLASS_SCOPE")
scope(T$liquidity_states,merge(merge(g0,data.frame(class=classes),by=NULL),data.frame(lambda=c(0,3,6)),by=NULL),c("cash","support","class","lambda"),"REF25_STATES_SCOPE")
scope(T$liquidity_cutoffs,expand.grid(support=c("nominal","joint"),class=classes,lambda=c(0,3,6)),c("support","class","lambda"),"REF25_CUTOFF_SCOPE")
for(cash in 2:6)for(sp in c("nominal","joint")){
 base<-B[B$cash==cash&B$support==sp,];x<-base;b<-bank_of(base);C<-D[D$cash==cash&D$support==sp,];cl<-names(b)
 check(identical(cl,classes[classes%in%C$class[C$context_id%in%ca$context_id]]),"REF25_CLASS_SET")
 for(k in cl){
  z<-b[[k]];eq(z$w,ww);eq(z$lambda,lams)
  check(all(z$context_id==C$context_id[C$class==k]),"REF25_CONTEXT")
  if(cash%in%c(2,6)){
   p<-oldF[oldF$cash==cash&oldF$support==sp&oldF$class==k,];p<-p[match(z$lambda,p$lambda),]
   check(all(z$origin=="M24_INHERITED")&&identical(z$query_id,p$query_id)&&identical(z$status,p$status),"REF25_INHERITED_ID")
  }else if(k=="stop"){
   p<-data.frame(E=0,D=0,U=S,lower=(1-ww)*S,upper=(1-ww)*S)
   check(all(z$origin=="M25_STOP"&z$status=="ANALYTIC_STOP"),"REF25_STOP_ID")
  }else{
   p<-Q[match(z$query_id,Q$query_id),]
   check(all(z$origin=="M25_base"&p$phase=="base"&p$seq==1:4&z$context_id==p$context_id&z$status==p$status),"REF25_BASE_ID");eq(z$w,p$w)
  }
  for(n in c("E","D","U","lower","upper"))eq(z[[n]],p[[n]])
 }
 old<-c(0,Inf)
 if(sp=="nominal"&&cash%in%c(2,4,6)){
  z<-oldT[oldT$J=="J3"&oldT$axis=="base"&oldT$cash==cash&oldT$path_set=="full",]
  check(nrow(z)==1&&z$outside_reward==.18&&z$train_tokens==2&&z$bridge_net==1&&z$bridge_reward==.12,"REF25_OLD_THRESHOLD")
  old<-c(z$lambda_lower,z$lambda_upper)
 }
 t0<-ref_threshold(b$flex,old);gini<-c(ref_gap(b,"pure"),ref_gap(b,"flex"))
 a<-T$adaptive[T$adaptive$cash==cash&T$adaptive$support==sp,]
 nTh<-sum(a$phase=="threshold");nFr<-sum(a$phase=="frontier");check(nTh<=3&&nFr<=4&&identical(a$phase,c(rep("threshold",nTh),rep("frontier",nFr)))&&identical(a$step,c(seq_len(nTh),seq_len(nFr))),"REF25_ADAPTIVE_BUDGET")
 phase_end<-t0
 for(i in seq_len(nrow(a))){
  r<-a[i,];q<-Q[Q$query_id==r$query_id,];z<-F[F$cash==cash&F$support==sp&F$query_id==r$query_id,]
  check(nrow(q)==1&&nrow(z)==1&&r$class%in%cl&&q$context_id==C$context_id[C$class==r$class]&&z$context_id==q$context_id&&z$class==r$class&&q$phase==r$phase&&q$seq==r$step&&z$origin==paste0("M25_",r$phase)&&z$status==q$status,"REF25_ADAPTIVE_ID")
  for(n in c("lambda","w","E","D","U","lower","upper"))eq(z[[n]],q[[n]])
  eq(c(r$w,r$lambda),c(q$w,q$lambda));check(!any(abs(b[[r$class]]$w-r$w)<1e-12),"REF25_NEW_WEIGHT")
  if(r$phase=="threshold"){
   th<-ref_threshold(b$flex,old);check(r$class=="flex"&&r$family=="flex"&&diff(th)>.05&&all(is.finite(th)),"REF25_THRESHOLD_CHOICE")
   eq(c(r$pre_lower,r$pre_upper,r$pre_gap,r$lambda,r$w),c(th,diff(th),mean(th),mean(th)/(1+mean(th))))
   x<-rbind(x,z);b<-bank_of(x);nextth<-ref_threshold(b$flex,old);eq(c(r$post_lower,r$post_upper,r$post_gap),c(nextth,diff(nextth)));phase_end<-nextth
  }else{
   if(r$step==1L)check(nTh==3||diff(phase_end)<=.05||!all(is.finite(phase_end)),"REF25_THRESHOLD_STOP")
   gm<-max(ref_gap(b,"pure"),ref_gap(b,"flex"));check(gm>.003&&r$family%in%c("pure","flex")&&(r$class=="flex")== (r$family=="flex"),"REF25_FRONTIER_CHOICE")
   z0<-b[[r$class]];j<-which(abs(z0$w-r$left)<1e-12);check(length(j)==1&&j<nrow(z0)&&abs(z0$w[j+1]-r$right)<1e-12&&r$w>r$left&&r$w<r$right,"REF25_FRONTIER_SEGMENT")
   family<-if(r$family=="flex")b$flex else do.call(rbind,b[setdiff(cl,"flex")])
   eq(c(r$pre_gap,upper(z0,j,r$w)-lower(family,r$w)),rep(gm,2),1e-8)
   x<-rbind(x,z);b<-bank_of(x);eq(r$post_gap,max(ref_gap(b,"pure"),ref_gap(b,"flex")),1e-8)
  }
 }
 check(nTh==3||diff(phase_end)<=.05||!all(is.finite(phase_end)),"REF25_THRESHOLD_TERMINATION")
 tf<-ref_threshold(b$flex,old);gf<-c(ref_gap(b,"pure"),ref_gap(b,"flex"))
 check(nFr==4||max(gf)<=.003,"REF25_FRONTIER_TERMINATION")
 r<-T$refinement[T$refinement$cash==cash&T$refinement$support==sp,]
 eq(as.numeric(r[c("prior_lower","prior_upper","threshold_initial_lower","threshold_initial_upper","threshold_phase_lower","threshold_phase_upper","threshold_final_lower","threshold_final_upper","threshold_steps","pure_initial_gap","pure_final_gap","flex_initial_gap","flex_final_gap","frontier_steps")]),c(old,t0,phase_end,tf,nTh,gini[1],gf[1],gini[2],gf[2],nFr))
 check(r$threshold_status==(if(diff(phase_end)<=.05)"TARGET_MET"else if(nTh==3)"BUDGET_BOUNDED"else"UNBOUNDED")&&r$frontier_status==(if(max(gf)<=.003)"TARGET_MET"else"BUDGET_BOUNDED"),"REF25_REFINEMENT_STATUS")
 final<-F[F$cash==cash&F$support==sp,];check(identical(final$query_id,x$query_id)&&nrow(final)==nrow(x),"REF25_FINAL_ROWS")
 eq(final$lower,final$w*final$E+(1-final$w)*final$U)
 check(all(final$D<=.1+1e-8&final$lower<=final$upper+1e-8),"REF25_FINAL_FEASIBLE")
 for(k in classes){
  t<-T$class_thresholds[T$class_thresholds$cash==cash&T$class_thresholds$support==sp&T$class_thresholds$class==k,]
  th<-if(k%in%cl)ref_threshold(b[[k]],if(k=="flex")old else c(0,Inf))else c(NA_real_,NA_real_)
  eq(c(t$lower,t$upper,t$delta),c(th,delta));check(t$status==(if(!k%in%cl)"INFEASIBLE"else if(is.infinite(th[1]))"NEVER_MATERIAL"else"BOUNDED"),"REF25_CLASS_THRESHOLD")
 }
 for(i in seq_along(ww)){
  w<-ww[i];lam<-lams[i];L<-vapply(b,lower,0.0,w=w);U<-vapply(b,function(z)z$upper[which.min(abs(z$w-w))],0.0)
  p<-setdiff(cl,"flex");lo<-max(L[p]);hi<-max(U[p]);elig<-paste(p[U[p]>=lo-margin],collapse="|");z<-T$best_pure[T$best_pure$cash==cash&T$best_pure$support==sp&abs(T$best_pure$w-w)<1e-12,]
  eq(as.numeric(z[c("pure_lower","pure_upper","flex_lower","flex_upper","mixing_gap_lower","mixing_gap_upper")]),c(lo,hi,L["flex"],U["flex"],max(0,L["flex"]-hi),max(0,U["flex"]-lo)))
  check(z$eligible==elig&&z$strict_mixing_advantage==(L["flex"]-hi>margin),"REF25_PURE_RANK")
  if(is.infinite(lam)){
   z<-T$liquidity_summary[T$liquidity_summary$cash==cash&T$liquidity_summary$support==sp,]
   eq(as.numeric(z[c("flex_E_lower","flex_E_upper","pure_E_lower","pure_E_upper","threshold_lower","threshold_upper")]),c(L["flex"],U["flex"],lo,hi,tf))
   check(z$employment_eligible==elig,"REF25_LIQUIDITY_RANK")
  }else for(k in classes){
   z<-T$liquidity_states[T$liquidity_states$cash==cash&T$liquidity_states$support==sp&T$liquidity_states$class==k&T$liquidity_states$lambda==lam,]
   l<-if(k%in%cl)(1+lam)*L[k]-S else NA_real_;u<-if(k%in%cl)(1+lam)*U[k]-S else NA_real_
   eq(c(z$advantage_lower,z$advantage_upper),c(l,u))
   check(z$status==(if(!k%in%cl)"INFEASIBLE"else if(l>delta)"MATERIAL"else if(u<=delta)"WITHIN_TOL"else"UNRESOLVED"),"REF25_LIQUIDITY_STATE")
  }
 }
 # Compare independently derived complete pair intervals and cell partitions.
 p<-ref_rank(b,cash,sp);initial<-ref_rank(bank_of(base),cash,sp)
 I<-T$dominance_intervals[T$dominance_intervals$cash==cash&T$dominance_intervals$support==sp,]
 check(nrow(I)==nrow(p$I)&&identical(I$A,p$I$A)&&identical(I$B,p$I$B)&&identical(I$segment,p$I$segment)&&all(I$margin==margin),"REF25_DOMINANCE_SCOPE")
 eq(I$left,p$I$left,1e-10);eq(I$right,p$I$right,1e-10)
 R<-T$ranking_intervals[T$ranking_intervals$cash==cash&T$ranking_intervals$support==sp,]
 # Verified pair endpoints may differ at sub-ulp scale. Reconstruct the
 # exact delivered partition from the independently checked interval
 # endpoints; check each open cell directly against the affine functions.
 pts<-sort(unique(c(final$w,I$left,I$right)));P<-data.frame(left=head(pts,-1),right=tail(pts,-1));P<-P[P$right-P$left>1e-13,]
 # CSV decimal round-tripping can turn an omitted 1e-13 cell into
 # a just-retained cell or vice versa. Check coverage, adjacency and
 # both directions of breakpoint correspondence at 1e-10 resolution.
 check(all(R$right>R$left)&&all(abs(head(R$right,-1)-tail(R$left,-1))<1e-10),"REF25_RANK_PARTITION")
 eq(c(R$left[1],tail(R$right,1),sum(R$right-R$left)),c(0,1,1),1e-10)
 RP<-c(R$left,R$right);PP<-c(P$left,P$right)
 check(all(vapply(RP,function(w)min(abs(PP-w))<1e-10,TRUE))&&all(vapply(PP,function(w)min(abs(RP-w))<1e-10,TRUE)),"REF25_RANK_BREAKPOINTS")
 pure<-setdiff(cl,"flex")
 for(i in seq_len(nrow(R))){
  w<-(R$left[i]+R$right[i])/2;z<-I[I$left<w&I$right>w,];if(R$right[i]-R$left[i]<1e-10)next
  L<-vapply(b,lower,0.0,w=w);U<-vapply(b,function(q)upper(q,max(which(q$w<w)),w),0.0)
  for(k in cl)for(k2 in setdiff(pure,k)){
   dd<-L[k]-U[k2]-margin
   check(abs(dd)<1e-11||((dd>0)==any(z$A==k&z$B==k2)),"REF25_RANK_RELATION")
  }
  elig<-paste(setdiff(pure,pure[pure%in%z$B[z$A!="flex"]]),collapse="|")
  strict<-paste(pure[vapply(pure,function(k)all(setdiff(pure,k)%in%z$B[z$A==k]),TRUE)],collapse="|")
  check(R$eligible[i]==elig&&R$strict_best[i]==strict&&R$flex_strictly_beats_all[i]==all(pure%in%z$B[z$A=="flex"]),"REF25_RANK_LABEL")
 }
 wid<-R$right-R$left;fin<-c(sum(wid[R$strict_best!=""]),sum(wid[R$strict_best==""]),sum(wid[R$flex_strictly_beats_all]))
 z<-T$ranking_summary[T$ranking_summary$cash==cash&T$ranking_summary$support==sp,];eq(as.numeric(z[c("strict_initial","unresolved_initial","flex_strict_initial")]),initial$width);eq(as.numeric(z[c("strict_final","unresolved_final","flex_strict_final")]),fin);eq(fin,p$width,1e-9)
 cat("independent adaptive report",cash,sp,"PASS\n")
}
for(i in seq_len(nrow(T$liquidity_cutoffs))){
 r<-T$liquidity_cutoffs[i,];z<-T$liquidity_states[T$liquidity_states$support==r$support&T$liquidity_states$class==r$class&T$liquidity_states$lambda==r$lambda,];z<-z[order(z$cash),]
 first<-function(ok)if(any(ok))min(z$cash[ok])else NA_integer_
 eq(as.numeric(r[c("first_feasible","first_possible_material","first_certified_material")]),c(first(z$status!="INFEASIBLE"),first(z$status%in%c("UNRESOLVED","MATERIAL")),first(z$status=="MATERIAL")))
 check(r$tested_states==paste(z$status,collapse="|"),"REF25_CUTOFF_STATE")
}
cat("II-M25 independent adaptive schedule, liquidity, continuous frontiers and ranking report PASS\n")
