# Inherit independent normalized reference and M18 relational/forward replay.
# No production M19 or M18 sources are imported.
source("baseline/m18/tests/reference18.R")
read_ref19<-function(){
 n<-c("worlds","kernels","demand","reach","reach_states","layers","marginal","trajectory_summary")
 setNames(lapply(n,function(k)readt("baseline/m17/expected",k)),n)
}
ref_input19<-function(A,sc){
 a<-A
 for(n in c("worlds","kernels","demand","reach","layers","marginal"))a[[n]]<-A[[n]][A[[n]]$scenario==sc,]
 a$reach_states<-A$reach_states[startsWith(A$reach_states$graph_id,paste0(sc,":")),]
 W<-a$worlds[a$worlds$feedback_id=="frozen",];W$environment<-paste("outer",W$path_id,W$base_environment,sep=":");W$feedback_id<-"outer"
 M<-a$marginal;C<-aggregate(M[c("hire","flag","reject","retain")],M[c("scenario","base_environment","path_id","t","skill","action")],mean)
 C$environment<-paste("outer",C$path_id,C$base_environment,sep=":")
 list(A=a,B=list(worlds=W,kernels=C,demand=a$demand))
}
# Weighted relational join independently validates *all* layer counts,
# including pruned groups, without enumerating the J2 Cartesian-sized support.
ref_count19<-function(A,B){
 r<-A$reach
 z<-merge(r[r$activated,],A$reach_states,by=c("graph_id","start"))
 f<-r[!r$activated,];f$end<-f$start;z<-rbind(z[,names(f)],f)
 key<-c("base_environment","path_id");group<-function(x)match(keys(x,key),keys(B$worlds,key))
 z$group<-group(z);check(!anyNA(z$group),"REF19_GROUP")
 # independently compare every predecessor multiplicity, endpoint degree,
 # and successor prefix to the inherited relation.
 p<-unique(z[z$t==1,c("group","start")]);p$n<-1
 for(t in 1:4){
  x<-z[z$t==t,c("group","start","end","prefix_count","endpoints")]
  check(!anyDuplicated(x[c("group","start","end")]),"REF19_EDGE_DUP")
  q<-aggregate(end~group+start,x,length);names(q)[3]<-"degree"
  ref<-unique(x[c("group","start","endpoints","prefix_count")])
  q<-merge(q,ref,by=c("group","start"));check(all(q$degree==q$endpoints),"REF19_EDGE_DEGREE")
  compare(p,transform(ref,n=prefix_count)[names(p)],c("group","start"),"REF19 predecessor counts")
  j<-merge(p,x,by=c("group","start"));n<-aggregate(n~group+end,j,sum);names(n)[2]<-"state"
  M<-A$marginal[A$marginal$t==t&A$marginal$skill=="L"&A$marginal$action=="basic",];M$group<-group(M)
  check(length(unique(n$group))==nrow(B$worlds),"REF19_LAYER_GROUPS")
  compare(n,transform(M,n=prefix_count)[names(n)],c("group","state"),"REF19 successor counts")
  names(n)[2]<-"start";p<-n
 }
 C<-aggregate(n~group,p,sum);C<-C[match(seq_len(nrow(B$worlds)),C$group),]
 data.frame(base_environment=B$worlds$base_environment,path_id=B$worlds$path_id,trajectories=C$n)
}
# Distinct implementation of local events: original reference ref_events
# with numeric state vectors, no production dummy graph or state compression.
ref_dp19<-function(d,ca,P,train,rect=FALSE){
 d$dyn<-as.list(d$dyn)
 for(k in c("H","outside_reward","train_tokens","bridge_net","bridge_reward"))d$dyn[[k]]<-ca[[k]]
 d$dyn$train_success<-train
 retain<-d$retention$retention[match(paste(skill_ref,"basic"),paste(d$retention$type,d$retention$action))]
 n<-if(rect)1L else length(P[[1]][[1]])
 cache<-new.env(parent=emptyenv())
 V<-function(t,s){
  key<-paste(c(t,s),collapse=":")
  got<-get0(key,cache,inherits=FALSE);if(!is.null(got))return(got)
  if(t==5){v<-rep(ref_reward(s,d)[1],n);assign(key,v,cache);return(v)}
  p<-P[[t]];w<-length(p[[1]])
  Q<-list(W=w,q=function(skill,ac,col)if(col=="retain")rep(retain[skill],w)else p[[paste(skill_ref[skill],ac,col)]])
  e<-ref_events(s,d,Q,"none")
  if(s[1]==1&&s[4]>=1){ns<-s;ns[4]<-ns[4]+ca$bridge_net;e$bridge<-list(list(label="bridge",p=rep(1,w),r=ca$bridge_reward,s=ns))}
  best<-rep(-Inf,n)
  for(a in names(e)){
   q<-e[[a]];v<-numeric(w);mass<-numeric(w)
   for(j in q){mass<-mass+j$p;v<-v+j$p*(d$dyn$discount^(t-1)*j$r+V(t+1,j$s))}
   check(max(abs(mass-1))<1e-10,"REF19_EVENT_MASS")
   best<-pmax(best,if(rect)max(v)else v)
  }
  assign(key,best,cache);best
 }
 V(1,c(1,1,0,ca$cash,0,0,0))
}
# Construct reference array-of-vectors directly from keyed raw kernel rows.
ref_kernel19<-function(K,W,group=FALSE){
 lapply(1:4,function(t){
  x<-K[K$t==t,];p<-list()
  for(skill in c("L","H"))for(ac in c("basic","evidence")){
   m<-x[x$skill==skill&x$action==ac,];i<-if(group)match(W,m$state)else match(W,m$environment)
   check(!anyNA(i)&&length(unique(i))==length(i),"REF19_KERNEL_KEY")
   for(event in c("hire","flag","reject"))p[[paste(skill,ac,event)]]<-m[[event]][i]
  };p
 })
}
# Rectangular group supports can have different numbers of endpoint states
# each period; construct the vector list independently per layer.
ref_rect19<-function(d,ca,M,train){
 P<-lapply(1:4,function(t){
  x<-M[M$t==t,];st<-sort(unique(x$state));p<-list()
  for(skill in c("L","H"))for(ac in c("basic","evidence")){
   m<-x[x$skill==skill&x$action==ac,];i<-match(st,m$state);check(!anyNA(i),"REF19_RECT_KEY")
   for(event in c("hire","flag","reject"))p[[paste(skill,ac,event)]]<-m[[event]][i]
  };p
 })
 ref_dp19(d,ca,P,train,TRUE)
}
ref_exact19<-function(d,ca,bank,W){
 # All J3 trajectories (even groups the production stop sandwich pruned).
 n<-nrow(bank$seq);out<-numeric(n)
 for(k in seq.int(1,n,by=20000L)){
  i<-k:min(n,k+19999L);P<-lapply(bank$P,function(p)lapply(p,`[`,i))
  out[i]<-ref_dp19(d,ca,P,W$train_success[bank$seq$group[i]])
 };out
}
# Count the entire all-events tree with independent explicit reference state
# transitions, retaining the number of unrolled histories at each layer.
ref_dag19<-function(d,ca){
 d$dyn<-as.list(d$dyn)
 for(k in c("H","outside_reward","train_tokens","bridge_net","bridge_reward"))d$dyn[[k]]<-ca[[k]]
 d$dyn$train_success<-.5
 root<-matrix(c(1,1,0,ca$cash,0,0,0),1);s<-root;N<-nrow(s);H<-N
 Q<-list(W=1,q=function(skill,ac,col)if(col=="retain")d$retention$retention[match(paste(skill_ref[skill],"basic"),paste(d$retention$type,d$retention$action))]else 1/3)
 for(t in 1:4){
  leaf<-list()
  for(i in seq_len(nrow(s))){
   z<-ref_events(s[i,],d,Q,"none")
   if(s[i,1]==1&&s[i,4]>=1){ns<-s[i,];ns[4]<-ns[4]+ca$bridge_net;z$bridge<-list(list(s=ns))}
   for(a in z)for(j in a)leaf[[length(leaf)+1L]]<-j$s
  }
  s<-do.call(rbind,leaf);N<-c(N,nrow(unique(s)));H<-c(H,nrow(s))
 }
 data.frame(context_id=ca$context_id,t=1:5,states=N,histories=H)
}
# Audit a regret master with the independent normalized-history exact pricing
# auditor and reference replay, retaining positive-regret orientation outside.
ref_master19<-function(g,s,sup,rule,du,first,oracle){
 check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-10,"REF19_SUPPORT")
 z<-lapply(sup$column,function(c)ref_replay15(g,rule[rule$column==c,],"flex"));names(z)<-sup$column
 V<-do.call(rbind,lapply(z,`[[`,"v"));rownames(V)<-sup$column;F<-lapply(z,`[[`,"first")
 v<-as.numeric(crossprod(sup$lambda,V));m<-mat_ref(v,g$W);G<-ref_guarantees15(m,oracle)
 a<-data.frame(objective="regret",cap=1,floor=0,status="OPTIMAL_CERTIFIED",lower=-s$restricted_regret,upper=s$negative_master_upper,gap=s$negative_master_upper+s$restricted_regret,employment=unname(G["employment"]),distress=unname(G["distress"]),utility=unname(G["utility"]),regret=unname(G["regret"]))
 b<-s[c("price","iterations","columns")]
 q<-ref_phase15(g,"flex",oracle,a,b,du,sup,V,F)
 check(setequal(first$action,ACTIONS)&&near_ref(first$probability,as.numeric(q$first[1,match(paste0("first_",first$action),colnames(q$first))]),1e-9),"REF19_FIRST")
 check(near_ref(s$first_stop,first$probability[first$action=="stop"],1e-10),"REF19_FIRST_STOP")
 m
}
