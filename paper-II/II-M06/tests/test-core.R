source("R/core.R");source("R/graph.R");source("R/solve.R")
# Independent basic vertex enumeration against small_lp (bounded toy cases).
vertex<-function(B,b,c){
  n<-ncol(B);Q<-rbind(B[-1,,drop=FALSE],-diag(n));rhs<-c(b[-1],rep(0,n))
  J<-combn(nrow(Q),n-1);v<-numeric()
  for(i in seq_len(ncol(J))){
    ix<-J[,i];M<-rbind(B[1,],Q[ix,,drop=FALSE])
    x<-tryCatch(as.numeric(solve(M,c(b[1],rhs[ix]))),error=function(e)NULL)
    if(!is.null(x)&&all(Q%*%x<=rhs+1e-8))v<-c(v,sum(c*x))
  }
  if(length(v))max(v)else NA_real_
}
ncheck<-0L
check<-function(ok){gate(ok,paste("CORE_CHECK",ncheck+1));ncheck<<-ncheck+1L}
for(k in c(.0,.1,.25,.5,.75,1,1.1))for(z in c(.1,.5,1))for(n in 2:3){
  B<-rbind(rep(1,n),-seq_len(n)/n,rev(seq_len(n))/n);b<-c(1,-k,z);c<-seq_len(n)^2
  v<-vertex(B,b,c);s<-small_lp(B,b,c)
  check(if(is.na(v))s$status=="INFEASIBLE_RESTRICTED"else s$status=="OPTIMAL"&&close(s$value,v))
}
toy<-list(ids=c("a","b"),M=rbind(c(1,1,.4,.4,.8,.8),c(.2,.2,0,0,0,0)))
s<-solve_problem(toy,0,1,.2,.4,"menu")
check(s$status=="OPTIMAL_CERTIFIED"&&close(s$lower,.6)&&close(s$phase2$lam,c(.5,.5)))
check(discrete_menu(toy,0,1,.2,.4)$status=="NO_MENU_POLICY")
s<-solve_problem(toy,0,1,.3,.2,"menu")
check(s$status=="INFEASIBLE_CERTIFIED"&&close(s$min_violation,2/15)&&s$phase1$upper<0)
o<-list(ids=c("a","b"),M=rbind(c(1,0,0,0,0,0),c(0,1,0,0,0,0)))
s<-solve_problem(o,0,1,0,1,"menu")
check(close(s$lower,.5)&&close(s$phase2$lam,c(.5,.5))&&close(discrete_menu(o,0,1,0,1)$value,0))
for(p in c(0,.1,.5,.9,1))for(l in c(0,.2,1))for(r in c(0,.3,1)){
  z<-bayes(p,l,r);q<-p*l+(1-p)*r
  check(close(z[1],q)&&(if(q==0)is.na(z[2])else close(z[2],p*l/q)))
}
d<-read_design();row<-d$cases[1,];row$H<-1;row$cash<-4
g<-build_graph(d,row,"all");a<-which(g$actions$node==g$root)
M<-t(vapply(a,function(j){ch<-integer(nrow(g$nodes));ch[g$root]<-j;evaluate_policy(g,ch)$metrics},numeric(6)))
for(set in c("all","truthful"))for(w in list(c(.5,.5,0,0,0,0),c(0,0,1,0,0,0),c(1,-2,3,-4,-1,2),c(0,0,0,0,-1,-1))){
  p<-price(g,w,set);m<-if(set=="truthful")M[g$actions$action[a]!="inaccurate_search",]else M
  check(close(p$value,max(as.numeric(m%*%w))))
}
row$cash<-0;g<-build_graph(d,row,"all");p<-price(g,c(.5,.5,0,0,0,0),"truthful")
check(evaluate_policy(g,p$choice)$root_action=="default")
check(close(evaluate_policy(g,p$choice)$metrics,c(-1,-1,0,0,1,1)))
cat("CORE PASS:",ncheck,"checks (independent LP vertices, constrained mixtures, Bayes and one-stage DP/default)\n")
