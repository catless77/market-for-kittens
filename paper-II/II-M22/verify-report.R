options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("baseline/m17/tests/reference17.R")
r<-function(n)readt(dir,n)
D<-r("design");C<-r("contexts");Q<-r("queries");F<-r("first_actions");A<-r("advantages");T<-r("preference_thresholds");E<-r("endpoints");W<-r("tightened_thresholds")
delta<-.001
num<-function(d,n)as.numeric(d[n])
key<-c("context_id","lambda")
q<-Q[is.finite(Q$lambda),]
check(nrow(A)==175&&!anyDuplicated(keys(A,key))&&setequal(A$query_id,q$query_id),"REF22_ADVANTAGE_SCOPE")
compare(A[names(q)],q,"query_id","REF22 original queries")
for(i in seq_len(nrow(A))){
 a<-A[i,];d<-D[D$context_id==a$context_id,];S<-C$stop_utility[C$context_id==a$context_id]
 compare(a[names(d)],d,"context_id","REF22 advantage design")
 ex<-pmax(0,num(a,c("lower","upper"))*(1+a$lambda)-S)
 status<-if(ex[1]>delta)"MATERIAL_CONTINUATION"else if(ex[2]<=delta)"EXIT_WITHIN_TOL"else"UNRESOLVED"
 check(near_ref(c(a$stop_utility,a$advantage_lower,a$advantage_upper),c(S,ex),1e-10)&&a$decision==status,"REF22_ADVANTAGE")
 f<-F[F$run_id==a$witness_run,];act<-c("basic","train","build","bridge","wait","stop")
 check(near_ref(num(a,paste0("first_",act)),f$probability[match(act,f$action)],1e-10),"REF22_FIRST_ACTIONS")
}
# Separate vectorization of all feasible-line and certified-upper chord
# crossing bounds, including the global maximum-employment Lipschitz bound.
ref_threshold<-function(z,S){
 e<-min(z$upper[is.infinite(z$lambda)])
 check(is.finite(e)&&e>0,"REF22_E_ENDPOINT")
 b<-z[is.finite(z$lambda),];x<-b$lambda;y<-pmax(0,(1+x)*b$upper-S)
 ij<-expand.grid(i=seq_along(x),j=seq_along(x));ij<-ij[x[ij$i]<x[ij$j]&y[ij$i]<=delta,]
 u<-y[ij$i];v<-y[ij$j];a<-x[ij$i];c<-x[ij$j]
 t<-ifelse(v<=delta,c,a+(c-a)*(delta-u)/(v-u))
 lo<-max(c(0,x[y<=delta]+(delta-y[y<=delta])/e,t))
 i<-z$E>1e-12
 hi<-if(any(z$U-S>delta))0 else min(pmax(0,(S+delta-z$U[i])/z$E[i]),Inf)
 c(lo,hi)
}
old20<-readt("baseline/m20/expected","queries");old21<-readt("baseline/m21/expected","queries");oldE<-readt("baseline/m21/combined","endpoints")
oldD<-readt("config","equilibrium-contexts");map<-c(s001="k001",s003="k007",s004="k002",s006="k008",s007="k003",s009="k009")
for(n in list(T,E,W))check(nrow(n)==35&&!anyDuplicated(n$context_id)&&setequal(n$context_id,D$context_id),"REF22_THRESHOLD_SCOPE")
bounds<-matrix(NA_real_,nrow(D),2)
for(i in seq_len(nrow(D))){
 d<-D[i,];id<-d$context_id;s<-T[T$context_id==id,];e<-E[E$context_id==id,];w<-W[W$context_id==id,];q<-Q[Q$context_id==id,];S<-C$stop_utility[C$context_id==id]
 compare(s[names(d)],d,"context_id","REF22 threshold design");compare(e[names(d)],d,"context_id","REF22 endpoint design")
 v<-q[is.infinite(q$lambda),];u<-q[q$lambda==0,]
 check(near_ref(num(e,c("stop_utility","max_E_lower","max_E_upper","max_U_lower","max_U_upper","utility_at_E_witness","employment_at_U_witness")),c(S,v$lower,v$upper,u$lower,u$upper,v$U,u$E),1e-12),"REF22_ENDPOINT")
 z<-ref_threshold(q,S);check(near_ref(num(s,c("lambda_lower","lambda_upper","gap")),c(z,diff(z)),1e-8)&&near_ref(num(w,c("raw_lower","raw_upper")),z,1e-8)&&z[1]<=z[2]+1e-7,"REF22_THRESHOLD")
 status<-if(diff(z)<=.05)"NARROW_BRACKET"else if(is.finite(z[2]))"BRACKETED"else"RIGHT_CENSORED";check(s$status==status,"REF22_THRESHOLD_STATUS")
 if(id%in%names(map)){
  k<-map[[id]];od<-oldD[oldD$context_id==k,];cols<-c("scenario","cash","bridge_net","bridge_reward","H","outside_reward","train_tokens")
  check(all(as.character(d[cols])==as.character(od[cols]))&&d$path_set=="full"&&d$cap==.1,"REF22_INHERITED_INPUTS")
  p<-oldE[oldE$context_id==k&oldE$slice=="d10",]
  check(v$lower<=p$max_E_upper+1e-8&&v$upper>=p$max_E_lower-1e-8&&u$lower<=p$max_U_upper+1e-8&&u$upper>=p$max_U_lower-1e-8,"REF22_INHERITED_ENDPOINT")
  old<-if(d$J=="J2")old21 else old20;old<-old[old$context_id==k&old$slice=="d10",];check(nrow(old)>0&&all(old$cap==.1&is.infinite(old$regret_cap))&&w$inherited_queries==nrow(old),"REF22_INHERITED_QUERY_SCOPE")
  old$lambda<-ifelse(old$w==1,Inf,old$w/(1-old$w));sel<-c("lambda","E","U","lower","upper");zz<-ref_threshold(rbind(q[sel],old[sel]),S)
  z<-c(max(z[1],zz[1]),min(z[2],zz[2]))
 }else check(w$inherited_queries==0,"REF22_INHERITED_QUERY_SCOPE")
 check(near_ref(num(w,c("augmented_lower","augmented_upper")),z,1e-8),"REF22_AUGMENTATION");bounds[i,]<-z
 a<-A[A$context_id==id,];a<-a[order(a$lambda),]
 check(all(head(a$advantage_lower,-1)<=tail(a$advantage_upper,-1)+1e-8),"REF22_PREFERENCE_MONOTONE")
}
# Independently construct adjacent order edges by comparing case pairs.
G<-r("threshold_order");g<-list();path_rank<-c(flat=1,mild=2,full=3)
for(i in seq_len(nrow(D)))for(j in seq_len(nrow(D))){
 a<-D[i,];b<-D[j,]
 same<-a$J==b$J&&a$cash==b$cash&&a$train_tokens==b$train_tokens&&a$bridge_net==b$bridge_net&&a$bridge_reward==b$bridge_reward
 if(!same)next
 why<-NA_character_
 if(a$axis%in%c("base","path_support")&&b$axis%in%c("base","path_support")&&a$outside_reward==b$outside_reward&&path_rank[b$path_set]==path_rank[a$path_set]+1)why<-"NESTED_PATH_SUPPORT"
 if(a$J=="J3"&&a$path_set=="full"&&b$path_set=="full"&&b$outside_reward>a$outside_reward){
  c<-D[D$J==a$J&D$cash==a$cash&D$train_tokens==a$train_tokens&D$bridge_net==a$bridge_net&D$bridge_reward==a$bridge_reward&D$path_set=="full",]
  if(!any(c$outside_reward>a$outside_reward&c$outside_reward<b$outside_reward))why<-"OUTSIDE_REWARD_MONOTONIC"
 }
 if(!is.na(why)){
  g[[length(g)+1L]]<-data.frame(lower_context=a$context_id,upper_context=b$context_id,reason=why)
  x<-Q[Q$context_id==a$context_id,];y<-Q[Q$context_id==b$context_id,]
  if(why=="NESTED_PATH_SUPPORT")check(all(x$upper>=y$lower-1e-8),"REF22_NESTED_SUPPORT")
  else{
   x<-A[A$context_id==a$context_id,];y<-A[A$context_id==b$context_id,]
   check(all(x$advantage_upper>=y$advantage_lower-1e-8)&&all(x$advantage_lower-y$advantage_upper<=sum(.85^(1:3))*(b$outside_reward-a$outside_reward)+1e-8),"REF22_OUTSIDE_MONOTONIC")
   x<-E[E$context_id==a$context_id,];y<-E[E$context_id==b$context_id,]
   check(x$max_E_upper>=y$max_E_lower-1e-8&&y$max_E_upper>=x$max_E_lower-1e-8,"REF22_REWARD_E_INVARIANCE")
  }
 }
}
compare(G,do.call(rbind,g),c("lower_context","upper_context"),"REF22 threshold edges")
reach<-diag(TRUE,nrow(D));ij<-cbind(match(G$lower_context,D$context_id),match(G$upper_context,D$context_id));reach[ij]<-TRUE
for(k in seq_len(nrow(D)))reach<-reach|outer(reach[,k],reach[k,],"&")
for(i in seq_len(nrow(D))){
 w<-W[W$context_id==D$context_id[i],];z<-c(max(bounds[reach[,i],1]),min(bounds[reach[i,],2]))
 check(near_ref(num(w,c("lambda_lower","lambda_upper","gap")),c(z,diff(z)),1e-8)&&z[1]<=z[2]+1e-7,"REF22_TIGHTENED_THRESHOLD")
 check(w$status==if(diff(z)<=.05)"NARROW_BRACKET"else"BRACKETED","REF22_TIGHTENED_STATUS")
}
Z<-r("contrasts");SC<-r("support_contrasts");TC<-r("threshold_contrasts")
check(nrow(Z)==32&&nrow(SC)==160&&nrow(TC)==32&&!anyDuplicated(Z$context_id)&&!anyDuplicated(keys(SC,key))&&!anyDuplicated(TC$context_id),"REF22_CONTRAST_SCOPE")
check(setequal(Z$context_id,D$context_id[!D$context_id%in%c("s001","s004","s007")])&&setequal(Z$context_id,SC$context_id)&&setequal(Z$context_id,TC$context_id),"REF22_CONTRAST_SET")
for(i in seq_len(nrow(Z))){
 z<-Z[i,];d<-D[D$context_id==z$context_id,];b<-D[D$J==d$J&D$axis=="base"&D$cash==if(d$axis=="base")2 else d$cash,]
 check(nrow(b)==1&&z$reference_id==b$context_id,"REF22_CONTRAST_REFERENCE")
 e<-E[E$context_id==d$context_id,];eb<-E[E$context_id==b$context_id,];t<-T[T$context_id==d$context_id,];tb<-T[T$context_id==b$context_id,]
 v<-c(e$max_E_lower-eb$max_E_upper,e$max_E_upper-eb$max_E_lower,e$max_U_lower-eb$max_U_upper,e$max_U_upper-eb$max_U_lower,t$lambda_lower-tb$lambda_upper,t$lambda_upper-tb$lambda_lower)
 check(near_ref(num(z,c("E_change_lower","E_change_upper","U_change_lower","U_change_upper","lambda_change_lower","lambda_change_upper")),v,1e-9),"REF22_CONTRAST_INTERVAL")
 q<-SC[SC$context_id==d$context_id,];check(nrow(q)==5&&setequal(q$lambda,c(0,1,3,6,12))&&all(q$reference_id==b$context_id),"REF22_SUPPORT_CONTRAST_SCOPE")
 for(j in seq_len(nrow(q))){
  x<-A[A$context_id==d$context_id&A$lambda==q$lambda[j],];y<-A[A$context_id==b$context_id&A$lambda==q$lambda[j],]
  check(near_ref(num(q[j,],c("score_change_lower","score_change_upper","advantage_change_lower","advantage_change_upper")),c(x$lower-y$upper,x$upper-y$lower,x$advantage_lower-y$advantage_upper,x$advantage_upper-y$advantage_lower),1e-9)&&q$decision_before[j]==y$decision&&q$decision_after[j]==x$decision,"REF22_SUPPORT_CONTRAST")
 }
 w<-W[W$context_id==d$context_id,];wb<-W[W$context_id==b$context_id,];c<-TC[TC$context_id==d$context_id,];v<-c(w$lambda_lower-wb$lambda_upper,w$lambda_upper-wb$lambda_lower)
 check(c$reference_id==b$context_id&&near_ref(num(c,c("tightened_change_lower","tightened_change_upper")),v,1e-9)&&c$order==if(v[2]<0)"LOWER_THRESHOLD"else if(v[1]>0)"HIGHER_THRESHOLD"else"OVERLAP","REF22_THRESHOLD_CONTRAST")
}
O<-r("outside_thresholds");check(nrow(O)==10&&!anyDuplicated(keys(O,c("cash","lambda")))&&setequal(keys(O,c("cash","lambda")),keys(expand.grid(cash=c(2,6),lambda=c(0,1,3,6,12)),c("cash","lambda"))),"REF22_OUTSIDE_THRESHOLD_SCOPE")
B<-sum(.85^(1:3))
for(i in seq_len(nrow(O))){
 z<-O[i,];a<-A[A$J=="J3"&A$cash==z$cash&A$lambda==z$lambda&A$axis%in%c("base","outside"),];a<-a[order(a$outside_reward),];l<-a$advantage_lower;u<-a$advantage_upper
 # Solving affine inequalities at anchors gives the certified threshold
 # interval for the decreasing-in-r advantage, restricted to domain.
 lo<-min(.36,max(c(0,a$outside_reward[l>delta]+(l[l>delta]-delta)/B)))
 hi<-if(any(u<=delta))max(0,min(a$outside_reward[u<=delta]+(u[u<=delta]-delta)/B))else Inf
 status<-if(u[1]<=delta)"EXIT_THROUGH_DOMAIN"else if(l[3]>delta)"MATERIAL_THROUGH_DOMAIN"else if(is.finite(hi))"BRACKETED"else"RIGHT_CENSORED"
 check(near_ref(c(z$delta,z$occupancy_bound,z$threshold_lower),c(delta,B,lo),1e-10)&&((is.infinite(hi)&&is.infinite(z$threshold_upper))||near_ref(z$threshold_upper,hi,1e-10))&&z$status==status&&near_ref(num(z,c("advantage_0_lower","advantage_0_upper","advantage_018_lower","advantage_018_upper","advantage_036_lower","advantage_036_upper")),as.vector(rbind(l,u)),1e-10),"REF22_OUTSIDE_THRESHOLD")
}
I<-r("interactions");check(nrow(I)==5&&setequal(I$lambda,c(0,1,3,6,12)),"REF22_INTERACTION_SCOPE")
for(i in seq_len(nrow(I))){
 z<-I[i,];a<-A[A$axis=="outside_training"&A$lambda==z$lambda,];sg<-ifelse((a$outside_reward==.36)==(a$train_tokens==3),1,-1)
 lo<-sum(pmin(sg*a$advantage_lower,sg*a$advantage_upper));hi<-sum(pmax(sg*a$advantage_lower,sg*a$advantage_upper))
 check(near_ref(num(z,c("interaction_lower","interaction_upper")),c(lo,hi),1e-9)&&z$status==if(lo>0)"POSITIVE"else if(hi<0)"NEGATIVE"else"CONTAINS_ZERO","REF22_INTERACTION_RESULT")
}
S<-r("stability");check(nrow(S)==20&&!anyDuplicated(keys(S,c("group","lambda"))),"REF22_STABILITY_SCOPE")
for(i in seq_len(nrow(S))){
 z<-S[i,];a<-A[A$lambda==z$lambda&(z$group=="ALL"|A$J==z$group),];v<-table(factor(a$decision,levels=c("MATERIAL_CONTINUATION","EXIT_WITHIN_TOL","UNRESOLVED")))
 check(near_ref(num(z,c("cases","material","exit_within_tol","unresolved")),c(nrow(a),as.numeric(v)),1e-12),"REF22_STABILITY")
}
cat("II-M22 all 175 advantages, 35 endpoints/thresholds, inherited and monotone tightening, 32 case contrasts, 10 outside thresholds, 5 interactions and 20 stability counts verified\n")
