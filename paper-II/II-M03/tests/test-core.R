source("baseline/m01-model.R");source("baseline/m02-core.R");source("R/core.R");source("R/scenarios.R")
near<-function(a,b,tol=1e-10)stopifnot(length(a)==length(b),all(abs(a-b)<tol))
bad<-function(expr,code) {
  e<-tryCatch({force(expr);NULL},error=identity)
  stopifnot(inherits(e,"error"),grepl(code,conditionMessage(e),fixed=TRUE))
}
K<-c(0,0,1,1);D<-c(0,1,0,1); A<-c(-1,-1.9,1,.1); R<-c(0,0,-.15,0)
L<-test_likelihood(K,D,c(.8,.8,.8,.9))
near(as.vector(L),as.vector(matrix(c(.18,.02,.72,.08,.04,.16,.16,.64,.72,.08,.18,.02,.16,.64,.04,.16),4,byrow=TRUE)))
stopifnot(all(is.na(post(rep(0,4)))))
near(post(c(0,1,3,0)),c(0,.25,.75,0))
bad(post(c(-1,1,0,0)),"M03_MASS");bad(test_likelihood(K,D,c(1.1,1,1,1)),"M03_TEST")
bad(screen_policy(c(.5,.4,0,0),L,A,R,0),"M03_POLICY_INPUT")
bad(screen_policy(rep(.25,4),L,A,R,-.1),"M03_POLICY_INPUT")
p<-rep(.25,4)
perfect<-test_likelihood(K,D,rep(1,4))
only<-screen_policy(p,perfect,A,R,0)
stopifnot(only$policy=="test");near(only$alpha,c(0,0,1,1))
uninformative<-test_likelihood(K,D,rep(.5,4))
v<-screen_policy(p,uninformative,A,R,0)
near(v$evsi,0);stopifnot(v$policy!="test")
tie<-screen_policy(p,L,rep(0,4),rep(0,4),0)
stopifnot(tie$policy=="reject",all(tie$branch=="reject"))
p0<-c(1,0,0,0); no<-screen_policy(p0,perfect,A,R,0)
stopifnot(sum(no$branch=="unreachable")==3,no$policy=="reject")
# Exact switching frontier at the value of information; below it, pay for test.
p<-c(.5,0,.5,0); frontier<-screen_policy(p,L,A,R,0)$evsi
stopifnot(frontier>0,screen_policy(p,L,A,R,frontier)$policy!="test",
          screen_policy(p,L,A,R,frontier-1e-6)$policy=="test")
# Independently enumerate each contingent accept/reject policy and both no-test policies.
bits<-as.matrix(expand.grid(rep(list(0:1),4)))
priors<-as.matrix(expand.grid(rep(list(0:10),3)));priors<-priors[rowSums(priors)<=10,,drop=FALSE]
priors<-cbind(priors,10-rowSums(priors))/10
count<-0L
for(i in seq_len(nrow(priors)))for(c in c(0,.03,.12,.35,1))for(l in list(L,perfect,uninformative)){
  p<-priors[i,]; v<-screen_policy(p,l,A,R,c)
  val<-c(sum(p*A),sum(p*R),vapply(1:16,function(j)sum(p*(R+(A-R)*(l%*%bits[j,])))-c,numeric(1)))
  near(v$net,max(val));stopifnot(v$evsi>=0,all(v$alpha>=0&v$alpha<=1))
  count<-count+1L
}
cat("PASS",count,"prior-cost-technology cases against 18-rule enumeration; frontier, ties, domains, zero support\n")
# Frozen M02 core replay: independent historical output values, all 264 markets.
x<-read.csv("baseline/m02-expected-strata.csv"); y<-read.csv("baseline/m02-expected-market.csv")
for(i in seq_len(nrow(y))){
  t<-y[i,]; g<-x[x$world==t$world&x$scenario==t$scenario&x$mode==t$mode&x$J==t$J,]
  a<-market(g$N,g$pool_p,g$q,g$r,g$weight,t$J,t$mode)
  for(n in c("eligible","screened","none","rejected","started","early_exit","retained"))near(a[[n]],g[[n]])
  for(n in c("consumed","unused_capacity","unfilled"))near(a[[n]],t[[n]])
  near(c(sum(a$eligible),sum(a$screened),sum(a$rejected),sum(a$started),sum(a$retained)),
       as.numeric(t[1,c("eligible","screened","rejected","started","retained")]))
}
cat("PASS M02 historical bridge:",nrow(y),"markets;",nrow(x),"strata\n")
o<-generate_m03(read_design());s<-o$screening;m<-o$market;a<-o$strata
u<-s[s$belief=="adaptive",];v<-s[s$belief=="stale",]
stopifnot(all(u$F==v$F&u$cost==v$cost&u$signal==v$signal))
# Correct beliefs maximize conditional employer value in identical signal cells,
# not the aggregate value after endogenous (heuristic) reweighting.
stopifnot(all(u$realized_net>=v$realized_net-1e-10))
near(u$realized_net,u$perceived_net)
near(u$realized_net[u$F==100],v$realized_net[v$F==100])
stopifnot(all(a$N[a$F==0&a$strategy=="F"]==0),all(is.na(a$sustain_prob[a$N==0])),
          all(is.na(a$net_utility[a$N==0])),all(a$retained[a$N==0]==0),
          all(m$screened[m$J==0]==0),all(m$started[m$J==0]==0),
          all(m$inaccurate_started[m$F==0]==0),all(is.na(m$inaccurate_acceptance_rate[m$F==0])),
          all(m$wrongful_rejected[m$F==300]==0),all(is.na(m$wrongful_rejection_rate[m$F==300])),
          all(m$started<=m$J+1e-9),all(m$consumed<=m$J+1e-9))
near(m$none+m$rejected+m$early_exit+m$retained,m$N)
n<-m[m$mode=="no_refill",];r<-m[m$mode=="refill",]
stopifnot(all(r$screened>=n$screened-1e-9),all(r$started>=n$started-1e-9),all(r$retained>=n$retained-1e-9))
cat("PASS 63 matched local conditional decisions, belief coincidence, absent cohorts, capacity, error denominators, refill\n")
# NONCANONICAL LIMIT WITNESS: all candidates are competent, independent of
# truthfulness, with otherwise inherited inputs. High test cost/slack capacity.
# This is a counterexample to universal V dominance, NOT a prevalence estimate
# or proposal for changing a candidate's claimed credentials.
d<-read_design();d$co$competent[]<-1
# Reconstruct the changed design through its public config path, not by altering
# the already-computed latent masses.
tmp<-tempfile("m03-witness-");dir.create(tmp)
stopifnot(all(file.copy(list.files("config",full.names=TRUE),tmp)))
write.csv(d$co,file.path(tmp,"cohort.csv"),row.names=FALSE)
d2<-read_design(tmp);unlink(tmp,recursive=TRUE)
d2$mix<-100;d2$cost<-.35;d2$J<-100
w<-generate_m03(d2)$strata
w<-w[w$belief=="adaptive"&w$mode=="no_refill",]
near(w$sustain_prob,c(.15*.92,.24*.92,.30*.82))
near(w$net_utility,c(.15*(.92+.08*.1)-.01,.24*(.92+.08*.1)-.01,.30*(.82-.18*.15)-.02))
stopifnot(w$sustain_prob[3]>w$sustain_prob[2],w$net_utility[3]>w$net_utility[2])
cat("PASS noncanonical all-competent slack-market counterexample to universal V dominance\n")
