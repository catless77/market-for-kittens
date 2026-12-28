options(warn=2)
source("R/design25.R");source("R/adaptive25.R")
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
read<-function(n)rd11(dest,n);D<-read("design");F<-read("frontiers");F0<-read("base_frontiers");feas<-read("feasibility");ref<-read("refinement")
S<-.525793125;Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
rank25<-function(x,cash,sp){
 cl<-CL24[CL24%in%x$class];ks<-c(cl,"flex")
 bank<-setNames(lapply(ks,function(k){z<-x[x$class==k,];z[order(z$w),]}),ks)
 intervals<-list()
 for(a in ks)for(b in setdiff(cl,a))for(j in seq_len(nrow(bank[[b]])-1L)){
  z<-superior24(bank[[a]],bank[[b]],j)
  if(nrow(z))intervals[[length(intervals)+1L]]<-cbind(cash=cash,support=sp,A=a,B=b,segment=j,z,margin=MARGIN24)
 }
 T<-bind9(intervals)
 pts<-sort(unique(c(x$w,T$left,T$right)));R<-list()
 for(i in seq_len(length(pts)-1L)){
  if(pts[i+1L]-pts[i]<=1e-13)next
  mid<-(pts[i]+pts[i+1L])/2;z<-T[T$left<mid&T$right>mid,]
  eligible<-setdiff(cl,cl[cl%in%z$B[z$A!="flex"]])
  strict<-cl[vapply(cl,function(k)all(setdiff(cl,k)%in%z$B[z$A==k]),TRUE)]
  R[[length(R)+1L]]<-data.frame(cash=cash,support=sp,left=pts[i],right=pts[i+1L],eligible=paste(eligible,collapse="|"),strict_best=paste(strict,collapse="|"),flex_strictly_beats_all=all(cl%in%z$B[z$A=="flex"]))
 }
 R<-bind9(R);w<-R$right-R$left
 list(I=T,R=R,width=c(strict=sum(w[R$strict_best!=""]),unresolved=sum(w[R$strict_best==""]),flex_strict=sum(w[R$flex_strictly_beats_all])))
}
for(cash in 2:6)for(sp in c("nominal","joint")){
 x<-F[F$cash==cash&F$support==sp,];a0<-F0[F0$cash==cash&F0$support==sp,];cl<-CL24[CL24%in%x$class];ks<-c(cl,"flex")
 bank<-setNames(lapply(ks,function(k){z<-x[x$class==k,];z[order(z$w),]}),ks)
 for(k in CL25){
  ok<-k%in%ks;th<-if(ok)threshold25(bank[[k]],S,if(k=="flex")old_threshold25(cash,sp)else c(0,Inf))else c(NA_real_,NA_real_)
  put("class_thresholds",data.frame(cash=cash,support=sp,class=k,lower=th[1],upper=th[2],delta=DELTA25,status=if(!ok)"INFEASIBLE"else if(is.infinite(th[1]))"NEVER_MATERIAL"else"BOUNDED"))
 }
 for(w in W25){
  lam<-lambda25(w);z<-do.call(rbind,lapply(bank,function(q){j<-which.min(abs(q$w-w));gate9(abs(q$w[j]-w)<1e-12,"M25_REPORT_ANCHOR");data.frame(class=q$class[j],lower=lower24(q,w),upper=q$upper[j])}))
  a<-z[z$class!="flex",];b<-z[z$class=="flex",];lo<-max(a$lower);hi<-max(a$upper)
  gate9(lo<=b$upper+TOL24,"M25_REPORT_NESTING")
  put("best_pure",data.frame(cash=cash,support=sp,lambda=lam,w=w,pure_lower=lo,pure_upper=hi,flex_lower=b$lower,flex_upper=b$upper,mixing_gap_lower=max(0,b$lower-hi),mixing_gap_upper=max(0,b$upper-lo),eligible=paste(a$class[a$upper>=lo-MARGIN24],collapse="|"),strict_mixing_advantage=b$lower-hi>MARGIN24))
  if(is.infinite(lam)){
   th<-threshold25(bank$flex,S,old_threshold25(cash,sp))
   put("liquidity_summary",data.frame(cash=cash,support=sp,flex_E_lower=b$lower,flex_E_upper=b$upper,pure_E_lower=lo,pure_E_upper=hi,threshold_lower=th[1],threshold_upper=th[2],employment_eligible=paste(a$class[a$upper>=lo-MARGIN24],collapse="|")))
  }else for(k in CL25){
   t<-z[z$class==k,];fl<-if(!nrow(t))"INFEASIBLE"else if((1+lam)*t$lower-S>DELTA25)"MATERIAL"else if((1+lam)*t$upper-S<=DELTA25)"WITHIN_TOL"else"UNRESOLVED"
   put("liquidity_states",data.frame(cash=cash,support=sp,class=k,lambda=lam,status=fl,advantage_lower=if(nrow(t))(1+lam)*t$lower-S else NA_real_,advantage_upper=if(nrow(t))(1+lam)*t$upper-S else NA_real_))
  }
 }
 a<-rank25(a0,cash,sp);b<-rank25(x,cash,sp);put("dominance_intervals",b$I);put("ranking_intervals",b$R)
 put("ranking_summary",data.frame(cash=cash,support=sp,strict_initial=a$width["strict"],strict_final=b$width["strict"],unresolved_initial=a$width["unresolved"],unresolved_final=b$width["unresolved"],flex_strict_initial=a$width["flex_strict"],flex_strict_final=b$width["flex_strict"]))
}
states<-bind9(Z$liquidity_states)
for(sp in c("nominal","joint"))for(k in CL25)for(lam in c(0,3,6)){
 q<-states[states$support==sp&states$class==k&abs(states$lambda-lam)<1e-12,];q<-q[order(q$cash),]
 first<-function(ok)if(any(ok))min(q$cash[ok])else NA_integer_
 put("liquidity_cutoffs",data.frame(support=sp,class=k,lambda=lam,first_feasible=first(q$status!="INFEASIBLE"),first_possible_material=first(q$status%in%c("UNRESOLVED","MATERIAL")),first_certified_material=first(q$status=="MATERIAL"),tested_states=paste(q$status,collapse="|")))
}
for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M25 liquidity and continuous action-frontier report PASS\n")
