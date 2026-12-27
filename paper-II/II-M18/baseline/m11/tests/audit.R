# Independent certificate reconstruction. All row keys and certificate inputs
# are derived from the declared optimization problem, not from producer values.
tag_ref11<-function(k,x){a<-k[rep(1,nrow(x)),,drop=FALSE];rownames(a)<-NULL;rownames(x)<-NULL;cbind(a,x)}
near_ref<-function(a,b,tol=2e-8)length(a)==length(b)&&all(abs(a-b)<=tol*pmax(1,abs(b)))
mat_ref<-function(v,W){x<-matrix(v,W,length(MET));colnames(x)<-MET;x}
ref_spec11<-function(g,obj,phase,m,oracle){
  W<-g$W;K<-W*length(MET)
  rows<-"sum";rhs<-1;aux<-0;A<-matrix(0,1,K)
  # Build rows individually and in natural <= convention.
  if(obj=="mandate")for(metric in c("E","D"))for(i in seq_len(W)){
    v<-numeric(K);v[(match(metric,MET)-1)*W+i]<-if(metric=="E")-1 else 1
    A<-rbind(A,v);rows<-c(rows,paste0(metric,":",g$env[i]));rhs<-c(rhs,if(metric=="E")-m$min_employment else m$max_distress);aux<-c(aux,if(phase=="feasibility")-1 else 0)
  }
  if(phase=="value")for(i in seq_len(W)){
    v<-numeric(K);v[i]<- -1;A<-rbind(A,v);rows<-c(rows,paste0("U:",g$env[i]));rhs<-c(rhs,-LOW-(if(obj=="minimax_regret")oracle[i]else 0));aux<-c(aux,1)
  }
  list(A=A,rows=rows,rhs=rhs,aux=aux,obj=if(phase=="value")1 else -1,shift=if(phase=="value")LOW else 0)
}
ref_summary11<-function(g,status,viol,cert,v,oracle){
  if(status!="OPTIMAL_CERTIFIED"){
    z<-setNames(rep(NA_real_,18),c("lower","upper","gap","worst_utility","worst_employment","worst_distress","max_regret","min_outside","max_outside","min_skill","max_skill",
      "min_evidence","max_evidence","min_probe","max_probe","min_recovery","max_recovery","unused"))
    return(data.frame(status=status,min_violation=viol,as.list(z[names(z)!="unused"])))
  }
  m<-mat_ref(v,g$W)
  z<-c(worst_utility=min(m[,"U"]),worst_employment=min(m[,"E"]),worst_distress=max(m[,"D"]),max_regret=max(oracle-m[,"U"]))
  for(k in c("O","H","V","P","R")){
    name<-c(O="outside",H="skill",V="evidence",P="probe",R="recovery")[k]
    z<-c(z,setNames(range(m[,k]),paste0(c("min_","max_"),name)))
  }
  data.frame(status=status,min_violation=viol,lower=cert$lower,upper=cert$upper,gap=cert$gap,as.list(z))
}
phase_ref11<-function(g,menu,obj,phase,m,oracle,cert,sup,dual,V,F){
  sp<-ref_spec11(g,obj,phase,m,oracle)
  check(nrow(cert)==1&&all(is.finite(as.numeric(cert[c("lower","upper","gap","aux","price","iterations","columns")])))&&cert$iterations>=1&&cert$iterations<=200&&cert$columns>=1,"REF_CERT_ROW")
  check(nrow(sup)>0&&!anyDuplicated(sup$column)&&all(sup$column%in%rownames(V))&&all(is.finite(sup$lambda)&sup$lambda>0)&&abs(sum(sup$lambda)-1)<TOL,"REF_SUPPORT")
  v<-as.vector(crossprod(sup$lambda,V[match(sup$column,rownames(V)),,drop=FALSE]))
  first<-Reduce("+",lapply(seq_len(nrow(sup)),function(i)sup$lambda[i]*F[[sup$column[i]]]))
  check(all(abs(rowSums(first)-1)<TOL),"REF_FIRST_MASS")
  u<-mat_ref(v,g$W)
  val<-if(phase=="feasibility")-max(0,m$min_employment-min(u[,"E"]),max(u[,"D"])-m$max_distress)else min(u[,"U"]-if(obj=="minimax_regret")oracle else 0)
  aux<-if(phase=="feasibility")-val else val-LOW
  check(near_ref(c(cert$lower,cert$aux),c(val,aux),TOL),"REF_PRIMAL_OBJECTIVE")
  r<-as.vector(sp$A%*%v)+sp$aux*aux;r[1]<-sum(sup$lambda)
  check(abs(r[1]-sp$rhs[1])<TOL&&all(r[-1]<=sp$rhs[-1]+TOL),"REF_PRIMAL_FEASIBLE")
  check(nrow(dual)==length(sp$rows)&&!anyDuplicated(dual$row)&&setequal(dual$row,sp$rows),"REF_DUAL_ROWS")
  dual<-dual[match(sp$rows,dual$row),];y<-dual$multiplier
  check(near_ref(dual$rhs,sp$rhs)&&all(is.finite(y))&&all(y[-1]>=-1e-10)&&sum(y*sp$aux)>=sp$obj-1e-10,"REF_DUAL_DOMAIN")
  w<- -as.numeric(crossprod(y,sp$A));price<-ref_price11(g,w,menu)
  check(near_ref(cert$price,price,2e-8)&&y[1]+1e-8>=price,"REF_GLOBAL_PRICE")
  ub<-sum(y*sp$rhs)+sp$shift
  check(near_ref(cert$upper,ub,TOL)&&near_ref(cert$gap,ub-val,TOL)&&ub>=val-TOL&&ub-val<=TOL+1e-8,"REF_PRIMAL_DUAL_GAP")
  check(all(u[,"U"]<=oracle+TOL),"REF_KNOWN_WORLD_BOUND")
  list(v=v,first=first,lower=val,upper=ub,cert=cert)
}
audit_pool11<-function(g,menu,oracle,sub,m,prefix){
  cs<-sub$columns;r<-sub$rules;sup<-sub$support;sol<-sub$solutions;cert<-sub$certificates;du<-sub$dual;pm<-sub$policy_metrics
  ids<-unique(sup$column);check(length(ids)>0&&setequal(ids,cs$column)&&setequal(ids,r$column),"REF_SUPPORT_COLUMN_COVERAGE")
  check(!anyDuplicated(keys(cs,c("column","environment"))),"REF_COLUMN_KEYS")
  V<-matrix(0,length(ids),g$W*length(MET),dimnames=list(ids,NULL));F<-list()
  for(id in ids){
    c<-cs[cs$column==id,];z<-r[r$column==id,];q<-ref_replay11(g,z,menu)
    check(nrow(c)==g$W&&setequal(c$environment,g$env),"REF_COLUMN_ENV")
    fields<-c(MET,paste0("first_",ACTIONS))
    expect<-data.frame(environment=g$env,mat_ref(q$v,g$W),q$first,check.names=FALSE)
    compare(c[c("environment",fields)],expect,"environment","column replay")
    V[id,]<-q$v;F[[id]]<-q$first
  }
  objectives<-c("maximin","mandate",if(menu%in%c("full","full_no_exit"))"minimax_regret"else character())
  check(setequal(sol$objective,objectives)&&!anyDuplicated(sol$objective),"REF_OBJECTIVES")
  check(all(cert$objective%in%objectives&cert$phase%in%c("feasibility","value"))&&all(sup$objective%in%objectives&sup$phase%in%c("feasibility","value"))&&
    all(du$objective%in%objectives&du$phase%in%c("feasibility","value"))&&all(pm$objective%in%objectives),"REF_PHASE_DOMAIN")
  phases<-list();metrics<-list();summaries<-list()
  for(obj in objectives){
    s<-sol[sol$objective==obj,];k<-cbind(prefix,objective=obj)
    C<-cert[cert$objective==obj,];S<-sup[sup$objective==obj,];D<-du[du$objective==obj,]
    check(nrow(C)>0&&!anyDuplicated(C$phase)&&setequal(C$phase,S$phase)&&setequal(C$phase,D$phase),"REF_PHASE_COVERAGE")
    # The feasibility program independently determines whether the mandate
    # can be met; absence of a value-phase record is not accepted on trust.
    violation<-0;status<-"OPTIMAL_CERTIFIED"
    if(obj=="mandate"){
      a<-phase_ref11(g,menu,obj,"feasibility",m,oracle,C[C$phase=="feasibility",],S[S$phase=="feasibility",],D[D$phase=="feasibility",],V,F)
      violation<- -a$lower
      if(violation>TOL){check(a$upper< -TOL,"REF_INFEASIBILITY_CERT");status<-"INFEASIBLE_CERTIFIED"}
    }
    check(identical(s$status,status),"REF_STATUS")
    expected_phases<-c(if(obj=="mandate")"feasibility",if(status=="OPTIMAL_CERTIFIED")"value")
    check(setequal(C$phase,expected_phases),"REF_PHASE_EXPECTED")
    if(status=="OPTIMAL_CERTIFIED"){
      b<-phase_ref11(g,menu,obj,"value",m,oracle,C[C$phase=="value",],S[S$phase=="value",],D[D$phase=="value",],V,F)
      u<-mat_ref(b$v,g$W)
      if(obj=="mandate")check(min(u[,"E"])+TOL>=m$min_employment&&max(u[,"D"])<=m$max_distress+TOL,"REF_MANDATE")
      met<-data.frame(environment=g$env,u,b$first,check.names=FALSE)
      compare(pm[pm$objective==obj,c("environment",names(met)[-1])],met,"environment","policy_metrics")
      summaries[[length(summaries)+1]]<-tag_ref11(k,ref_summary11(g,status,violation,b$cert,b$v,oracle))
    }else{
      check(nrow(pm[pm$objective==obj,])==0,"REF_INFEASIBLE_METRICS")
      summaries[[length(summaries)+1]]<-tag_ref11(k,ref_summary11(g,status,violation,NULL,NULL,oracle))
    }
  }
  compare(sol,bnd(summaries),"objective","solutions")
}
ref_comparison11<-function(s){
  z<-list()
  add<-function(a,b,axis,from,to,fixed){
    k<-c("scenario","cash","objective")
    a<-a[keys(a,k)%in%keys(b,k),];b<-b[match(keys(a,k),keys(b,k)),]
    x<-data.frame(a[k],axis=axis,from=from,to=to,fixed=fixed,from_status=a$status,to_status=b$status,value_gain=b$lower-a$lower,
      violation_reduction=a$min_violation-b$min_violation,rescued=a$status!="OPTIMAL_CERTIFIED"&b$status=="OPTIMAL_CERTIFIED")
    check(all(x$value_gain>=-TOL,na.rm=TRUE)&&all(x$violation_reduction>=-TOL),"REF_NESTING")
    z[[length(z)+1]]<<-x
  }
  for(i in 1:2){
    a<-c("basic","evidence","full");add(s[s$menu==a[i]&s$information=="none",],s[s$menu==a[i+1]&s$information=="none",],"menu",a[i],a[i+1],"none")
  }
  for(menu in c("full","full_no_exit"))for(p in list(c("none","probe"),c("probe","free"),c("none","free"),c("none","probe_relative"),c("probe_relative","free_relative"),c("none","free_relative"))){
    add(s[s$menu==menu&s$information==p[1],],s[s$menu==menu&s$information==p[2],],"information",p[1],p[2],menu)
  }
  for(mode in MODES){
    a<-s[s$information==mode&s$objective!="minimax_regret",]
    add(a[a$menu=="full_no_exit",],a[a$menu=="full",],"outside","full_no_exit","full",mode)
  }
  bnd(z)
}
ref_runway11<-function(s){
  a<-s[s$objective=="mandate",];g<-split(a,keys(a,c("scenario","menu","information")))
  bnd(lapply(g,function(x){
    grid<-sort(x$cash);good<-sort(x$cash[x$status=="OPTIMAL_CERTIFIED"])
    data.frame(x[1,c("scenario","menu","information")],tested=paste(grid,collapse=";"),feasible=paste(good,collapse=";"),first_tested=if(length(good))min(good)else NA_real_,
      exhaustive=all(seq.int(0,max(grid))%in%grid))
  }))
}
