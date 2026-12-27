source("baseline/m20/tests/reference20.R")
# Independent forward recursion on normalized public-history tree, using
# event labels and raw marginal probabilities, without production poly18.
ref_poly21<-function(g,rules,sup,S){
 pat<-list();weights<-list();eu<-list()
 for(j in seq_len(nrow(sup))){
  r<-rules[rules$column==sup$column[j],]
  walk<-function(t,node,m,reward,p){
   if(t==5){
    k<-length(pat)+1L;pat[[k]]<<-p;weights[[k]]<<-m;eu[[k]]<<-c(g$F[node,2],g$F[node,3],reward+g$F[node,1]-S)
    return(invisible(NULL))
   }
   z<-g$G[[t]];a<-r$action[match(g$paths[[t]][node],r$path)]
   if(is.na(a))a<-intersect(c("stop","work","outside","distress","default","wait"),z$action[z$node==node])[1]
   ai<-which(z$node==node&z$action==a);check(length(ai)==1,"REF21_ACTION")
   for(e in which(z$aidx==ai)){
    p0<-p
    if(a%in%c("basic","evidence")){
     p0[t]<-paste(skill_ref[g$S[[t]][node,2]],a,sub("^.*:","",g$paths[[t+1]][e]));v<-m
    }else v<-m*z$P[e,]
    walk(t+1,e,v,reward+z$rew[e],p0)
   }
  }
  walk(1,1,rep(sup$lambda[j],g$W),0,rep("-",4))
 }
 p<-do.call(rbind,pat);k<-apply(p,1,paste,collapse="|");mass<-do.call(rbind,weights);e<-do.call(rbind,eu)
 list(pattern=p[match(unique(k),k),,drop=FALSE],coef=lapply(1:3,function(j)rowsum(mass*e[,j],k,reorder=FALSE)))
}
ref_range21<-function(M,P,i,S){
 b<-P$pattern;l<-u<-rep(1,nrow(b))
 for(t in 1:4){
  z<-M[M$t==t,];idx<-which(b[,t]!="-")
  if(length(idx)){
   v<-vapply(unique(b[idx,t]),function(k){a<-strsplit(k," ",fixed=TRUE)[[1]];x<-z[z$skill==a[1]&z$action==a[2],a[3]];c(min(x),max(x))},numeric(2))
   l[idx]<-l[idx]*v[1,b[idx,t]];u[idx]<-u[idx]*v[2,b[idx,t]]
  }
 }
 c(E=sum(l*P$coef[[1]][,i]),D=sum(u*P$coef[[2]][,i]),U=S+sum(pmin(l*P$coef[[3]][,i],u*P$coef[[3]][,i])))
}
# Independent exact expansion for a single group, with raw relational joins.
ref_seq21<-function(A,B,i){
 a<-B$worlds[i,];r<-A$reach[A$reach$base_environment==a$base_environment&A$reach$path_id==a$path_id,]
 z<-merge(r[r$activated,],A$reach_states,by=c("graph_id","start"));f<-r[!r$activated,];f$end<-f$start;z<-rbind(z[,names(f)],f)
 q<-z[z$t==1,c("end"),drop=FALSE];names(q)<-"s1"
 for(t in 2:4){v<-z[z$t==t,c("start","end")];names(v)<-c(paste0("s",t-1),paste0("s",t));q<-merge(q,v,by=paste0("s",t-1),sort=FALSE)}
 q<-q[do.call(order,q[paste0("s",1:4)]),paste0("s",1:4)];check(!anyDuplicated(q),"REF21_SEQUENCE")
 q$group<-i;q
}
ref_b21<-function(A,B,q){
 P<-lapply(1:4,function(t){
  M<-A$marginal[A$marginal$t==t,];g<-match(keys(M,c("base_environment","path_id")),keys(B$worlds,c("base_environment","path_id")));p<-list()
  for(skill in c("L","H"))for(ac in c("basic","evidence")){
   j<-which(M$skill==skill&M$action==ac);k<-match(paste(q$group,q[[paste0("s",t)]]),paste(g[j],M$state[j]));check(!anyNA(k),"REF21_KERNEL")
   for(event in c("hire","flag","reject"))p[[paste(skill,ac,event)]]<-M[[event]][j[k]]
  };p
 })
 list(seq=q,P=P)
}
ref_panel21<-function(A,B){
 a<-A$worlds[A$worlds$feedback_id=="closure",];v<-strsplit(sub("^.*:","",a$environment),"\\.")
 q<-as.data.frame(do.call(rbind,lapply(v,as.integer)));names(q)<-paste0("s",1:4)
 q$group<-match(keys(a,c("base_environment","path_id")),keys(B$worlds,c("base_environment","path_id")));check(!anyNA(q$group),"REF21_PANEL_GROUP")
 for(i in seq_len(nrow(q))){
  r<-A$reach[A$reach$base_environment==a$base_environment[i]&A$reach$path_id==a$path_id[i],];last<-r$start[r$t==1]
  for(t in 1:4){
   z<-r[r$t==t&r$start==last,];check(nrow(z)==1,"REF21_PANEL_PREFIX")
   s<-q[[paste0("s",t)]][i];ok<-if(z$activated)s%in%A$reach_states$end[A$reach_states$graph_id==z$graph_id&A$reach_states$start==last]else s==last
   check(ok,"REF21_PANEL_MEMBERSHIP");last<-s
  }
 }
 ref_b21(A,B,q)
}
