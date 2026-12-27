options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("baseline/m17/tests/reference17.R")
Q<-readt(dir,"queries");S<-readt(dir,"slices");F<-readt(dir,"first_actions");R<-readt(dir,"regions");A<-readt(dir,"floor_frontiers");E<-readt(dir,"endpoints")
key<-c("context_id","slice");for(x in list(R,A,E))check(setequal(keys(x,key),keys(S,key)),"REF20_REPORT_SCOPE")
check(!anyDuplicated(keys(E,key))&&!anyDuplicated(keys(A,c(key,"floor_id"))),"REF20_REPORT_DUP")
old<-readt("baseline/m19/expected","full_frontiers")
for(i in seq_len(nrow(S))){
 s<-S[i,];get<-function(t)t[t$context_id==s$context_id&t$slice==s$slice,];q<-get(Q);r<-get(R);a<-get(A);e<-get(E);m0<-q[q$w==0,];m1<-q[q$w==1,]
 check(nrow(e)==1&&near_ref(as.numeric(e[c("max_E_lower","max_E_upper","max_U_lower","max_U_upper","U_at_employment_witness","E_at_utility_witness","max_score_gap")]),c(m1$lower,m1$upper,m0$lower,m0$upper,m1$U,m0$E,s$max_score_gap),1e-12),"REF20_ENDPOINTS")
 if(is.infinite(s$regret_cap)){
  w<-old[old$context_id==s$context_id&old$objective==if(s$cap==0)"employment_zero"else"employment_ten",]
  u<-old[old$context_id==s$context_id&old$objective=="utility",]
  check(m1$lower<=w$upper+1e-9&&m1$upper>=w$lower-1e-9&&m0$lower<=u$upper+1e-9&&m0$upper>=u$lower-1e-9,"REF20_INHERITED_ENDPOINTS")
 }
 # Check coverage and exact lower-envelope winner at both endpoints of
 # each reported region; linearity then verifies every interior weight.
 r<-r[order(r$w_from),]
 check(nrow(r)>0&&abs(r$w_from[1])<1e-9&&abs(tail(r$w_to,1)-1)<1e-9&&all(r$w_to>r$w_from)&&all(abs(head(r$w_to,-1)-tail(r$w_from,-1))<1e-8),"REF20_REGION_PARTITION")
 for(j in seq_len(nrow(r))){
  z<-r[j,];p<-q[q$query_id==z$query_id,];check(nrow(p)==1&&near_ref(as.numeric(z[c("E","D","U","R","score_gap_bound")]),c(p$E,p$D,p$U,p$R,s$max_score_gap),1e-10),"REF20_REGION_POINT")
  for(w in c(z$w_from,z$w_to))check(w*p$E+(1-w)*p$U>=max(w*q$E+(1-w)*q$U)-1e-9,"REF20_REGION_DOMINANCE")
  x<-z$w_from/(1-z$w_from);y<-if(z$w_to>=1-1e-12)Inf else z$w_to/(1-z$w_to)
  check(near_ref(z$lambda_from,x,1e-9)&&((is.infinite(y)&&is.infinite(z$lambda_to))||near_ref(z$lambda_to,y,1e-9)),"REF20_REGION_LAMBDA")
  f<-F[F$run_id==p$witness_run,];check(near_ref(as.numeric(z[c("first_basic","first_train","first_build","first_bridge","first_stop")]),f$probability[match(c("basic","train","build","bridge","stop"),f$action)],1e-10),"REF20_REGION_ACTIONS")
 }
 fs<-c(0,.005,.01,.025,.05,.075,.1,.15,.2,m1$E*c(.25,.5,.75,.9))
 check(identical(a$floor_id,c("abs_000","abs_005","abs_010","abs_025","abs_050","abs_075","abs_100","abs_150","abs_200","rel_25","rel_50","rel_75","rel_90"))&&near_ref(a$floor,fs,1e-12),"REF20_FLOOR_DESIGN")
 for(j in seq_len(nrow(a))){
  z<-a[j,];floor<-z$floor
  if(floor>m1$upper+1e-8){check(z$status=="INFEASIBLE_CERTIFIED"&&is.na(z$utility_lower)&&is.na(z$utility_upper),"REF20_FLOOR_INFEASIBLE");next}
  # independent candidate enumeration via a cross join, solve two-point
  # mix analytically, and check all feasible vertices and pair bounds.
  pairs<-expand.grid(l=seq_len(nrow(q)),r=seq_len(nrow(q)))
  lo<-q$E[pairs$l];hi<-q$E[pairs$r];k<-which(lo<floor&hi>=floor&hi>lo+1e-12)
  t<-(floor-lo[k])/(hi[k]-lo[k]);vals<-c(q$U[q$E>=floor-1e-12],(1-t)*q$U[pairs$l[k]]+t*q$U[pairs$r[k]])
  lower<-if(length(vals))max(vals)else -Inf;w<-q$w<1;upper<-min((q$upper[w]-q$w[w]*floor)/(1-q$w[w]))
  if(!is.finite(lower)){check(z$status=="FEASIBILITY_UNRESOLVED"&&is.na(z$utility_lower)&&near_ref(z$utility_upper,upper,1e-10),"REF20_FLOOR_UNRESOLVED");next}
  check(near_ref(as.numeric(z[c("utility_lower","utility_upper","gap")]),c(lower,upper,upper-lower),1e-9)&&lower<=upper+1e-8,"REF20_FLOOR_BOUND")
  status<-if(upper-lower<=2e-4)"CERTIFIED_RESOLUTION"else"BOUNDED";check(z$status==status,"REF20_FLOOR_STATUS")
  l<-q[q$query_id==z$left_query,];r0<-q[q$query_id==z$right_query,];p<-q[q$query_id==z$upper_query,];t<-z$right_weight
  check(nrow(l)==1&&nrow(r0)==1&&nrow(p)==1&&t>=-1e-10&&t<=1+1e-10&&p$w<1,"REF20_FLOOR_SOURCE")
  v<-(1-t)*as.numeric(l[c("E","D","U","R")])+t*as.numeric(r0[c("E","D","U","R")])
  check(near_ref(v,c(z$witness_E,z$witness_D_upper,z$utility_lower,z$witness_R_upper),1e-9)&&v[1]>=floor-1e-9&&v[2]<=s$cap+1e-8&&v[4]<=s$regret_cap+1e-8&&near_ref(z$utility_upper,(p$upper-p$w*floor)/(1-p$w),1e-9),"REF20_FLOOR_WITNESS")
  if(s$context_id=="k009"&&s$slice=="d10"&&abs(floor-.15)<1e-12){
   m<-old[old$context_id=="k009"&old$objective=="mandate",]
   check(z$utility_lower<=m$upper+1e-8&&z$utility_upper>=m$lower-1e-8,"REF20_MANDATE_CORRESPONDENCE")
  }
 }
}
cat("II-M20 report: all eight continuous observed-witness regions and 104 floor intervals/infeasibilities verified; inherited endpoints and mandate correspond\n")
