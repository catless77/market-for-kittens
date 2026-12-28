source("baseline/m32/R/design32.R")
source("baseline/m32/R/decision32.R")
MARGIN33<-1e-6
old33<-function(n)rd11("baseline/m32/expected",n)
imprecision33<-function()data.frame(noise_id=sprintf("I%02d",0:4),delta=c(0,.1,.25,.5,1))
probabilities33<-function()data.frame(noise_id=sprintf("P%02d",0:6),epsilon=c(0,.025,.05,.1,.25,.5,1))
# Two independently varied ambiguity models; no distribution or calibration
# of preference types or error rates. Use uniform cost grid plus one
# relevant nonuniform profile (q03 cheapest), and keep M32 all-cost
# comparison separately. This is a declared sensitivity subset.
costs33<-function()costdesign32()[costdesign32()$profile_id%in%c("k01","k05"),]
cell_parts33<-function(id){
 z<-strsplit(id,":",fixed=TRUE)[[1]]
 list(pid=z[1],q=z[seq_along(z)%%2==0],a=z[seq_along(z)>1&seq_along(z)%%2==1])
}
weights_key33<-function(v)paste(sprintf("%.12f",ifelse(abs(v)<1e-13,0,v)),collapse=":")
# Career-share simplex vertex enumeration: at each fixed w, inequalities
# involve b_i=a_i/w. Enumerate 3 active inequalities besides sum b=1.
share_vertices33<-function(q,a,delta){
 A<-diag(4);rhs<-rep(0,4)
 for(i in which(q!="q03")){
  z<-if(q[i]=="q01")c(1,-1,0,0)else c(0,0,1,-1)
  A<-rbind(A,if(a[i]=="Y")z else -z);rhs<-c(rhs,-delta)
 }
 V<-list()
 for(ix in combn(seq_len(nrow(A)),3,simplify=FALSE)){
  M<-rbind(rep(1,4),A[ix,,drop=FALSE]);if(abs(det(M))<1e-11)next
  v<-as.numeric(solve(M,c(1,rhs[ix])));if(all(A%*%v>=rhs-1e-10)){
   v[abs(v)<1e-13]<-0;V[[weights_key33(v)]]<-v
  }
 }
 do.call(rbind,V)
}
cell_weights33<-function(id,delta){
 p<-cell_parts33(id);w<-if(p$pid=="p01")c(6/7,6/7)else c(6/7,1)
 i<-which(p$q=="q03")
 if(length(i)){
  if(p$a[i]=="Y")w[1]<-max(w[1],(13-delta)/14)else w[2]<-min(w[2],(13+delta)/14)
 }
 B<-share_vertices33(p$q,p$a,delta);out<-do.call(rbind,lapply(unique(w),function(t)cbind(B*t,1-t)))
 colnames(out)<-paste0("weight_",min27);out
}
geometry33<-function(){
 V<-vertices31();wc<-paste0("weight_",min27);V<-V[c("objective_id","w",wc)];V$source<-"INHERITED"
 keys<-apply(V[wc],1,weights_key33)
 N<-imprecision33();cells<-unique(c(cells30()$cell_id,paircells31()$cell_id))
 z<-list()
 for(k in which(N$delta>0&N$delta<1))for(id in cells){
  B<-cell_weights33(id,N$delta[k]);ids<-character(nrow(B))
  for(i in seq_len(nrow(B))){
   b<-B[i,];key<-weights_key33(b);j<-match(key,keys)
   if(is.na(j)){
    objective<-sprintf("n%03d",sum(V$source=="NEW")+1L)
    r<-data.frame(objective_id=objective,w=sum(b[1:4]),as.list(b),source="NEW",check.names=FALSE)
    V<-rbind(V,r);keys<-c(keys,key);j<-nrow(V)
   }
   ids[i]<-V$objective_id[j]
  }
  z[[length(z)+1L]]<-data.frame(noise_id=N$noise_id[k],preference_id=cell_parts33(id)$pid,cell_id=id,objective_id=unique(ids))
 }
 rownames(V)<-NULL;list(vertices=V,cells=bind9(z))
}
# Convexity upper from the eight root vertices, to guard the new
# benchmark pricing: a = convex combination of low and high
# career-total endpoint axis vertices.
convex_upper33<-function(a,A){
 w<-a$w;v<-as.numeric(a[paste0("weight_",min27)])[1:4]/w;t<-(w-6/7)/(1-6/7)
 sum(c(v*(1-t),v*t)*A$upper[match(sprintf("o%02d",1:8),A$objective_id)])
}
# Convex decomposition into the old axis/within-pair midpoint
# vertices at the two adjacent career-total endpoints.
decomp33<-function(a){
 w<-a$w;b<-as.numeric(a[paste0("weight_",min27)])[1:4]/w
 u<-c(max(b[1]-b[2],0),max(b[2]-b[1],0),max(b[3]-b[4],0),max(b[4]-b[3],0),2*min(b[1],b[2]),2*min(b[3],b[4]))
 W<-c(6/7,13/14,1);j<-if(w<=W[2]+1e-12)1L else 2L;t<-max(0,min(1,(w-W[j])/(W[j+1]-W[j])))
 keys<-list(c(sprintf("o%02d",1:4),"m01","m02"),c(sprintf("m%02d",5:8),"m09","m10"),c(sprintf("o%02d",5:8),"m03","m04"))
 x<-data.frame(parent=c(keys[[j]],keys[[j+1]]),lambda=c(u*(1-t),u*t));x<-x[x$lambda>1e-14,];x$lambda<-x$lambda/sum(x$lambda)
 x
}
prob_costs33<-function(){C<-costs33();C[C$scale%in%c(0,.0001,.001,.002,.004,.008),]}
