# Independent M13 normalized-reference tree and probability replay.
source("baseline/m13/tests/reference.R")
M14<-c("E","safe","U","R");SH14<-c(E=0,safe=-1,U=-20,R=-40);EP14<-1e-6
CAP14<-c(0,.025,.05,.1,.25,1);FLOOR14<-c(0,.05,.15,.25);MAND14<-c(0,.1,.25)
WEIGHT14<-rbind(employment=c(1,0,0,0),utility=c(0,0,1,0),regret=c(0,0,0,1),balanced=c(1,1,.25,.25));colnames(WEIGHT14)<-M14
pk14<-c("context_id","group","menu");sk14<-c(pk14,"cap","floor","objective")
df14<-function(x,k)keys(x,k)
ref_pools14<-function(D,P){
  out<-list()
  for(i in seq_len(nrow(D))){
    ca<-D[i,];groups<-if(ca$panel=="central")c("hidden",paste0("both_",P$parameter_id))else"hidden"
    for(group in groups)for(menu in if(group=="hidden")c("basic","evidence","full","full_no_exit")else"full"){
      out[[length(out)+1]]<-data.frame(context_id=ca$context_id,group=group,menu=menu,mandates=ca$panel=="central"||menu=="full")
    }
  };bnd(out)
}
ref_spec14<-function(g,cap,floor,objective,oracle){
  w<-WEIGHT14[objective,];use<-names(w)[w>0];A<-matrix(0,1,g$W*length(MET));rhs<-1;row<-"sum";aux<-matrix(0,1,length(use),dimnames=list(NULL,use))
  for(k in c("cap","floor",use))for(i in seq_len(g$W)){
    j<-switch(k,cap="D",floor="E",E="E",safe="D",U="U",R="U")
    a<-numeric(ncol(A));a[(match(j,MET)-1)*g$W+i]<-if(k%in%c("cap","safe"))1 else -1
    val<-switch(k,cap=cap,floor=-floor,E=0,safe=1,U=20,R=40-oracle[i])
    z<-setNames(numeric(length(use)),use);if(k%in%use)z[k]<-1
    A<-rbind(A,a);rhs<-c(rhs,val);row<-c(row,paste0(k,":",g$env[i]));aux<-rbind(aux,z)
  }
  list(A=A,rhs=rhs,row=row,aux=aux,w=w,shift=sum(w*SH14))
}
ref_phase14<-function(g,menu,oracle,s,c,du,sup,V,F){
  sp<-ref_spec14(g,s$cap,s$floor,s$objective,oracle)
  check(nrow(s)==1&&nrow(c)==1&&all(is.finite(unlist(s[c("lower","upper","gap","employment","distress","utility","regret")])))&&all(is.finite(unlist(c[c("price","iterations","columns")])))&&c$iterations>=1&&c$iterations<=200&&c$columns>=1,"M14_REF_CERT")
  check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$column%in%rownames(V))&&all(is.finite(sup$lambda)&sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-9,"M14_REF_SUPPORT")
  v<-colSums(V[sup$column,,drop=FALSE]*sup$lambda);m<-mat_ref(v,g$W)
  mix<-Reduce("+",Map(function(f,l)f*l,F[sup$column],sup$lambda))
  check(all(abs(rowSums(mix)-1)<1e-8)&&all(m[,"U"]<=oracle+TOL),"M14_REF_MASS_ORACLE")
  met<-c(min(m[,"E"]),max(m[,"D"]),min(m[,"U"]),max(oracle-m[,"U"]))
  scored<-met*c(1,-1,1,-1);names(scored)<-M14
  check(near_ref(as.numeric(s[c("employment","distress","utility","regret")]),met,1e-8)&&met[1]>=s$floor-1e-8&&met[2]<=s$cap+1e-8,"M14_REF_METRICS")
  lo<-sum(sp$w*scored);a<-scored[colnames(sp$aux)]-SH14[colnames(sp$aux)]
  r<-as.vector(sp$A%*%v+sp$aux%*%a);r[1]<-sum(sup$lambda)
  check(all(a>=-1e-9)&&abs(r[1]-1)<1e-9&&all(r[-1]<=sp$rhs[-1]+1e-8)&&near_ref(s$lower,lo,1e-8),"M14_REF_PRIMAL")
  check(nrow(du)==length(sp$row)&&!anyDuplicated(du$row)&&setequal(du$row,sp$row),"M14_REF_DUAL_ROWS")
  du<-du[match(sp$row,du$row),];y<-du$multiplier
  check(near_ref(du$rhs,sp$rhs,1e-10)&&all(is.finite(y))&&all(y[-1]>=-1e-10)&&all(as.vector(crossprod(y,sp$aux))>=sp$w[colnames(sp$aux)]-1e-10),"M14_REF_DUAL_DOMAIN")
  w<- -as.vector(crossprod(y,sp$A));price<-ref_price11(g,w,menu)
  check(near_ref(c$price,price,2e-8)&&y[1]+1e-8>=price,"M14_REF_GLOBAL_PRICE")
  ub<-sum(y*sp$rhs)+sp$shift
  check(near_ref(s$upper,ub,1e-8)&&near_ref(s$gap,ub-lo,1e-8)&&ub>=lo-TOL&&ub-lo<=TOL+1e-8,"M14_REF_GAP")
}
# Independent decision rules: absent optimizations are not accepted on trust.
ref_status14<-function(l,u,e)if(e-l<=1e-10)"FEASIBLE_WITNESS"else if(e-u>EP14)"INFEASIBLE_CERTIFIED"else"BOUNDARY_UNRESOLVED"
ref_audit_pool14<-function(g,menu,oracle,sub,pool,central){
  sol<-sub$solutions;cert<-sub$certificates;du<-sub$dual;sup<-sub$support;col<-sub$columns;r<-sub$rules;f<-sub$feasibility
  ids<-unique(sup$column)
  check(length(ids)>0&&setequal(ids,col$column)&&setequal(ids,r$column)&&!anyDuplicated(keys(col,c("column","environment"))),"M14_REF_COLUMN_COVERAGE")
  V<-matrix(0,length(ids),g$W*length(MET),dimnames=list(ids,NULL));F<-list()
  for(id in ids){
    q<-ref_replay11(g,r[r$column==id,],menu);cc<-col[col$column==id,]
    compare(cc[c("environment",MET,paste0("first_",ACTIONS))],data.frame(environment=g$env,mat_ref(q$v,g$W),q$first,check.names=FALSE),"environment","M14 policy replay")
    V[id,]<-q$v;F[[id]]<-q$first
  }
  k<-c("cap","floor","objective")
  a<-sol[sol$objective=="employment",]
  check(nrow(a)==length(CAP14)&&setequal(a$cap,CAP14)&&all(a$floor==0),"M14_REF_CAP_COVERAGE")
  ef<-expand.grid(cap=CAP14,floor=FLOOR14);ef$status<-vapply(seq_len(nrow(ef)),function(i){b<-a[a$cap==ef$cap[i],];ref_status14(b$lower,b$upper,ef$floor[i])},"")
  compare(f[c("cap","floor","status")],ef,c("cap","floor"),"M14 feasibility")
  x<-data.frame(cap=CAP14,floor=0,objective="employment")
  if(pool$mandates)for(i in which(ef$cap%in%MAND14&ef$status=="FEASIBLE_WITNESS")){
    p<-ef[i,c("cap","floor")];o<-c("utility","regret")
    if(central&&pool$group=="hidden"&&menu=="full"&&p$floor%in%c(0,.15))o<-c(o,"balanced")
    x<-rbind(x,data.frame(cap=rep(p$cap,length(o)),floor=rep(p$floor,length(o)),objective=o))
  }
  check(!anyDuplicated(keys(sol,k))&&setequal(keys(sol,k),keys(x,k))&&nrow(sol)==nrow(x),"M14_REF_SOLUTION_COVERAGE")
  check(!anyDuplicated(keys(cert,k))&&setequal(keys(cert,k),keys(x,k))&&setequal(keys(sup,k),keys(x,k))&&setequal(keys(du,k),keys(x,k)),"M14_REF_PHASE_COVERAGE")
  for(i in seq_len(nrow(sol))){
    s<-sol[i,];key<-keys(s,k);ref_phase14(g,menu,oracle,s,cert[keys(cert,k)==key,],du[keys(du,k)==key,],sup[keys(sup,k)==key,],V,F)
  }
  # The robust employment-vs-cap maximum is concave and nondecreasing;
  # optimal value intervals must be consistent with adjacent feasible chords.
  a<-a[order(a$cap),];check(all(diff(a$lower)>=-EP14),"M14_REF_CAP_MONOTONIC")
  for(i in 2:(nrow(a)-1)){
    l<-(a$cap[i]-a$cap[i-1])/(a$cap[i+1]-a$cap[i-1])
    check(a$upper[i]+EP14>=(1-l)*a$lower[i-1]+l*a$lower[i+1],"M14_REF_CONCAVITY")
  }
  invisible(length(ids))
}
