source("baseline/m20/R/design20.R")
SC21<-"high_heavy_J2_B26"
EPS21<-1e-8; SEP21<-1e-10; RES21<-2e-4; MAXQ21<-16L
read21<-function(){
 x<-read20()
 x$design<-bind9(lapply(c("k002","k008"),function(id)data.frame(context_id=id,slice=c("d00","d10","d10_r025"),cap=c(0,.1,.1),regret_cap=c(Inf,Inf,x$refined$upper[x$refined$context_id==id]+.025))))
 x
}
# One event probability per period in each monomial; the interval enclosing
# the whole group does not assume the separate extrema are jointly attainable.
# Center U at the known-world constant S using exact probability normalization.
bounds21<-function(poly,b,i,S){
 z<-cbind(E=poly$E[,i],D=poly$D[,i],U=poly$U[,i]-S*poly$mass[,i])
 lo<-hi<-rep(1,nrow(z))
 for(t in 1:4){
  j<-which(poly$pat[,t]>0)
  if(length(j)){lo[j]<-lo[j]*apply(b$H[[t]],2,min)[poly$pat[j,t]];hi[j]<-hi[j]*apply(b$H[[t]],2,max)[poly$pat[j,t]]}
 }
 c(E=sum(lo*z[,1]),D=sum(hi*z[,2]),U=S+sum(pmin(lo*z[,3],hi*z[,3])))
}
# Materialize only groups not certified by the interval bound.
# Exact replay by fixed trajectory, vectorized in bounded blocks.
exact21<-function(poly,b,i){
 ids<-seq19(b);ex<-c(E=Inf,D=-Inf,U=Inf);where<-matrix(NA_integer_,3,4,dimnames=list(names(ex),NULL));err<-0
 for(start in seq.int(1,nrow(ids),by=20000L)){
  ii<-start:min(start+19999L,nrow(ids));s<-ids[ii,,drop=FALSE];N<-nrow(s)
  P<-matrix(1,N,nrow(poly$pat))
  for(t in 1:4){j<-which(poly$pat[,t]>0);if(length(j))P[,j]<-P[,j,drop=FALSE]*b$H[[t]][s[,t],poly$pat[j,t],drop=FALSE]}
  v<-P%*%cbind(poly$mass[,i],poly$E[,i],poly$D[,i],poly$U[,i]);err<-max(err,max(abs(v[,1]-1)))
  gate9(err<1e-10&&all(v[,2:3]>=-1e-10&v[,2:3]<=1+1e-10),"M21_MASS")
  a<-c(which.min(v[,2]),which.max(v[,3]),which.min(v[,4]));z<-c(E=v[a[1],2],D=v[a[2],3],U=v[a[3],4])
  for(k in 1:3)if(if(k==2)z[k]>ex[k]else z[k]<ex[k]){ex[k]<-z[k];where[k,]<-s[a[k],]}
 }
 sq<-t(apply(where,1,function(s)vapply(1:4,function(t)b$S[[t]][s[t]],0.0)))
 list(ex=ex,seq=sq,error=err)
}
# Master extremes are attained in true worlds. Pruning never substitutes
# a relaxed sequence. Conservative full bounds also include roundoff margin.
separate21<-function(outer,L,poly,m,master,S){
 attained<-c(E=min(m[,"E"]),D=max(m[,"D"]),U=min(m[,"U"]))
 ix<-c(which.min(m[,"E"]),which.max(m[,"D"]),which.min(m[,"U"]))
 env<-setNames(master$worlds$environment[ix],names(attained));bound<-attained
 rows<-vector("list",length(L$groups));sq<-matrix(NA_integer_,3,4,dimnames=list(names(attained),NULL));gi<-rep(NA_integer_,3)
 for(i in seq_along(L$groups)){
  b<-L$groups[[i]];lo<-bounds21(poly,b,i,S);method<-"GROUP_INTERVAL";v<-lo;err<-NA_real_
  if(lo["E"]<attained["E"]-SEP21||lo["D"]>attained["D"]+SEP21||lo["U"]<attained["U"]-SEP21){
   z<-exact21(poly,b,i);v<-z$ex;method<-"EXACT_GROUP";err<-z$error
   for(k in 1:3)if(if(k==2)v[k]>attained[k]+1e-12 else v[k]<attained[k]-1e-12){attained[k]<-v[k];sq[k,]<-z$seq[k,];gi[k]<-i;env[k]<-env18(outer,i,sq[k,])}
  }
  bound<-c(E=min(bound["E"],v["E"]),D=max(bound["D"],v["D"]),U=min(bound["U"],v["U"]))
  rows[[i]]<-cbind(L$counts[i,],method=method,interval_E=unname(lo["E"]),interval_D=unname(lo["D"]),interval_U=unname(lo["U"]),cert_E=unname(v["E"]),cert_D=unname(v["D"]),cert_U=unname(v["U"]),mass_error=err)
 }
 # Include the attained values themselves. Clipping a sub-ulp negative E
 # or D is valid since probabilities lie in [0,1].
 bound<-c(E=max(0,min(bound["E"],attained["E"])),D=min(1,max(bound["D"],attained["D"])),U=min(bound["U"],attained["U"]))
 gate9(max(abs(bound-attained))<=SEP21+1e-11,"M21_SEPARATOR_GAP")
 list(ex=bound,attained=attained,env=env,group=gi,seq=sq,groups=bind9(rows),terms=nrow(poly$pat),completed=poly$completed)
}
