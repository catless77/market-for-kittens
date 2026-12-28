source("baseline/m32/tests/reference32.R")
REFM33<-1e-6
# Independent five-dimensional vertex construction in a coordinates:
# no product-simplex decomposition, active equalities from original
# inequalities, including career total interval and signed bands.
ref_geom33<-function(V){
 cc<-unique(c(ref_cells30()$cell_id,ref_pairs31()$cell_id));ids<-list()
 wc<-paste0("weight_",ra28);W<-as.matrix(V[wc])
 for(k in 1:3)for(cell in cc){
  delta<-c(.1,.25,.5)[k];z<-strsplit(cell,":",fixed=TRUE)[[1]];pid<-z[1];q<-z[seq_along(z)%%2==0];ans<-z[seq_along(z)>1&seq_along(z)%%2==1]
  A<-diag(5);b<-rep(0,5);w<-c(1,1,1,1,0);H<-matrix(rep(1,5),1);h<-1
  if(pid=="p01"){H<-rbind(H,w);h<-c(h,6/7)}else{A<-rbind(A,w,-w);b<-c(b,6/7,-1)}
  for(i in seq_along(q)){
   s<-if(ans[i]=="Y")1 else -1
   if(q[i]=="q03"){A<-rbind(A,s*w);b<-c(b,if(s==1)(13-delta)/14 else -(13+delta)/14)}
   else {v<-if(q[i]=="q01")c(1,-1,0,0,0)else c(0,0,1,-1,0);A<-rbind(A,s*v+delta*w);b<-c(b,0)}
  }
  v0<-character()
  for(ix in combn(seq_len(nrow(A)),5-nrow(H),simplify=FALSE)){
   Q<-rbind(H,A[ix,,drop=FALSE]);if(abs(det(Q))<1e-10)next
   a<-as.vector(solve(Q,c(h,b[ix])));if(any(A%*%a<b-1e-9))next
   j<-which(apply(W,1,function(v)max(abs(v-a))<1e-9));check(length(j)==1,"REF33_VERTEX_LOOKUP");v0<-c(v0,V$objective_id[j])
  }
  check(length(v0)>0,"REF33_EMPTY_CELL")
  ids[[length(ids)+1L]]<-data.frame(noise_id=sprintf("I%02d",k),preference_id=pid,cell_id=cell,objective_id=unique(v0))
 }
 do.call(rbind,ids)
}
ref_profiles33<-function(){
 k<-ref_cost32();k<-k[k$profile_id%in%c("k01","k05"),];sc<-c(0,.000025,.0001,.00025,.0005,.001,.002,.003,.004,.006,.008,.016,.032)
 do.call(rbind,lapply(seq_len(nrow(k)),function(i)data.frame(profile_id=k$profile_id[i],cost_id=sprintf("c%02d",seq_along(sc)),scale=sc,c_q01=sc*k$m_q01[i],c_q02=sc*k$m_q02[i],c_q03=sc*k$m_q03[i])))
}
# The inherited phase29 solver admits raw numerical mixture mass error
# <1e-8. Interpret exported positive weights as normalized probabilities
# before checking the actual restricted-master primal. This avoids
# relaxing any dual/pricing or primal metric test for a tiny mass residual.
ref_lp33<-function(g,n,sup,du,b,values,cap){
 check(nrow(sup)>0&&all(is.finite(sup$lambda))&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-8,"REF33_RAW_SUPPORT_MASS")
 sup$lambda<-sup$lambda/sum(sup$lambda)
 ref_lp30(g,n,sup,du,b,values,cap)
}
