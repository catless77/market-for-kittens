options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
Q<-read.csv(file.path(dir,"queries.csv"),stringsAsFactors=FALSE);S<-read.csv(file.path(dir,"slices.csv"),stringsAsFactors=FALSE);F<-read.csv(file.path(dir,"first_actions.csv"),stringsAsFactors=FALSE)
regions<-floors<-endpoints<-list()
for(i in seq_len(nrow(S))){
 s<-S[i,];q<-Q[Q$context_id==s$context_id&Q$slice==s$slice,];a<-q[q$w==0,];b<-q[q$w==1,]
 key<-s[c("context_id","slice","cap","regret_cap")]
 # Best observed line regions. Equal-coordinate witnesses are represented by
 # the first query. Endpoints of the region are feasible witness crossovers,
 # not claims of exact switches of all full-model optimal policies.
 for(j in seq_len(nrow(q))){
  if(j>1&&any(abs(q$E[seq_len(j-1)]-q$E[j])<1e-10&abs(q$U[seq_len(j-1)]-q$U[j])<1e-10))next
  lo<-0;hi<-1
  for(k in seq_len(nrow(q))){
   a0<-q$U[j]-q$U[k];slope<-(q$E[j]-q$U[j])-(q$E[k]-q$U[k])
   if(abs(slope)<1e-12){if(a0< -1e-10){lo<-1;hi<-0;break}}else if(slope>0)lo<-max(lo,-a0/slope)else hi<-min(hi,-a0/slope)
  }
  if(hi-lo<=1e-8)next
  f<-F[F$run_id==q$witness_run[j],];prob<-function(k)f$probability[match(k,f$action)]
  l<-if(lo>=1-1e-12)Inf else lo/(1-lo);u<-if(hi>=1-1e-12)Inf else hi/(1-hi)
  regions[[length(regions)+1L]]<-cbind(key,query_id=q$query_id[j],w_from=lo,w_to=hi,lambda_from=l,lambda_to=u,E=q$E[j],D=q$D[j],U=q$U[j],R=q$R[j],score_gap_bound=s$max_score_gap,first_basic=prob("basic"),first_train=prob("train"),first_build=prob("build"),first_bridge=prob("bridge"),first_stop=prob("stop"))
 }
 endpoints[[length(endpoints)+1L]]<-cbind(key,max_E_lower=b$lower,max_E_upper=b$upper,max_U_lower=a$lower,max_U_upper=a$upper,U_at_employment_witness=b$U,E_at_utility_witness=a$E,max_score_gap=s$max_score_gap)
 # Common absolute floors + relative floors of certified maximum employment.
 # Ex-ante mixtures of two feasible witnessed policies are feasible; robust
 # E and U are concave, D and positive regret convex in the lottery.
 fl<-data.frame(floor_id=c("abs_000","abs_005","abs_010","abs_025","abs_050","abs_075","abs_100","abs_150","abs_200","rel_25","rel_50","rel_75","rel_90"),floor=c(0,.005,.01,.025,.05,.075,.1,.15,.2,b$E*c(.25,.5,.75,.9)))
 for(j in seq_len(nrow(fl))){
  e<-fl$floor[j];l<- -Inf;u<-Inf;left<-right<-NA_character_;wt<-NA_real_;UE<-UD<-UR<-NA_real_
  cand<-function(k,m,t){
   E<-(1-t)*q$E[k]+t*q$E[m];U<-(1-t)*q$U[k]+t*q$U[m]
   if(E+1e-12>=e&&U>l){
    l<<-U;left<<-q$query_id[k];right<<-q$query_id[m];wt<<-t;UE<<-E;UD<<-(1-t)*q$D[k]+t*q$D[m];UR<<-(1-t)*q$R[k]+t*q$R[m]
   }
  }
  for(k in seq_len(nrow(q)))if(q$E[k]>=e-1e-12)cand(k,k,0)
  for(k in seq_len(nrow(q)))for(m in which(q$E>q$E[k]+1e-12)){
   if(q$E[k]<e&&q$E[m]>=e)cand(k,m,(e-q$E[k])/(q$E[m]-q$E[k]))
  }
  xs<-which(q$w<1);ub<-(q$upper[xs]-q$w[xs]*e)/(1-q$w[xs]);k<-xs[which.min(ub)];u<-min(ub)
  status<-if(e>b$upper+1e-8)"INFEASIBLE_CERTIFIED"else if(!is.finite(l))"FEASIBILITY_UNRESOLVED"else if(u-l<=2e-4)"CERTIFIED_RESOLUTION"else"BOUNDED"
  if(status=="INFEASIBLE_CERTIFIED"){l<-u<-NA_real_;k<-NA_integer_}
  floors[[length(floors)+1L]]<-cbind(key,fl[j,],status=status,utility_lower=if(is.finite(l))l else NA_real_,utility_upper=u,gap=if(is.finite(l)&&is.finite(u))u-l else NA_real_,left_query=left,right_query=right,right_weight=wt,witness_E=UE,witness_D_upper=UD,witness_R_upper=UR,upper_query=if(!is.na(k))q$query_id[k]else NA_character_)
 }
}
r<-do.call(rbind,regions);r<-r[order(match(paste(r$context_id,r$slice),paste(S$context_id,S$slice)),r$w_from),];write.csv(r,file.path(dir,"regions.csv"),row.names=FALSE,na="NA")
write.csv(do.call(rbind,floors),file.path(dir,"floor_frontiers.csv"),row.names=FALSE,na="NA")
write.csv(do.call(rbind,endpoints),file.path(dir,"endpoints.csv"),row.names=FALSE,na="NA")
