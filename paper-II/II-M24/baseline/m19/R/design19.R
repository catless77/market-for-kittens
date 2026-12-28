source("baseline/m17/R/design17.R")
source("baseline/m17/R/envelope17.R")
source("baseline/m18/R/design18.R")
source("baseline/m18/R/separate18.R")
# All six inherited contexts, same hidden information and flex truthful menu.
EPS19<-1e-8;GAP19<-2e-7;LIMIT19<-12L;BLOCK19<-20000L
read19<-function(){
 X<-read17();n<-c("worlds","kernels","demand","reach","reach_states","layers","marginal","panel_selection","full_bounds","trajectory_summary")
 A<-setNames(lapply(n,function(k)rd11("baseline/m17/expected",k)),n)
 old<-rd11("baseline/m18/expected","full_frontiers")
 gate9(nrow(old)==30&&sum(old$objective=="regret")==6,"M19_SCOPE")
 list(X=X,A=A,old=old)
}
scenario19<-function(A,sc){
 a<-A
 for(n in c("worlds","kernels","demand","reach","layers","marginal","panel_selection"))a[[n]]<-A[[n]][A[[n]]$scenario==sc,]
 a$reach_states<-A$reach_states[startsWith(A$reach_states$graph_id,paste0(sc,":")),]
 B<-envelope_bank17(a$worlds,a$marginal);B$demand<-a$demand
 list(A=a,B=B)
}
# Retain exact transition relation and state multiplicities, even when a group
# will be pruned without materializing its exponentially many paths.
layers19<-function(a,B){
 R<-split(a$reach,KEY18(a$reach$base_environment,a$reach$path_id))
 M<-split(a$marginal,KEY18(a$marginal$base_environment,a$marginal$path_id))
 L<-split(a$layers,KEY18(a$layers$base_environment,a$layers$path_id))
 RS<-split(a$reach_states$end,paste(a$reach_states$graph_id,a$reach_states$start,sep="|"))
 out<-vector("list",nrow(B$worlds));names(out)<-KEY18(B$worlds$base_environment,B$worlds$path_id)
 for(i in seq_along(out)){
  k<-names(out)[i];r<-R[[k]];m<-M[[k]];l<-L[[k]];init<-r$start[r$t==1]
  gate9(length(init)==1,"M19_INITIAL");H<-S<-T<-vector("list",4);last<-init;counts<-1
  for(t in 1:4){
   rr<-r[r$t==t,];mm<-m[m$t==t,];ll<-l[l$t==t,]
   ii<-match(last,rr$start);gate9(!anyNA(ii)&&length(last)==nrow(rr)&&all(counts==rr$prefix_count[ii]),"M19_PREFIX_BEFORE")
   ends<-lapply(rr$start[ii],function(st)if(!rr$activated[1])st else sort(RS[[paste(rr$graph_id[1],st,sep="|")]]))
   gate9(all(lengths(ends)==rr$endpoints[ii])&&!any(vapply(ends,anyDuplicated,1L)>0),"M19_ENDPOINTS")
   st<-sort(unique(mm$state));first<-mm[match(st,mm$state),];T[[t]]<-lapply(ends,match,table=st)
   ix<-unlist(T[[t]],use.names=FALSE);cc<-rowsum(rep(counts,lengths(ends)),ix,reorder=TRUE);gate9(identical(as.integer(rownames(cc)),seq_along(st))&&sum(cc)==ll$prefixes&&length(st)==ll$states&&all(as.numeric(cc)==first$prefix_count),"M19_PREFIX_AFTER")
   h<-matrix(NA_real_,length(st),12,dimnames=list(NULL,CATS18))
   for(s in c("L","H"))for(ac in c("basic","evidence")){
    q<-mm[mm$skill==s&mm$action==ac,];gate9(!anyDuplicated(q$state)&&setequal(q$state,st),"M19_KERNEL_STATE")
    h[,paste(s,ac,c("hire","flag","reject"))]<-as.matrix(q[match(st,q$state),c("hire","flag","reject")])
   }
   gate9(all(is.finite(h)&h>=-1e-12&h<=1+1e-12)&&max(abs(h[,1:4]+h[,5:8]+h[,9:12]-1))<1e-12,"M19_KERNEL_MASS")
   H[[t]]<-h;S[[t]]<-st;last<-st;counts<-as.numeric(cc)
  }
  out[[i]]<-list(H=H,S=S,T=T,n=sum(counts))
 }
 C<-data.frame(base_environment=B$worlds$base_environment,path_id=B$worlds$path_id,trajectories=vapply(out,`[[`,0.0,"n"))
 for(p in unique(C$path_id))gate9(sum(C$trajectories[C$path_id==p])==a$trajectory_summary$exact_trajectories[a$trajectory_summary$scenario==B$worlds$scenario[1]&a$trajectory_summary$path_id==p],"M19_PATH_COUNT")
 list(groups=out,counts=C)
}
# Enumerate a single group's valid sequences (integer index of endpoint per
# layer). Counts checked independently above. No Cartesian product shortcut.
seq19<-function(b){
 idx<-matrix(1L,1,1)
 for(t in 1:4){e<-b$T[[t]][idx[,ncol(idx)]];idx<-cbind(idx[rep(seq_len(nrow(idx)),lengths(e)),,drop=FALSE],as.integer(unlist(e,use.names=FALSE)))}
 idx<-idx[,-1,drop=FALSE];gate9(nrow(idx)==b$n&&!anyDuplicated(as.data.frame(idx)),"M19_FULL_SEQUENCE")
 idx
}
kernel19<-function(A){
 W<-A$worlds;K<-A$kernels
 out<-lapply(1:4,function(t){
  h<-matrix(NA_real_,nrow(W),12,dimnames=list(NULL,CATS18))
  for(s in c("L","H"))for(ac in c("basic","evidence")){
   q<-K[K$t==t&K$skill==s&K$action==ac,];i<-match(W$environment,q$environment)
   gate9(!anyNA(i)&&!anyDuplicated(q$environment),"M19_MASTER_KERNEL");h[,paste(s,ac,c("hire","flag","reject"))]<-as.matrix(q[i,c("hire","flag","reject")])
  };h
 });out
}
