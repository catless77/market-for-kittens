options(warn=2)
source("R/design23.R");source("R/eval23.R")
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"expected"
read<-function(n)rd11(dest,n);D<-read("design");Q<-read("queries");R<-read("rules");P<-read("support");F<-read("first_actions")
x<-read20();y<-subset22(x,SC23,"full");bank<-bank23(y);d<-x$X$d;reg<-regimes23()
Z<-list();put<-function(n,z){Z[[n]][[length(Z[[n]])+1L]]<<-z}
S<-stop19(d,D[1,])
old<-rd11("baseline/m22/expected","queries")
# Anchor correspondence to the inherited nominal model for optimal score;
# no uniqueness of employment/utility decomposition assumed.
for(cash in c(2,6)){
 C<-D[D$cash==cash,];ca<-C[1,];qs<-Q[Q$context_id%in%C$context_id,]
 qs$support<-C$support[match(qs$context_id,C$context_id)]
 nom<-qs[qs$support=="nominal",]
 ref<-old[old$context_id==if(cash==2)"s007"else"s009",]
 ref<-ref[match(nom$lambda,ref$lambda),]
 gate9(all(nom$lower<=ref$upper+1e-8&ref$lower<=nom$upper+1e-8),"M23_BASELINE_SCORE")
 put("nominal_correspondence",data.frame(cash=cash,lambda=nom$lambda,m22_lower=ref$lower,m22_upper=ref$upper,m23_lower=nom$lower,m23_upper=nom$upper))
 for(i in seq_len(nrow(qs))){
  q<-qs[i,];f<-F[F$run_id==q$witness_run,]
  put("witness_first_actions",data.frame(cash=cash,support=q$support,lambda=q$lambda,query_id=q$query_id,action=f$action,probability=f$probability))
 }
 for(j in seq_len(nrow(reg))){
  rr<-reg[j,];g<-graph23(d,transform23(y$B,rr),ca,y$ids,"hidden")
  for(lam in LAM23){
   q<-qs[qs$lambda==lam,];w<-q$w[1];values<-list()
   for(i in seq_len(nrow(q))){
    run<-q$witness_run[i];p<-P[P$run_id==run,];r<-R[R$run_id==run,];v<-eval23(g,bank,rr,r,p)$v
    ex<-ext23(v)$ex;values[[q$support[i]]]<-v
    put("transfer",data.frame(cash=cash,lambda=lam,policy=q$support[i],query_id=q$query_id[i],regime=rr$regime,E=ex["E"],D=ex["D"],U=ex["U"],score=w*ex["E"]+(1-w)*ex["U"],joint_min=min(w*v[,"E"]+(1-w)*v[,"U"]),feasible=ex["D"]<=ca$cap+EPS22))
   }
   for(pair in list(c("joint","nominal"),c("joint","corner"),c("corner","nominal"))){
    v<-values[[pair[1]]]-values[[pair[2]]];v[,"D"]<- -v[,"D"]
    V<-cbind(v,score=w*v[,"E"]+(1-w)*v[,"U"])
    lo<-apply(V,2,min);hi<-apply(V,2,max)
    put("paired",data.frame(cash=cash,lambda=lam,regime=rr$regime,A=pair[1],B=pair[2],min_E=lo["E"],max_E=hi["E"],min_D_improvement=lo["D"],max_D_improvement=hi["D"],min_U=lo["U"],max_U=hi["U"],min_weighted=lo["score"],max_weighted=hi["score"]))
   }
  }
  rm(g);invisible(gc())
 }
}
T<-lapply(Z,bind9);tr<-T$transfer;pair<-T$paired
# Evaluate the *same* lottery across the union. Worst-case metrics need
# not attain their extrema in the same regime or the same world.
for(cash in c(2,6))for(lam in LAM23){
 q<-Q[Q$context_id%in%D$context_id[D$cash==cash]&Q$lambda==lam,];q$support<-D$support[match(q$context_id,D$context_id)];j<-q[q$support=="joint",];k<-q[q$support=="corner",];n<-q[q$support=="nominal",];w<-j$w
 gate9(j$upper<=min(k$upper,n$upper)+TOL23&&j$lower<=min(k$upper,n$upper)+TOL23,"M23_NESTED_VALUE")
 exit<-if(is.infinite(lam))NA_real_ else (1-w)*S
 put("information",data.frame(cash=cash,lambda=lam,nominal_lower=n$lower,nominal_upper=n$upper,corner_lower=k$lower,corner_upper=k$upper,joint_lower=j$lower,joint_upper=j$upper,corner_gap_lower=max(0,k$lower-j$upper),corner_gap_upper=max(0,k$upper-j$lower),nominal_gap_lower=max(0,n$lower-j$upper),nominal_gap_upper=max(0,n$upper-j$lower),exit_score=exit))
 for(s in c("nominal","corner","joint")){
  z<-tr[tr$cash==cash&tr$lambda==lam&tr$policy==s,];E<-min(z$E);U<-min(z$U);D0<-max(z$D);score<-w*E+(1-w)*U;ok<-D0<=.1+EPS22
  gate9(nrow(z)==8,"M23_TRANSFER_SCOPE")
  if(s=="joint")gate9(near9(c(E,D0,U,score),c(j$E,j$D,j$U,j$lower),1e-8),"M23_JOINT_TRANSFER")
  put("union_transfer",data.frame(cash=cash,lambda=lam,policy=s,E=E,D=D0,U=U,score=score,feasible=ok,score_shortfall_lower=if(ok)max(0,j$lower-score)else NA_real_,score_shortfall_upper=if(ok)max(0,j$upper-score)else NA_real_,exit_advantage=if(is.infinite(lam))NA_real_ else (score-exit)/(1-w)))
 }
 for(p in list(c("joint","nominal"),c("joint","corner"),c("corner","nominal"))){
  a<-pair[pair$cash==cash&pair$lambda==lam&pair$A==p[1]&pair$B==p[2],];gate9(nrow(a)==8,"M23_PAIR_SCOPE")
  lo<-vapply(a[c("min_E","min_D_improvement","min_U","min_weighted")],min,0.0);hi<-vapply(a[c("max_E","max_D_improvement","max_U","max_weighted")],max,0.0)
  lab<-if(all(abs(c(lo[1:3],hi[1:3]))<=1e-9))"EQUIVALENT_METRICS"else if(all(lo[1:3]>=-1e-9)&&any(hi[1:3]>1e-9))"A_PARETO_DOMINATES"else if(all(hi[1:3]<=1e-9)&&any(lo[1:3]<-1e-9))"B_PARETO_DOMINATES"else"NO_PARETO_DOMINANCE"
  weighted<-if(lo[4]>=-1e-9&&hi[4]<=1e-9)"EQUIVALENT_SCORE"else if(lo[4]>=-1e-9)"A_WEAKLY_BETTER"else if(hi[4]<=1e-9)"B_WEAKLY_BETTER"else"RANK_REVERSAL"
  put("dominance",data.frame(cash=cash,lambda=lam,A=p[1],B=p[2],min_E=lo[1],max_E=hi[1],min_D_improvement=lo[2],max_D_improvement=hi[2],min_U=lo[3],max_U=hi[3],min_weighted=lo[4],max_weighted=hi[4],pareto=lab,pointwise_score=weighted))
 }
}
# Continuous material-preference threshold: all anchors are supports of
# the same convex increasing value in lambda. No full frontier claim.
for(i in seq_len(nrow(D))){
 ca<-D[i,];z<-Q[Q$context_id==ca$context_id,];e<-z$upper[is.infinite(z$lambda)];f<-z[is.finite(z$lambda),]
 low<-0;high<-Inf;delta<-.001
 for(j in seq_len(nrow(f))){
  a<-(1+f$lambda[j])*f$upper[j]-S
  if(a<=delta)low<-max(low,f$lambda[j]+(delta-a)/e)
 }
 for(j in seq_len(nrow(z))){
  a<-z$U[j]-S
  if(a>delta)high<-0 else if(z$E[j]>0)high<-min(high,(delta-a)/z$E[j])
 }
 gate9(low<=high+1e-7,"M23_THRESHOLD")
 put("thresholds",data.frame(cash=ca$cash,support=ca$support,lower=low,upper=high,width=high-low,delta=delta))
}
for(n in setdiff(names(Z),c("design","regimes")))write.csv(bind9(Z[[n]]),file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M23 transfer and dominance report PASS\n")
