source("baseline/m31/R/design31.R")
source("baseline/m31/R/decision31.R")
MARGIN32<-1e-6
old32<-function(n)rd11("baseline/m31/expected",n)
# At most e incorrect answers along observed path. A tie is consistent
# with either answer, and does not use up an error allowance.
errors32<-function()data.frame(error_id=c("E0","E1","E2"),max_errors=0:2,description=c("perfect","one_possible_error","unrestricted_two_answers"))
# Uniform plus all permutations of the declared relative cost multipliers.
# Uniform-scale c retains the exact M31 grid; nonuniform profiles have mean
# 1 across the three available question types (P1 cannot ask q03).
profiles32<-function()data.frame(profile_id=sprintf("k%02d",1:7),m_q01=c(1,.5,.5,1,1,1.5,1.5),m_q02=c(1,1,1.5,.5,1.5,.5,1),m_q03=c(1,1.5,1.0,1.5,.5,1,.5))
costdesign32<-function(){
 z<-list();K<-profiles32();C<-costs31()
 for(i in seq_len(nrow(K)))for(j in seq_len(nrow(C))){
  k<-K[i,];c<-C[j,];z[[length(z)+1L]]<-data.frame(profile_id=k$profile_id,cost_id=c$cost_id,scale=c$cost,c_q01=c$cost*k$m_q01,c_q02=c$cost*k$m_q02,c_q03=c$cost*k$m_q03)
 };bind9(z)
}
# Retain a row per constituent truth cell and vertex; deduplicate for
# pricing. For E1 every pair report is compatible with three truth cells.
union32<-function(){
 P<-paircells31();C<-unique(P[c("preference_id","q1","a1","q2","a2","cell_id")]);z<-list()
 for(i in seq_len(nrow(C))){
  a<-C[i,];b<-P[P$preference_id==a$preference_id&P$q1==a$q1&P$q2==a$q2&((P$a1!=a$a1)+(P$a2!=a$a2)<=1),]
  z[[length(z)+1L]]<-data.frame(preference_id=a$preference_id,report_id=a$cell_id,truth_cell=b$cell_id,objective_id=b$objective_id)
 };bind9(z)
}
union_spec32<-function(){
 U<-union32();P<-unique(U[c("preference_id","report_id")]);z<-list()
 for(i in seq_len(nrow(P))){
  a<-P[i,];v<-unique(U$objective_id[U$report_id==a$report_id]);root<-sprintf("o%02d",seq_len(if(a$preference_id=="p01")4L else 8L))
  z[[i]]<-data.frame(a,vertices=length(v),root_vertices_present=sum(root%in%v),source=if(all(root%in%v))"ROOT_EQUIVALENT"else"PRICED_UNION")
 };bind9(z)
}
leaf_design32<-function(){
 l<-leaves31();T<-trees31();t<-T[match(l$tree_id,T$tree_id),]
 l$q_first<-t$first;l$q_second<-ifelse(l$depth==2,ifelse(substr(l$path,1,1)=="Y",t$after_Y,t$after_N),"STOP")
 l
}
leaf_cost32<-function(l,k){
 c<-setNames(c(0,as.numeric(k[c("c_q01","c_q02","c_q03")])),c("STOP","q01","q02","q03"))
 unname(c[l$q_first]+c[l$q_second])
}
root_candidate32<-function(id,pid){
 q<-rd11("baseline/m28/expected","queries");b<-old31("prior_bindings")
 r<-q[q$context_id==id&q$preference_id==pid,];k<-b[b$context_id==id&b$source=="M28"&b$source_id==r$query_id&b$witness_ref==r$witness_run,]
 gate9(nrow(k)==1,"M32_ROOT_BIND");k$candidate_id
}
