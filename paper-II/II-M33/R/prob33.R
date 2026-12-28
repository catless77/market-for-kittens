# The contamination distribution is over realized transcripts, conditional
# on a fixed true preference. With probability at least 1-e the transcript
# is truthful (ties adversarial); on at most e it is arbitrary. No
# independence, prior or per-question probability is imposed.
FAMILIES33<-c("PERFECT","ONE_ERROR","ROOT")
EDGES33<-rbind(c(1L,3L),c(2L,3L),c(1L,2L))
edge33<-function(a,b){
  f<-function(x){v<-a+b*x;j<-which.max(v);c(value=v[j],j=j)}
  v0<-f(0);v1<-f(1)
  if(b[v0["j"]]>=0)return(c(theta=0,upper=unname(v0["value"])))
  if(b[v1["j"]]<=0)return(c(theta=1,upper=unname(v1["value"])))
  lo<-0;hi<-1;j0<-v0["j"];j1<-v1["j"]
  for(i in 1:32){
   mid<-(lo+hi)/2;v<-f(mid);j<-v["j"];if(b[j]==0)return(c(theta=mid,upper=unname(v["value"])))
   if(b[j]<0){lo<-mid;j0<-j}else{hi<-mid;j1<-j}
  }
  x<-(a[j0]-a[j1])/(b[j1]-b[j0]);x<-max(lo,min(hi,x));q<-c(lo,x,hi);v<-vapply(q,function(t)max(a+b*t),0.0);j<-which.min(v)
  c(theta=q[j],upper=v[j])
}
# For every truth path l, each vertex of its exact cell, and every
# possible corrupted path k, store score bounds for the three feasible
# leaf-policy families. Even k=l is included (no corruption).
prob_rows33<-function(l,A,G){
 n<-nrow(l);V<-as.matrix(A[paste0("weight_",min27)])
 exact<-rbind(cells30()[c("cell_id","objective_id")],paircells31()[c("cell_id","objective_id")])
 ix<-list()
 for(i in seq_len(n)){
  v<-if(l$depth[i]==0)sprintf("o%02d",seq_len(if(l$preference_id[i]=="p01")4L else 8L))else exact$objective_id[exact$cell_id==l$cell_id[i]]
  j<-match(v,A$objective_id);gate9(!anyNA(j)&&length(j)>0,"M33_PROB_GEOMETRY")
  ix[[i]]<-data.frame(truth=rep(i,each=length(j)*n),corrupt=rep(seq_len(n),each=length(j)),vertex=rep(j,n))
 }
 r<-bind9(ix);honest<-bad<-matrix(0,nrow(r),3)
 for(f in 1:3){
  M<-sweep(-V%*%t(G[[f]]),1,A$upper,"+")
  honest[,f]<-M[cbind(r$vertex,r$truth)];bad[,f]<-M[cbind(r$vertex,r$corrupt)]
 }
 list(rows=r,honest=honest,bad=bad)
}
# Scalar guarding uses convex combinations of two entire feasible
# leaf-policy families. Cost and regret at the actual leaf are averaged
# under the conditional transcript mixture, not across career worlds.
prob_tree33<-function(l,rows,rL,rU,cost,epsilon){
 n<-nrow(l);cmax<-max(cost);cmin<-min(cost)
 lc<-max(l$lower+(1-epsilon)*cost+epsilon*cmax)
 lr<-epsilon*(rL+cmax)+(1-epsilon)*cmin;lo<-max(lc,lr)
 blank<-setNames(rep(NA_real_,6),c(paste0("theta_",1:3),paste0("edge_upper_",1:3)))
 if(n==1||epsilon==1){
  return(c(list(lower=rL+cmax,upper=rU+cmax,lower_cell=lc,lower_root=lr,source="ROOT_EXACT",edge=NA_integer_,theta=NA_real_,worst_truth="",worst_corrupt=l$path[which.max(cost)],worst_vertex=""),as.list(blank)))
 }
 if(epsilon==0){
  j<-which.max(l$upper+cost);return(c(list(lower=max(l$lower+cost),upper=(l$upper+cost)[j],lower_cell=lc,lower_root=lr,source="PERFECT_INHERITED",edge=NA_integer_,theta=NA_real_,worst_truth=l$path[j],worst_corrupt=l$path[j],worst_vertex=""),as.list(blank)))
 }
 rr<-rows$rows
 L<-(1-epsilon)*rows$honest+epsilon*rows$bad+(1-epsilon)*cost[rr$truth]+epsilon*cost[rr$corrupt]
 z<-vapply(1:3,function(i)edge33(L[,EDGES33[i,1]],L[,EDGES33[i,2]]-L[,EDGES33[i,1]]),numeric(2))
 k<-which.min(z["upper",]);theta<-z["theta",k];a<-EDGES33[k,1];b<-EDGES33[k,2]
 value<-(1-theta)*L[,a]+theta*L[,b];j<-which.max(value);hi<-max(0,value[j])
 gate9(lo<=hi+TOL24,"M33_PROB_INTERVAL")
 c(list(lower=lo,upper=hi,lower_cell=lc,lower_root=lr,source="GUARDED",edge=k,theta=unname(theta),worst_truth=l$path[rr$truth[j]],worst_corrupt=l$path[rr$corrupt[j]],worst_vertex=rr$vertex[j]),as.list(setNames(c(z["theta",],z["upper",]),names(blank))))
}
