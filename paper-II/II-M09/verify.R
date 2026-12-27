options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1] else "expected";cf<-if(length(args)>1)args[2] else "config"
source("tests/oracle.R");source("tests/audit-case.R")
D<-setNames(lapply(c("populations","markets","actions","types","regimes","screen","retention","payoff"),function(n)readt(cf,n)),c("populations","markets","actions","types","regimes","screen","retention","payoff"))
tables<-c("profiles","scenarios","outcomes","strategic","equilibria","planner","summary","fixed_screen","externalities","witnesses","equilibrium_deviations","paths")
T<-setNames(lapply(tables,function(n)readt(dir,n)),tables)
P<-profiles(D$populations)
compare(T$profiles,P,c("population","profile"),"profiles")
SC<-bnd(lapply(seq_len(nrow(D$populations)),function(i){
  p<-D$populations[i,];m<-D$markets
  data.frame(scenario=paste(p$population,m$market,sep="_"),population=p$population,low=p$low,high=p$high,N=p$low+p$high,m)
}))
compare(T$scenarios,SC,"scenario","scenarios")
for(n in setdiff(tables,c("profiles","scenarios")))check(all(T[[n]]$scenario%in%SC$scenario),paste(n,"unknown scenario"))
R<-D$regimes$regime
terms<-lapply(seq_along(R),function(k)make_term(D,D$regimes[k,]))
queues<-lapply(terms,function(t)prefix_oracle(t$weight,t$pass,max(SC$vacancies)))
make_case<-function(si){
  sc<-SC[si,];p<-P[P$population==sc$population,];M<-as.matrix(p[cols])
  sub<-lapply(T,function(t)if("scenario"%in%names(t))t[t$scenario==sc$scenario,,drop=FALSE]else NULL)
  O<-lapply(seq_along(R),function(k){
    o<-t(vapply(seq_len(nrow(M)),function(i)oracle_out(M[i,],sc$vacancies,sc$budget,D$regimes[k,],terms[[k]],D$payoff,queues[[k]]),numeric(length(oracle_out(M[1,],sc$vacancies,sc$budget,D$regimes[k,],terms[[k]],D$payoff,queues[[k]])))))
    # vapply drops names on an unnamed prototype; restore names explicitly.
    colnames(o)<-names(oracle_out(M[1,],sc$vacancies,sc$budget,D$regimes[k,],terms[[k]],D$payoff,queues[[k]]))
    data.frame(scenario=sc$scenario,profile=p$profile,regime=R[k],o,check.names=FALSE)
  })
  list(sc=sc,p=p,M=M,sub=sub,O=O,R=R)
}
if(Sys.getenv("M09_VERIFY_LIBRARY")!="1"){
  totals<-c(outcomes=0,edges=0)
  for(si in seq_len(nrow(SC))){
    x<-make_case(si)
    totals<-totals+do.call(audit_case,x)
    cat("verified",x$sc$scenario,"\n");flush.console()
  }
  cat("II-M09 independent verification:",totals[1],"queue/payoff outcomes;",totals[2],"unilateral applicant edges; all twelve tables checked\n")
}
