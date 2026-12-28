source("baseline/m30/tests/reference30.R")
REFM31<-1e-6
# Independent rational geometry: form career shares from generators of
# the clipped orthant, then scale at the necessary endpoints.
ref_vertices31<-function(){
 V<-ref_vertices30();W<-rbind(c(13,13,0,0,2),c(0,0,13,13,2))/28
 colnames(W)<-paste0("weight_",ra28);rbind(V,data.frame(objective_id=c("m09","m10"),w=rowSums(W[,1:4]),W))
}
ref_pairs31<-function(){
 V<-ref_vertices31();out<-list()
 for(pid in c("p01","p02")){
  qq<-if(pid=="p01")1:2 else 1:3
  for(pair in combn(qq,2,simplify=FALSE))for(a in c("Y","N"))for(b in c("Y","N")){
   signs<-setNames(c(a,b),pair);G<-matrix(numeric(),0,4)
   for(j in 1:2){
    ij<-2*j-1:0;ij<-c(2*j-1,2*j)
    if(as.character(j)%in%names(signs)){
     v<-numeric(4);v[ij[if(signs[as.character(j)]=="Y")1 else 2]]<-1;w<-numeric(4);w[ij]<-.5;G<-rbind(G,v,w)
    }else{for(k in ij){v<-numeric(4);v[k]<-1;G<-rbind(G,v)}}
   }
   scale<-if(pid=="p01")6/7 else if(!"3"%in%names(signs))c(6/7,1)else if(signs["3"]=="Y")c(13/14,1)else c(6/7,13/14)
   for(s in scale)for(i in seq_len(nrow(G))){
    w<-c(G[i,]*s,1-s);k<-which(apply(V[paste0("weight_",ra28)],1,function(v)near_ref(w,v,1e-12)))
    check(length(k)==1,"REF31_VERTEX_LOOKUP")
    qs<-sprintf("q%02d",pair);out[[length(out)+1]]<-data.frame(preference_id=pid,q1=qs[1],a1=a,q2=qs[2],a2=b,cell_id=paste(pid,qs[1],a,qs[2],b,sep=":"),objective_id=V$objective_id[k])
   }
  }
 }
 do.call(rbind,out)
}
ref_trees31<-function(){
 Z<-list();L<-list()
 for(p in c("p01","p02")){
  qs<-sprintf("q%02d",1:if(p=="p01")2 else 3)
  for(q in c("STOP",qs)){
   opt<-if(q=="STOP")"STOP"else c("STOP",qs[qs!=q])
   for(y in opt)for(n in opt){
    k<-if(q=="STOP")paste(p,q,sep=":")else paste(p,q,y,n,sep=":")
    cl<-if(q=="STOP")"STOP"else if(y=="STOP"&&n=="STOP")"ONE"else if(y==n)"FIXED_TWO"else"ADAPTIVE"
    Z[[length(Z)+1]]<-data.frame(preference_id=p,tree_id=k,first=q,after_Y=y,after_N=n,class=cl)
    if(q=="STOP")L[[length(L)+1]]<-data.frame(preference_id=p,tree_id=k,path="ROOT",depth=0L,cell_id=p)else for(a in c("Y","N")){
     r<-if(a=="Y")y else n
     if(r=="STOP")L[[length(L)+1]]<-data.frame(preference_id=p,tree_id=k,path=a,depth=1L,cell_id=paste(p,q,a,sep=":"))else for(b in c("Y","N")){
      u<-if(q<r)c(q,a,r,b)else c(r,b,q,a)
      L[[length(L)+1]]<-data.frame(preference_id=p,tree_id=k,path=paste0(a,b),depth=2L,cell_id=paste(c(p,u),collapse=":"))
     }
    }
   }
  }
 }
 list(trees=do.call(rbind,Z),leaves=do.call(rbind,L))
}
ref_pair_opt31<-function(M){
 v<-min(apply(M,2,max))
 if(ncol(M)>1)for(j in 1:(ncol(M)-1L))for(k in (j+1L):ncol(M)){
  a<-M[,j];b<-M[,k];x<-c(0,1)
  if(length(a)>1L)for(i in 1:(length(a)-1L))for(h in (i+1L):length(a)){
   den<-(a[i]-b[i])-(a[h]-b[h]);if(abs(den)>1e-15){t<-(b[h]-b[i])/den;if(t>0&&t<1)x<-c(x,t)}
  }
  for(t in x)v<-min(v,max(t*a+(1-t)*b))
 }
 v
}
ref_menu31<-function(t,menu){
 if(menu=="ONE_OR_STOP")t$class%in%c("STOP","ONE")else if(menu=="STATIC_UP_TO_TWO")t$class%in%c("STOP","ONE","FIXED_TWO")else rep(TRUE,nrow(t))
}
