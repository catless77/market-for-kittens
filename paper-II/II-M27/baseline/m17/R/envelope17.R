# The marginal average is used solely to construct the UNION of possible
# public histories. The actual bound uses per-outcome min/max probabilities,
# not the average as a distribution over latent worlds.
envelope_bank17<-function(W,M){
 w<-W[W$feedback_id=="frozen",];w$environment<-paste("outer",w$path_id,w$base_environment,sep=":");w$feedback_id<-"outer"
 key<-c("scenario","base_environment","path_id","t","skill","action")
 x<-aggregate(cbind(hire,flag,reject,retain,screen,slots,applications,intake)~scenario+base_environment+path_id+t+skill+action,M,mean)
 x$environment<-paste("outer",x$path_id,x$base_environment,sep=":")
 low<-aggregate(cbind(hire,flag,reject)~scenario+base_environment+path_id+t+skill+action,M,min)
 high<-aggregate(cbind(hire,flag,reject)~scenario+base_environment+path_id+t+skill+action,M,max)
 list(worlds=w,kernels=x,low=low,high=high)
}
envelope_prob17<-function(g,b,sc){
 lookup<-list()
 for(t in 1:4)for(skill in c("L","H"))for(ac in c("basic","evidence")){
  q<-function(k){x<-k[k$scenario==sc&k$t==t&k$skill==skill&k$action==ac,];ix<-match(paste(g$worlds$base_environment,g$worlds$path_id),paste(x$base_environment,x$path_id));gate9(!anyNA(ix),"M17_ENVELOPE_LOOKUP");as.matrix(x[ix,c("hire","flag","reject")])}
  lookup[[paste(t,skill,ac)]]<-list(lo=q(b$low),hi=q(b$high))
 };lookup
}
# Replay a panel rule with a fixed truthful completion at previously
# unreachable histories. For each leaf its actual probability is bounded by
# the product of marginal event minima/maxima. No normalization of min/max.
envelope_eval17<-function(g,r,lookup,umin){
 active<-seq_len(nrow(g$N[[1]]));lo<-hi<-g$M[[1]];rw<-rep(0,length(active));completed<-0L
 for(t in 1:4){
  z<-g$G[[t]];n<-g$N[[t]];q<-r[r$t==t,];idx<-match(n$path[active],q$path);ac<-q$action[idx]
  for(i in which(is.na(idx))){
   av<-ACTION11[z$lookup[active[i],]>0];ac[i]<-c("stop","work","outside","distress","default","wait")[match(TRUE,c("stop","work","outside","distress","default","wait")%in%av)];completed<-completed+1L
  }
  chosen<-z$lookup[cbind(active,match(ac,ACTION11))];gate9(!anyNA(chosen)&&all(chosen>0),"M17_ENVELOPE_ACTION")
  e<-z$e[z$e$a%in%chosen,];parent<-z$a$node[e$a];pi<-match(parent,active);nextactive<-e$target
  p<-g$M[[t+1]][nextactive,,drop=FALSE]/g$M[[t]][parent,,drop=FALSE];p[!is.finite(p)]<-0
  l<-h<-p
  for(i in which(z$a$action[e$a]%in%c("basic","evidence"))){
   probs<-lookup[[paste(t,n$skill[parent[i]],z$a$action[e$a[i]])]];k<-match(sub("^[^:]+:","",e$label[i]),c("hire","flag","reject"))
   l[i,]<-probs$lo[,k];h[i,]<-probs$hi[,k]
  }
  lo<-lo[pi,,drop=FALSE]*l;hi<-hi[pi,,drop=FALSE]*h;rw<-rw[pi]+e$reward;active<-nextactive
 }
 F<-g$F[active,,drop=FALSE];u<-rw+F[,1];gate9(min(u)>=umin-1e-10&&all(colSums(lo)<=1+1e-9&colSums(hi)>=1-1e-9),"M17_ENVELOPE_MASS")
 E<-pmax(0,colSums(lo*F[,2]));D<-pmax(0,pmin(1,colSums(hi*F[,3]),1-colSums(lo*(1-F[,3]))));U<-umin+colSums(lo*(u-umin))
 data.frame(environment=g$env,employment_lower=E,distress_upper=D,utility_lower=U,completion_nodes=completed)
}
