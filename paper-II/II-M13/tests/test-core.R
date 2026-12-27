options(warn=2)
source("R/design.R");source("R/report.R")
x<-read13();D<-x$D;P<-x$P;d<-x$d;B<-bank12(d);A<-augment13(d,B,P);G<-groups13(P)
n<-0L;test<-function(x,label){if(!isTRUE(x))stop(label,call.=FALSE);n<<-n+1L}
test(nrow(D)==30&&sum(D$panel=="factorial")==24&&sum(D$panel=="central")==6,"public design")
test(nrow(P)==6&&nrow(A$worlds)==528&&nrow(A$kernels)==2112,"joint Cartesian bank")
test(nrow(A$worlds[A$worlds$scenario%in%D$scenario,])==144,"anchor world bank")
M<-membership13(A,P)
test(nrow(M)==2112&&length(G)==12,"disclosure membership")
for(i in seq_len(nrow(A$worlds))){
  w<-A$worlds[i,];q<-M[M$scenario==w$scenario&M$environment==w$environment,]
  test(nrow(q)==4&&setequal(q$disclosure,c("hidden","train","screen","both")),"partition covers each world once per disclosure")
  test(all(q$parameter_id==w$parameter_id),"parameter identity")
}
for(i in seq_len(nrow(A$kernels))){
  k<-A$kernels[i,];z<-B$by_scale[[as.character(k$pass_scale)]]
  z<-z[z$scenario==k$scenario&z$environment==k$base_environment&z$skill==k$skill&z$action==k$action,]
  test(nrow(z)==1&&near9(as.numeric(z[c("hire","flag","reject","retain","screen","slots","applications","intake")]),as.numeric(k[c("hire","flag","reject","retain","screen","slots","applications","intake")])),"kernel correspondence")
}
for(id in c("j001","j009","j017","j025","j029","j030")){
  ca<-D[D$context_id==id,];g<-graph13(d,A,ca,P$parameter_id,"none")
  w<-A$worlds[match(paste(ca$scenario,g$env),paste(A$worlds$scenario,A$worlds$environment)),]
  test(!anyNA(w$parameter_id)&&nrow(g$N[[1]])==1&&g$N[[1]]$path=="root","hidden root")
  ix<-which(g$N[[2]]$path=="root/train:success");iy<-which(g$N[[2]]$path=="root/train:fail")
  test(length(ix)==1&&length(iy)==1&&near9(as.vector(g$M[[2]][ix,]),w$train_success)&&near9(as.vector(g$M[[2]][iy,]),1-w$train_success),"hidden skill probability")
  test(g$N[[2]]$cash[ix]==ca$cash-ca$train_tokens&&g$N[[2]]$cash[iy]==ca$cash-ca$train_tokens,"public costs")
  test(all(g$N[[2]]$skill[ix]=="H"&g$N[[2]]$skill[iy]=="L"),"observable outcomes")
  test(!any(grepl("p[0-9][0-9]:w",unlist(lapply(g$N,function(n)n$path)))),"no hidden identifier in history")
  a<-graph13(d,A,ca,P$parameter_id,"free");test(nrow(a$N[[1]])==2&&near9(colSums(a$M[[1]]),rep(1,g$W)),"signal mass")
  h<-A$kernels[A$kernels$scenario==ca$scenario&A$kernels$skill=="L"&A$kernels$action=="basic",]
  cut<-A$thresholds$threshold[match(ca$scenario,A$thresholds$scenario)]
  truth<-ifelse(h$hire[match(g$env,h$environment)]>=cut,.8,.2)
  test(near9(a$signal,truth),"fixed joint threshold")
  for(p in P$parameter_id){
    b<-graph13(d,A,ca,p,"none")
    j<-match(b$env,g$env)
    test(!anyNA(j)&&near9(b$signal,truth[j]),"same diagnostic threshold in subset")
    z<-numeric(b$W*length(MET11));z[seq_len(b$W)]<-1/b$W
    o<-price11(b,z,"full");r<-eval11(b,o$choice,"full");t<-transfer13(g,r$rules,"full")
    test(near9(as.vector(matrix11(t$v,g)[j,,drop=FALSE]),r$v,1e-8),"literal transfer own subgroup")
    test(all(abs(rowSums(t$first)-1)<1e-9),"transfer mass")
  }
}
# Exact LP master row-generation tests against frozen all-row dense simplex:
# omitted last active rows are genuinely necessary.
Q<-rbind(c(1,1,0),cbind(-seq(0,.5,length.out=50),0,1))
rhs<-c(1,rep(.9,49),.2);obj<-c(0,0,1)
a<-small_lp(Q,rhs,obj);b<-small_lp_dense13(Q,rhs,obj)
test(a$status=="OPTIMAL"&&abs(a$value-b$value)<1e-8&&all(as.vector(Q%*%a$x)-rhs<=1e-7),"LP value row generation")
test(abs(a$value-.7)<1e-8&&length(a$y)==nrow(Q)&&abs(sum(a$y*rhs)-a$value)<1e-7,"LP full dual certificate")
Q<-rbind(c(1,1,0),matrix(rep(c(-1,0,-1),49),ncol=3,byrow=TRUE),c(0,-1,-1))
rhs<-c(1,rep(-.75,50));obj<-c(0,0,-1)
a<-small_lp(Q,rhs,obj);b<-small_lp_dense13(Q,rhs,obj)
test(a$status=="OPTIMAL"&&abs(a$value+.25)<1e-8&&abs(a$value-b$value)<1e-8,"LP mandate row generation")
test(length(a$y)==nrow(Q)&&all(a$y[-1]>=-1e-8)&&abs(sum(a$y*rhs)-a$value)<1e-7,"LP mandate full dual")
test(class13("OPTIMAL_CERTIFIED","OPTIMAL_CERTIFIED",1.01e-6,1.02e-6)=="GAIN_CERTIFIED","strict gain")
test(class13("OPTIMAL_CERTIFIED","OPTIMAL_CERTIFIED",-1e-9,1e-7)=="EPS_EQUIVALENT","near equivalence")
test(class13("OPTIMAL_CERTIFIED","OPTIMAL_CERTIFIED",.9e-6,1.1e-6)=="UNRESOLVED_NEAR_EPS","unresolved")
test(class13("INFEASIBLE_CERTIFIED","OPTIMAL_CERTIFIED",NA,NA)=="FEASIBILITY_RESCUE","rescue")
cat("II-M13 core:",n,"assertions PASS\n")
