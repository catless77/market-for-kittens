# Generalize M24's four-support threshold to a nonuniform set of supports.
threshold25<-function(z,S,old=c(0,Inf),delta=DELTA25){
 z<-z[order(z$w),]
 a<-threshold24(z,S,delta)
 lo<-max(a[1],old[1]);hi<-min(a[2],old[2])
 gate9(lo<=hi+1e-7,"M25_THRESHOLD_INTERSECTION")
 c(lower=lo,upper=hi)
}
# All feasible supporting lines under the pure or flex family. The
# maximum of their affine values is a valid lower envelope. For pure,
# it includes lines from EVERY available pure root class.
line_cross25<-function(z){
 m<-z$E-z$U;b<-z$U;out<-numeric()
 if(nrow(z)>1)for(i in 1:(nrow(z)-1L))for(j in (i+1L):nrow(z)){
  den<-m[i]-m[j]
  if(abs(den)>1e-15){v<-(b[j]-b[i])/den;if(v>0&&v<1)out<-c(out,v)}
 }
 sort(unique(out))
}
family25<-function(F,kind){
 k<-if(kind=="pure")setdiff(CL25,"flex")else"flex"
 all<-F[F$class%in%k,];cr<-line_cross25(all);out<-list()
 for(a in k){
  z<-all[all$class==a,];if(!nrow(z))next
  z<-z[order(z$w),]
  for(j in seq_len(nrow(z)-1L)){
   l<-z$w[j];r<-z$w[j+1L]
   w<-sort(unique(c(l,r,cr[cr>l&cr<r])))
   uc<-chord24(z,j,w)
   lc<-vapply(w,function(t)lower24(all,t),0.0)
   g<-uc-lc
   # An individual class chord may lie below the global attainable
   # pure lower. Only the MAX class chord defines a valid pure upper.
   i<-which.max(g)
   out[[length(out)+1L]]<-data.frame(family=kind,class=a,left=l,right=r,w=w[i],gap=g[i])
  }
 }
 z<-bind9(out);z<-z[which.max(z$gap),]
 gate9(z$gap>=-1e-7,"M25_FAMILY_NESTING");z$gap<-max(0,z$gap);z
}
select25<-function(F){
 a<-family25(F,"pure");b<-family25(F,"flex")
 z<-rbind(a,b);z[which.max(z$gap),]
}
