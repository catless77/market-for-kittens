# M18 reads the sealed M17 inputs, without re-running or modifying stage games.
source("baseline/m17/R/design17.R")
source("baseline/m17/R/envelope17.R")
SC18<-"low_heavy_J3_B26"
EPS18<-1e-8
GAP18<-2e-7
LIMIT18<-12L
FALL18<-c("stop","work","outside","distress","default","wait")
Q18<-data.frame(context_id=c(rep("k003",2),rep("k009",3)),
 objective=c("employment_zero","employment_ten","employment_zero","employment_ten","mandate"),
 cap=c(0,.1,0,.1,.1),floor=c(0,0,0,0,.15),target=c(rep("employment",4),"utility"))
KEY18<-function(b,p)paste(b,p,sep="|")
CATS18<-as.vector(outer(c("L basic","L evidence","H basic","H evidence"),c("hire","flag","reject"),paste))
read18<-function(){
 X<-read17();A<-setNames(lapply(c("worlds","kernels","demand","reach","reach_states","layers","marginal","panel_selection","full_bounds","trajectory_summary"),function(n)rd11("baseline/m17/expected",n)),c("worlds","kernels","demand","reach","reach_states","layers","marginal","panel_selection","full_bounds","trajectory_summary"))
 for(n in c("worlds","kernels","demand","reach","layers","marginal","panel_selection"))A[[n]]<-A[[n]][A[[n]]$scenario==SC18,,drop=FALSE]
 gate9(nrow(A$worlds)==1602&&sum(A$worlds$feedback_id=="closure")==522,"M18_PANEL")
 B<-envelope_bank17(A$worlds,A$marginal);B$demand<-A$demand
 list(X=X,A=A,B=B)
}
# Enumerate all fixed endpoint sequences, with integer prefix counts checked at
# every layer. Each group is one labelled source/parameter/vacancy-path world.
bank18<-function(A,B){
 R<-split(A$reach,KEY18(A$reach$base_environment,A$reach$path_id))
 M<-split(A$marginal,KEY18(A$marginal$base_environment,A$marginal$path_id))
 L<-split(A$layers,KEY18(A$layers$base_environment,A$layers$path_id))
 RS<-split(A$reach_states$end,paste(A$reach_states$graph_id,A$reach_states$start,sep="|"))
 out<-vector("list",nrow(B$worlds));names(out)<-KEY18(B$worlds$base_environment,B$worlds$path_id)
 for(i in seq_along(out)){
  k<-names(out)[i];r<-R[[k]];m<-M[[k]];l<-L[[k]];init<-r$start[r$t==1]
  gate9(length(init)==1,"M18_INITIAL");seqs<-matrix(as.integer(init),1,1);H<-S<-vector("list",4)
  for(t in 1:4){
   rr<-r[r$t==t,];mm<-m[m$t==t,];ll<-l[l$t==t,];last<-seqs[,ncol(seqs)]
   gate9(setequal(last,rr$start)&&all(as.numeric(table(factor(last,levels=rr$start)))==rr$prefix_count),"M18_PREFIX_BEFORE")
   ends<-lapply(rr$start,function(st)if(!rr$activated[1])st else sort(RS[[paste(rr$graph_id[1],st,sep="|")]]))
   gate9(all(lengths(ends)==rr$endpoints)&&!any(vapply(ends,anyDuplicated,1L)>0),"M18_ENDPOINTS")
   ix<-match(last,rr$start);seqs<-cbind(seqs[rep(seq_len(nrow(seqs)),lengths(ends)[ix]),,drop=FALSE],as.integer(unlist(ends[ix],use.names=FALSE)))
   st<-sort(unique(mm$state));first<-mm[match(st,mm$state),];gate9(nrow(seqs)==ll$prefixes&&length(st)==ll$states&&all(as.numeric(table(factor(seqs[,ncol(seqs)],levels=st)))==first$prefix_count),"M18_PREFIX_AFTER")
   h<-matrix(NA_real_,length(st),12,dimnames=list(NULL,CATS18))
   for(s in c("L","H"))for(ac in c("basic","evidence")){
    q<-mm[mm$skill==s&mm$action==ac,];gate9(!anyDuplicated(q$state)&&setequal(q$state,st),"M18_KERNEL_STATE")
    h[,paste(s,ac,c("hire","flag","reject"))]<-as.matrix(q[match(st,q$state),c("hire","flag","reject")])
   }
   gate9(all(is.finite(h)&h>=-1e-12&h<=1+1e-12)&&max(abs(h[,1:4]+h[,5:8]+h[,9:12]-1))<1e-12,"M18_KERNEL_MASS")
   H[[t]]<-h;S[[t]]<-st
  }
  seqs<-seqs[,-1,drop=FALSE];gate9(!anyDuplicated(as.data.frame(seqs)),"M18_DUPLICATE_SEQUENCE")
  idx<-sapply(1:4,function(t)match(seqs[,t],S[[t]]));idx<-matrix(idx,nrow(seqs),4)
  gate9(!anyNA(idx),"M18_SEQUENCE_INDEX")
  # Expanded *only* for realized endpoint sequences, not public history trees.
  out[[i]]<-list(seq=seqs,idx=idx,H=H)
 }
 gate9(length(out)==360&&sum(vapply(out,function(x)nrow(x$seq),1L))==306108,"M18_FULL_COUNT")
 counts<-data.frame(base_environment=B$worlds$base_environment,path_id=B$worlds$path_id,trajectories=vapply(out,function(x)nrow(x$seq),1L))
 for(path in unique(counts$path_id))gate9(sum(counts$trajectories[counts$path_id==path])==A$trajectory_summary$exact_trajectories[A$trajectory_summary$scenario==SC18&A$trajectory_summary$path_id==path],"M18_PATH_COUNT")
 list(groups=out,counts=counts)
}
env18<-function(B,i,seq)paste("closure",B$worlds$path_id[i],B$worlds$base_environment[i],paste(seq,collapse="."),sep=":")
# Materialize a newly separated row exactly from M17 marginal endpoint kernels.
addworld18<-function(A,B,i,seq){
 w<-B$worlds[i,];w$environment<-env18(B,i,seq);w$feedback_id<-"closure"
 q<-A$marginal[A$marginal$base_environment==w$base_environment&A$marginal$path_id==w$path_id,]
 q<-q[q$state==seq[q$t],];gate9(nrow(q)==16,"M18_NEW_KERNEL")
 v<-A$demand[A$demand$path_id==w$path_id,];q$vacancies<-v$vacancies[match(q$t,v$t)];q$environment<-w$environment
 list(worlds=w[,names(A$worlds)],kernels=q[,names(A$kernels)])
}
