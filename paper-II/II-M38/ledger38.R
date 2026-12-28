# Two-admitted-world upper bounds, checked against existing full-support lower
# witnesses. No production model changes and no additional global pricing.
args <- commandArgs(TRUE); stopifnot(length(args)==3)
engine <- normalizePath(args[1]); home <- normalizePath(args[2]); output <- args[3]
dir.create(output,recursive=TRUE,showWarnings=FALSE)
rd <- function(n,file) read.csv(file.path(engine,"baseline",paste0("m",n),"expected",paste0(file,".csv")))
sc <- "low_heavy_J3_B26"
finite <- subset(rd(16,"kernels"),scenario==sc)
closures <- subset(rd(17,"marginal"),scenario==sc)
edges <- rd(17,"reach_states")
# Membership of these two closure paths: initial state, then reachable state
# 2184 at every date following early activation; source path holds thereafter.
edge <- subset(edges,graph_id==paste0(sc,":baseline:2:0.75:2"))
stopifnot(all(c(84,784,2184)%in%edge$start[edge$end==2184]))
path <- function(src,initial) {
  z <- subset(closures,base_environment==src & path_id=="early" & state==ifelse(t==1,initial,2184))
  stopifnot(nrow(z)==16,all(table(z$t)==4)); z
}
A <- path("p01:w006",784)
X <- subset(finite,environment=="frozen:late_deep:p01:w012")
Y <- path("p01:w005",84)
reg <- read.csv(file.path(engine,"expected","regimes.csv"))
r <- subset(reg,regime=="r110"); stopifnot(nrow(r)==1,r$screen==.65,r$retention==.8,r$training==1)
w <- subset(rd(17,"worlds"),scenario==sc & base_environment%in%c("p01:w005","p01:w006","p01:w012"))
stopifnot(nrow(w)>0,all(w$train_success==.35),all(w$pass_scale==.75))
makeK <- function(z) {
  k <- array(NA_real_,c(4,2,2,3))
  for(i in seq_len(nrow(z))) {
    row <- z[i,]; h <- r$screen*row$hire; f <- row$flag
    k[row$t,match(row$skill,c("L","H")),match(row$action,c("basic","evidence")),] <- c(h,f,1-h-f)
  }
  stopifnot(!anyNA(k),min(k)>=0,max(abs(apply(k,c(1,2,3),sum)-1))<1e-12); k
}
# All public histories have ONE decision shared by the two worlds. At each
# recursive call carry separate reach masses; the terminal and flow rewards
# are linear in those masses. Dropping distress cap gives an outward upper
# bound on 6*min_w E_w + min_w U_w, also for ex-ante policy mixtures.
upper <- function(H,kE,kU,parameters) {
  v <- function(t,cash,z,skill,ready,used,mE,mU) {
    beta <- .85
    if(t>H) {
      terminal <- if(z=="outside") .10 else if(z=="distress") -.30 else 1.15*(z=="career")+.18*(skill==2)+.06*ready
      return(6*mE*(z=="career")+mU*beta^H*terminal)
    }
    if(mE+mU==0) return(0)
    branch <- function(delta,reward,prob=c(1,1),next_z=z,next_skill=skill,next_ready=ready,next_used=used) {
      stopifnot(cash+delta>=0)
      beta^(t-1)*mU*prob[2]*reward + max(v(t+1,cash+delta,next_z,next_skill,next_ready,next_used,mE*prob[1],mU*prob[2]))
    }
    if(z=="career") {
      p <- c(.70,.91)[skill]*r$retention
      return(c(work=branch(1,1,rep(p,2))+branch(1,.82,rep(1-p,2),"search")))
    }
    if(z=="outside") return(c(outside=branch(1,.18)))
    if(z=="distress") {
      a <- c(distress=branch(0,-.22))
      if(!used) a["recover"] <- branch(2,-.15,c(.45,.45),"search",next_used=TRUE)+branch(0,-.15,c(.55,.55),next_used=TRUE)
      return(a)
    }
    p <- parameters
    a <- numeric()
    if(cash>=p$wait) a["wait"] <- branch(-p$wait,.05)
    if(cash>=p$gate) a["bridge"] <- branch(p$bridge,.12)
    if(cash>=1) {
      a["stop"] <- branch(-1,.08,next_z="outside")
      if(!ready) a["build"] <- branch(-1,-.08,next_ready=TRUE)
    }
    if(cash>=2 && skill==1) a["train"] <- branch(-2,-.15,c(.35,.35),next_skill=2)+branch(-2,-.15,c(.65,.65))
    for(j in 1:2) {
      cost <- c(p$basic,2)[j]; if(cash<cost || (j==2 && !ready)) next
      prob <- cbind(kE[min(t,4),skill,j,],kU[min(t,4),skill,j,])
      u <- c(-.02,-.17)[j]
      a[c("basic","evidence")[j]] <- branch(-cost,u,prob[1,],"career")+branch(-cost,u-.45,prob[2,])+branch(-cost,u,prob[3,])
    }
    if(!length(a)) a <- c(default=branch(0,-.55,next_z="distress"))
    a
  }
  v(1,3,"search",1,FALSE,FALSE,1,1)
}
# Existing full-support lower witnesses only use bridge/build/evidence/work;
# the only changed primitive their action histories use is bridge income.
# Verify all reachable stored rule histories against all 32 grid settings.
replay_cash <- function(rule,p) {
  for(i in seq_len(nrow(rule))) {
    q <- rule[i,]; path <- strsplit(q$path,"/",fixed=TRUE)[[1]][-1]
    cash <- 3; ok <- TRUE
    for(step in path) {
      act <- sub(":.*","",step)
      if(act=="bridge") {ok<-ok && cash>=p$gate; cash<-cash+p$bridge}
      else if(act=="build") {ok<-ok && cash>=1; cash<-cash-1}
      else if(act=="evidence") {ok<-ok && cash>=2; cash<-cash-2}
      else if(act=="work") cash<-cash+1
      else stop("unexpected action")
    }
    gate <- switch(q$action,bridge=p$gate,build=1,evidence=2,work=0,stop("unexpected action"))
    if(!ok || cash<gate) return(FALSE)
  }
  TRUE
}
grid <- expand.grid(wait=c(.5,1),basic=c(.5,1),bridge=c(.5,1),gate=c(.5,1))
rows <- list()
for(H in c(3,5)) {
  loc <- file.path(home,"m37-results",if(H==5)"hold" else "")
  z <- read.csv(file.path(loc,"ledger-results.csv")); old <- subset(z,case=="rescaled")
  rule <- read.csv(file.path(loc,"rescaled-rules.csv")); support <- read.csv(file.path(loc,"rescaled-support.csv"))
  stopifnot(nrow(support)==1,support$lambda==1,old$D==0,old$worlds==2457504,all(rule$action%in%c("bridge","build","evidence","work")))
  kE<-makeK(if(H==3)A else X); kU<-makeK(if(H==3)A else Y)
  stopU <- .08+sum(.18*.85^(seq_len(H-1)))+.10*.85^H
  stopifnot(abs(stopU-old$stop)<1e-12)
  for(i in seq_len(nrow(grid))) {
    p<-grid[i,]; feasible<-replay_cash(rule,p)
    a<-upper(H,kE,kU,p)
    lower<-if(feasible) 6*old$E+old$U-stopU else 0
    hi<-max(a)-stopU
    # Lower is from retained full-support fixed-policy guarantees; same reward
    # law and action histories when feasible, otherwise guaranteed STOP.
    stopifnot(lower<=hi+1e-10,abs(hi-lower)<1e-10)
    lo_out<-max(0,lower-1e-10); hi_out<-max(lo_out,hi+1e-10)
    rows[[length(rows)+1]]<-data.frame(H,p,first=names(which.max(a)),lower=lo_out,upper=hi_out,gap=hi_out-lo_out,raw_lower=lower,raw_upper=hi,best_nonstop=max(a[names(a)!="stop"])-stopU,old_rule_feasible=feasible)
  }
}
v<-do.call(rbind,rows)
stopifnot(nrow(v)==32,all(v$gap>=0),max(v$gap)<3e-10,all(v$first[v$H==3]=="bridge"),all(v$first[v$H==5 & v$bridge==1]=="bridge"),
          all(v$first[v$H==5 & v$bridge==.5]=="stop"),all(v$lower[v$H==5 & v$bridge==.5]==0),
          max(v$best_nonstop[v$H==5 & v$bridge==.5])< -.0253)
write.csv(v,file.path(output,"ledger-grid.csv"),row.names=FALSE); print(v); cat("PASS 32 matched upper/lower bounds; conditional on M37 full-support lower witnesses.\n")
