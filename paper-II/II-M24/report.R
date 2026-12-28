options(warn=2)
source("R/design24.R");source("R/frontier24.R")
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
read<-function(n)rd11(dest,n);D<-read("design");Q<-read("queries");f<-read("feasibility")
old<-rd11("baseline/m23/expected","queries");oldD<-rd11("baseline/m23/expected","design");old22<-rd11("baseline/m22/expected","queries")
Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
S<-.525793125;w0<-c(0,.75,6/7,1)
for(cash in c(2,6))for(sp in c("nominal","joint")){
 C<-D[D$cash==cash&D$support==sp,];qs<-Q[Q$context_id%in%C$context_id,];qs$class<-C$class[match(qs$context_id,C$context_id)]
 feas<-C$class[C$context_id%in%f$context_id[f$status=="FEASIBLE"]]
 q<-qs[qs$class%in%feas,];fields<-c("class","lambda","w","E","D","U","lower","upper","query_id","status")
 frontier<-q[fields];frontier$origin<-"M24_CLASS"
 id<-oldD$context_id[oldD$cash==cash&oldD$support==sp];flex<-old[old$context_id==id,]
 flex$class<-"flex";flex<-flex[fields];flex$origin<-"M23_FLEX"
 n0<-old22[old22$context_id==(if(cash==2)"s007"else"s009")&old22$lambda==0,]
 gate9(nrow(n0)==1&&n0$lower<=S+1e-8&&n0$upper>=S-1e-8,"M24_FLEX_ZERO")
 s0<-data.frame(class="flex",lambda=0,w=0,E=0,D=0,U=S,lower=S,upper=n0$upper,query_id=n0$query_id,status="INHERITED_ZERO",origin="M22_STOP_AND_NESTING")
 frontier<-rbind(frontier,s0,flex);put("frontiers",cbind(cash=cash,support=sp,frontier))
 C0<-c(feas,"flex");bank<-setNames(lapply(C0,function(k){x<-frontier[frontier$class==k,];x[order(x$w),]}),C0)
 for(k in C0)gate9(nrow(bank[[k]])==4&&near9(bank[[k]]$w,w0,1e-12),"M24_FRONTIER_ANCHORS")
 for(i in seq_along(LAM24)){
  lam<-LAM24[i];a<-frontier[frontier$lambda==lam&frontier$class!="flex",];b<-bank$flex[i,]
  lo<-max(a$lower);hi<-max(a$upper);gate9(lo<=b$upper+TOL24,"M24_FLEX_NESTING")
  can<-a$class[a$upper>=lo-MARGIN24]
  ml<-max(0,b$lower-hi);mu<-max(0,b$upper-lo)
  put("best_pure",data.frame(cash=cash,support=sp,lambda=lam,w=b$w,pure_lower=lo,pure_upper=hi,flex_lower=b$lower,flex_upper=b$upper,mixing_gap_lower=ml,mixing_gap_upper=mu,eligible=paste(can,collapse="|"),strict_mixing_advantage=ml>MARGIN24))
  for(k in CL24){
   z<-qs[qs$class==k&qs$lambda==lam,]
   ok<-k%in%feas
   put("class_gaps",data.frame(cash=cash,support=sp,class=k,lambda=lam,w=b$w,status=if(!ok)"INFEASIBLE"else if(z$upper<lo-MARGIN24)"PURE_INFERIOR"else"NOT_EXCLUDED",pure_gap_lower=if(ok)max(0,lo-z$upper)else NA_real_,pure_gap_upper=if(ok)max(0,hi-z$lower)else NA_real_,flex_gap_lower=if(ok)max(0,b$lower-z$upper)else NA_real_,flex_gap_upper=if(ok)max(0,b$upper-z$lower)else NA_real_))
  }
 }
 for(k in C0){
  z<-bank[[k]]
  for(j in 1:3){g<-gap24(z,j);put("envelope_gaps",data.frame(cash=cash,support=sp,class=k,segment=j,left=z$w[j],right=z$w[j+1],max_gap=g["max_gap"],at=g["at"]))}
  th<-threshold24(z,S)
  put("class_thresholds",data.frame(cash=cash,support=sp,class=k,lower=th[1],upper=th[2],delta=.001,status=if(is.infinite(th[1]))"NEVER_MATERIAL"else"BOUNDED"))
 }
 for(k in setdiff(CL24,feas))put("class_thresholds",data.frame(cash=cash,support=sp,class=k,lower=NA_real_,upper=NA_real_,delta=.001,status="INFEASIBLE"))
 intervals<-list()
 for(a in C0)for(b in setdiff(feas,a))for(j in 1:3){
  z<-superior24(bank[[a]],bank[[b]],j)
  if(nrow(z))intervals[[length(intervals)+1L]]<-cbind(cash=cash,support=sp,A=a,B=b,segment=j,z,margin=MARGIN24)
 }
 T<-bind9(intervals);put("dominance_intervals",T)
 # Partition the whole normalized preference range by every reported open
 # interval endpoint and anchors. Classify open cells, not endpoints.
 pts<-sort(unique(c(w0,T$left,T$right)))
 for(i in 1:(length(pts)-1L)){
  if(pts[i+1L]-pts[i]<=1e-13)next
  mid<-(pts[i]+pts[i+1L])/2;z<-T[T$left<mid&T$right>mid,]
  excluded<-feas[feas%in%z$B[z$A!="flex"]];eligible<-setdiff(feas,excluded)
  strict<-feas[vapply(feas,function(k)all(setdiff(feas,k)%in%z$B[z$A==k]),TRUE)]
  allgap<-all(feas%in%z$B[z$A=="flex"])
  put("ranking_intervals",data.frame(cash=cash,support=sp,left=pts[i],right=pts[i+1L],eligible=paste(eligible,collapse="|"),strict_best=if(length(strict))paste(strict,collapse="|")else"",flex_strictly_beats_all=allgap))
 }
}
for(n in names(Z))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M24 class envelope, continuous superiority and participation thresholds PASS\n")
