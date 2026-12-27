options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
read<-function(n)read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE)
write<-function(x,n)write.csv(x,file.path(dir,paste0(n,".csv")),row.names=FALSE,na="NA")
D<-read("design");C<-read("contexts");Q<-read("queries");F<-read("first_actions")
delta<-.001
# Advantage over immediate exit in the unnormalized U+lambda*E objective.
# This is an objective-space materiality convention, not a monetary amount.
A<-Q[is.finite(Q$lambda),];A<-merge(A,D,by="context_id",sort=FALSE);A<-A[match(Q$query_id[is.finite(Q$lambda)],A$query_id),]
A$stop_utility<-C$stop_utility[match(A$context_id,C$context_id)]
A$advantage_lower<-pmax(0,A$lower*(1+A$lambda)-A$stop_utility)
A$advantage_upper<-pmax(0,A$upper*(1+A$lambda)-A$stop_utility)
A$decision<-ifelse(A$advantage_lower>delta,"MATERIAL_CONTINUATION",ifelse(A$advantage_upper<=delta,"EXIT_WITHIN_TOL","UNRESOLVED"))
for(ac in c("basic","train","build","bridge","wait","stop")){
 f<-F[F$action==ac,];A[[paste0("first_",ac)]]<-f$probability[match(A$witness_run,f$run_id)]
}
stopifnot(all(A$advantage_lower<=A$advantage_upper+1e-8),max(abs(rowSums(A[paste0("first_",c("basic","train","build","bridge","wait","stop"))])-1))<1e-9)
write(A,"advantages")
# Preference breakpoint: inf{lambda>=0: advantage > delta}.
# Every witness defines a feasible affine lower score at all lambda.
# Convexity, monotonicity and a max-E support bound give upper score bounds.
source("R/threshold22.R")
T<-list();E<-list()
for(i in seq_len(nrow(D))){
 d<-D[i,];q<-Q[Q$context_id==d$context_id,];S<-C$stop_utility[C$context_id==d$context_id]
 e<-q[q$lambda==Inf,];u<-q[q$lambda==0,];z<-threshold22(q,S,delta)
 T[[i]]<-cbind(d,stop_utility=S,lambda_lower=z["lower"],lambda_upper=z["upper"],gap=z["gap"],status=if(z["gap"]<=.05)"NARROW_BRACKET"else if(is.finite(z["upper"]))"BRACKETED"else"RIGHT_CENSORED",row.names=NULL)
 E[[i]]<-cbind(d,stop_utility=S,max_E_lower=e$lower,max_E_upper=e$upper,max_U_lower=u$lower,max_U_upper=u$upper,utility_at_E_witness=e$U,employment_at_U_witness=u$E)
}
T<-do.call(rbind,T);E<-do.call(rbind,E);write(T,"preference_thresholds");write(E,"endpoints")
# Compare each nonreference case (including cash4 and cash6 baseline) to a
# matched full-support baseline; do not treat effects on E of different
# optimal witnesses as a ceteris-paribus outcome for one fixed policy.
contrasts<-list();support<-list()
for(i in seq_len(nrow(D))){
 d<-D[i,];b<-D[D$scenario==d$scenario&D$axis=="base"&D$cash==if(d$axis=="base")2 else d$cash,]
 stopifnot(nrow(b)==1)
 if(d$context_id==b$context_id)next
 e<-E[E$context_id==d$context_id,];eb<-E[E$context_id==b$context_id,];t<-T[T$context_id==d$context_id,];tb<-T[T$context_id==b$context_id,]
 z<-cbind(d,reference_id=b$context_id,E_change_lower=e$max_E_lower-eb$max_E_upper,E_change_upper=e$max_E_upper-eb$max_E_lower,U_change_lower=e$max_U_lower-eb$max_U_upper,U_change_upper=e$max_U_upper-eb$max_U_lower,lambda_change_lower=t$lambda_lower-tb$lambda_upper,lambda_change_upper=t$lambda_upper-tb$lambda_lower)
 contrasts[[length(contrasts)+1L]]<-z
 for(l in c(0,1,3,6,12)){
  a<-A[A$context_id==d$context_id&A$lambda==l,];aa<-A[A$context_id==b$context_id&A$lambda==l,]
  support[[length(support)+1L]]<-data.frame(context_id=d$context_id,reference_id=b$context_id,lambda=l,score_change_lower=a$lower-aa$upper,score_change_upper=a$upper-aa$lower,advantage_change_lower=a$advantage_lower-aa$advantage_upper,advantage_change_upper=a$advantage_upper-aa$advantage_lower,decision_before=aa$decision,decision_after=a$decision)
 }
}
write(do.call(rbind,contrasts),"contrasts");write(do.call(rbind,support),"support_contrasts")
# Outside-reward sensitivity at fixed training cost. Relative to immediate
# stop, each policy's utility advantage is nonincreasing and B-Lipschitz
# in r because discounted outside occupancy is in [0,B].
discount<-.85;B<-sum(discount^(1:3));O<-list()
for(cash in c(2,6))for(l in c(0,1,3,6,12)){
 a<-A[A$J=="J3"&A$cash==cash&A$axis%in%c("base","outside")&A$lambda==l,];a<-a[order(a$outside_reward),];stopifnot(identical(a$outside_reward,c(0,.18,.36)))
 r<-a$outside_reward;lo<-a$advantage_lower;hi<-a$advantage_upper
 # Monotonicity and Lipschitz implications for every observed pair.
 stopifnot(all(head(hi,-1)>=tail(lo,-1)-1e-8),all(head(lo,-1)-tail(hi,-1)<=B*diff(r)+1e-8))
 # material for r below left bound, exit within tolerance for r above right.
 left<-0;right<-Inf
 if(any(lo>delta))left<-min(.36,max(r[lo>delta]+(lo[lo>delta]-delta)/B))
 if(any(hi<=delta))right<-max(0,min(r[hi<=delta]-(delta-hi[hi<=delta])/B))
 stopifnot(left<=right+1e-8)
 status<-if(hi[1]<=delta)"EXIT_THROUGH_DOMAIN"else if(lo[3]>delta)"MATERIAL_THROUGH_DOMAIN"else if(is.finite(right))"BRACKETED"else"RIGHT_CENSORED"
 O[[length(O)+1L]]<-data.frame(J="J3",cash=cash,lambda=l,delta=delta,occupancy_bound=B,r_domain_min=0,r_domain_max=.36,threshold_lower=left,threshold_upper=right,status=status,advantage_0_lower=lo[1],advantage_0_upper=hi[1],advantage_018_lower=lo[2],advantage_018_upper=hi[2],advantage_036_lower=lo[3],advantage_036_upper=hi[3])
}
write(do.call(rbind,O),"outside_thresholds")
# Interaction contrast: high/low outside reward crossed with high/low
# training resource cost, holding all other inputs fixed at J3 cash2.
I<-list()
for(l in c(0,1,3,6,12)){
 a<-A[A$axis=="outside_training"&A$lambda==l,];stopifnot(nrow(a)==4)
 k<-function(r,t)a[a$outside_reward==r&a$train_tokens==t,]
 plus<-rbind(k(.36,3),k(0,1));minus<-rbind(k(.36,1),k(0,3))
 lo<-sum(plus$advantage_lower)-sum(minus$advantage_upper);hi<-sum(plus$advantage_upper)-sum(minus$advantage_lower)
 I[[length(I)+1L]]<-data.frame(J="J3",cash=2,lambda=l,interaction_lower=lo,interaction_upper=hi,status=if(lo>0)"POSITIVE"else if(hi<0)"NEGATIVE"else"CONTAINS_ZERO")
}
write(do.call(rbind,I),"interactions")
# Counts are design summaries, emphatically not probabilities over cases.
S<-list()
for(gr in c("ALL","J1","J2","J3"))for(l in c(0,1,3,6,12)){
 a<-A[A$lambda==l&(gr=="ALL"|A$J==gr),]
 S[[length(S)+1L]]<-data.frame(group=gr,lambda=l,cases=nrow(a),material=sum(a$decision=="MATERIAL_CONTINUATION"),exit_within_tol=sum(a$decision=="EXIT_WITHIN_TOL"),unresolved=sum(a$decision=="UNRESOLVED"))
}
write(do.call(rbind,S),"stability")
# Augment six comparable baseline contexts with manifest-bound M20/M21
# supports, which evaluated additional preference weights at identical
# inputs. Then propagate only mathematically valid threshold orderings.
old20<-read.csv("baseline/m20/expected/queries.csv");old21<-read.csv("baseline/m21/expected/queries.csv")
W<-T[c("context_id","J","axis","cash","outside_reward","train_tokens","bridge_net","bridge_reward","path_set","lambda_lower","lambda_upper")]
names(W)[10:11]<-c("raw_lower","raw_upper")
W$augmented_lower<-W$raw_lower;W$augmented_upper<-W$raw_upper;W$inherited_queries<-0L
map<-c(s001="k001",s003="k007",s004="k002",s006="k008",s007="k003",s009="k009")
for(id in names(map)){
 j<-match(id,W$context_id);k<-map[[id]]
 old<-if(W$J[j]=="J2")old21 else old20
 old<-old[old$context_id==k&old$slice=="d10",]
 stopifnot(nrow(old)>0,all(old$cap==.1&is.infinite(old$regret_cap)))
 old$lambda<-ifelse(old$w==1,Inf,old$w/(1-old$w))
 q<-Q[Q$context_id==id,];cols<-c("lambda","w","E","U","lower","upper")
 q<-rbind(q[cols],old[cols]);q<-q[order(q$lambda),]
 z<-threshold22(q,T$stop_utility[j],delta);lo<-z["lower"];hi<-z["upper"]
 W$augmented_lower[j]<-max(W$raw_lower[j],lo);W$augmented_upper[j]<-min(W$raw_upper[j],hi);W$inherited_queries[j]<-nrow(old)
}
# Directed edges x<=y for the material preference threshold. Robust
# support over the narrower world set is weakly higher at every weight.
edges<-list()
for(J in c("J1","J2","J3"))for(cash in c(2,6)){
 j<-W[W$J==J&W$cash==cash&W$axis%in%c("base","path_support"),]
 j<-j[match(c("flat","mild","full"),j$path_set),]
 for(i in 1:2)edges[[length(edges)+1L]]<-data.frame(lower_context=j$context_id[i],upper_context=j$context_id[i+1],reason="NESTED_PATH_SUPPORT")
}
# For identical non-reward inputs, the advantage over immediate stop is
# decreasing in outside reward; hence required employment weight rises.
for(cash in c(2,6))for(t in c(1,2,3)){
 j<-W[W$J=="J3"&W$cash==cash&W$train_tokens==t&W$bridge_net==1&W$path_set=="full",]
 j<-j[order(j$outside_reward),]
 if(nrow(j)>1)for(i in seq_len(nrow(j)-1L))edges[[length(edges)+1L]]<-data.frame(lower_context=j$context_id[i],upper_context=j$context_id[i+1],reason="OUTSIDE_REWARD_MONOTONIC")
}
G<-do.call(rbind,edges);write(G,"threshold_order")
W$lambda_lower<-W$augmented_lower;W$lambda_upper<-W$augmented_upper
repeat{
 prev<-c(W$lambda_lower,W$lambda_upper)
 for(i in seq_len(nrow(G))){
  a<-match(G$lower_context[i],W$context_id);b<-match(G$upper_context[i],W$context_id)
  W$lambda_lower[b]<-max(W$lambda_lower[b],W$lambda_lower[a]);W$lambda_upper[a]<-min(W$lambda_upper[a],W$lambda_upper[b])
 }
 if(identical(prev,c(W$lambda_lower,W$lambda_upper)))break
}
stopifnot(all(W$lambda_lower<=W$lambda_upper+1e-7))
W$gap<-W$lambda_upper-W$lambda_lower;W$status<-ifelse(W$gap<=.05,"NARROW_BRACKET",ifelse(is.finite(W$lambda_upper),"BRACKETED","RIGHT_CENSORED"))
write(W,"tightened_thresholds")
Z<-do.call(rbind,contrasts)[c("context_id","reference_id","J","axis","cash","outside_reward","train_tokens","path_set","lambda_change_lower","lambda_change_upper")]
j<-match(Z$context_id,W$context_id);k<-match(Z$reference_id,W$context_id)
Z$tightened_change_lower<-W$lambda_lower[j]-W$lambda_upper[k]
Z$tightened_change_upper<-W$lambda_upper[j]-W$lambda_lower[k]
Z$order<-ifelse(Z$tightened_change_upper<0,"LOWER_THRESHOLD",ifelse(Z$tightened_change_lower>0,"HIGHER_THRESHOLD","OVERLAP"))
write(Z,"threshold_contrasts")
