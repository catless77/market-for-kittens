# Independent base-R finite LP oracle. No calls to Python's analytic bounds.
args <- commandArgs(trailingOnly=TRUE)
dir <- if(length(args)) args[1] else "results"
g <- read.csv(file.path(dir,"policy-grid.csv"),stringsAsFactors=FALSE)
cases <- read.csv(file.path(dir,"cases.csv"),stringsAsFactors=FALSE)
evidence <- read.csv("evidence.csv",stringsAsFactors=FALSE)
tol <- 1e-8
eq <- function(a,b,what="numeric") {
  stopifnot(length(a)==length(b))
  if(any(!is.finite(a)) || any(!is.finite(b)) || max(abs(a-b))>tol) stop(what,": ",paste(a,collapse=",")," vs ",paste(b,collapse=","))
}
stopifnot(nrow(cases)==14,nrow(g)==10976,nrow(evidence)==2)
ps <- evidence[evidence$source_id=="PS",]; wb <- evidence[evidence$source_id=="WB",]
# Check no proxy and no LATE conversion. This checks transcription correspondence,
# not independent re-extraction of source PDF.
eq(c(ps$control_mean,ps$offer_mean,ps$itt),c(.204,.611,.407))
eq(c(wb$control_mean,wb$itt,wb$se,wb$late),c(.240,.067,.031,.092))
for(i in seq_len(nrow(cases))) {
  z <- cases[i,]
  if(z$case=="PS_point") eq(c(z$p0,z$p1),c(ps$control_mean,ps$offer_mean))
  else if(z$case=="WB_point") eq(c(z$p0,z$p1),c(wb$control_mean,wb$control_mean+wb$itt))
  else if(startsWith(z$case,"PS_stress")) {
    nums <- as.numeric(strsplit(z$case,"_")[[1]][3:4])
    eq(c(z$p0,z$p1),c(ps$control_mean,ps$offer_mean)+nums*.05)
  } else {
    k <- as.numeric(strsplit(z$case,"_")[[1]][3])
    eq(c(z$p0,z$p1),c(wb$control_mean,wb$control_mean+wb$itt+k*1.96*wb$se))
  }
}
# Matrix columns are possible response/signal states, plus optional nonnegative slack.
# Enumerate all invertible bases once for each structure, then all nonnegative
# feasible basic solutions for each equality RHS. This is vertex enumeration, not
# analytic clipping of x or use of Fréchet formulas.
structures <- list()
for(mode in unique(g$variant)) {
  cells <- expand.grid(s=0:1,y0=0:1,y1=0:1)
  if(startsWith(mode,"monotone")) cells <- subset(cells,y1>=y0)
  D <- cells$y1-cells$y0
  A <- rbind(1,cells$y0,cells$y1,cells$s)
  oriented <- endsWith(mode,"oriented")
  if(oriented) A <- rbind(cbind(A,0),c(D*cells$s,-1))
  bases <- list()
  for(idx in combn(ncol(A),nrow(A),simplify=FALSE)) {
    Q <- A[,idx,drop=FALSE]
    if(qr(Q)$rank==nrow(A)) bases[[length(bases)+1L]] <- list(idx=idx,inv=solve(Q))
  }
  structures[[mode]] <- list(cells=cells,D=D,A=A,bases=bases,oriented=oriented)
}
vertices <- function(p0,p1,s,mode) {
  obj <- structures[[mode]]
  b <- c(1,p0,p1,s)
  if(obj$oriented) b <- c(b,s*(p1-p0))
  rows <- list()
  for(basis in obj$bases) {
    sol <- as.vector(basis$inv %*% b)
    if(min(sol)>=-tol) {
      q <- rep(0,ncol(obj$A)); q[basis$idx] <- sol
      eq(as.vector(obj$A %*% q),b,"LP equality")
      rows[[length(rows)+1L]] <- q[seq_len(nrow(obj$cells))]
    }
  }
  stopifnot(length(rows)>0)
  do.call(rbind,rows)
}
# Compute each rule by evaluating each conditional assignment per state:
# no direct algebraic x-bound formulas are used for these calculations.
welfare <- function(Q,cells,c,d) {
  D <- cells$y1-cells$y0
  rules <- cbind(0,1,cells$s,1-cells$s)
  sweep(Q %*% ((D-c)*rules),2,c(0,0,d,d),"-")
}
labels <- c("NEVER","ALWAYS","PLUS","MINUS")
picks <- function(v,val) paste(labels[abs(v-val)<tol],collapse="|")
cache <- new.env(hash=TRUE)
for(i in seq_len(nrow(g))) {
  z <- g[i,]; p0<-z$p0;p1<-z$p1;s<-z$s;mode<-z$variant
  key<-paste(p0,p1,s,mode)
  obj<-structures[[mode]]; cs<-obj$cells
  if(!exists(key,envir=cache,inherits=FALSE)){
    V<-vertices(p0,p1,s,mode)
    # Independence witness constructed directly from joint response masses.
    # Choose the nested coupling whenever p1>=p0; otherwise nested reversed.
    # All experiment deltas positive, so compatible with monotonic variants.
    both<-min(p0,p1)
    masses<-ifelse(cs$y0==1 & cs$y1==1,both,
             ifelse(cs$y0==1,p0-both,ifelse(cs$y1==1,p1-both,1-p0-p1+both)))
    ind<-masses*ifelse(cs$s==1,s,1-s)
    eq(c(sum(ind),sum(ind*cs$y0),sum(ind*cs$y1),sum(ind*cs$s)),c(1,p0,p1,s),"independence margins")
    if(obj$oriented) eq(sum(ind*obj$D*cs$s),s*(p1-p0),"independence orientation")
    assign(key,rbind(V,ind),envir=cache)
  }
  Q<-get(key,envir=cache,inherits=FALSE)
  x<-as.vector(Q %*% (obj$D*cs$s))
  eq(range(x),c(z$x_lo,z$x_hi),"signal association range")
  k<-cases[cases$case==z$case,]
  if(mode=="unrestricted") {
    eq(range(as.vector(Q%*%(obj$D==1))),c(k$benefit_lo,k$benefit_hi),"benefit bounds")
    eq(range(as.vector(Q%*%(obj$D== -1))),c(k$harm_lo,k$harm_hi),"harm bounds")
  }
  v<-welfare(Q,cs,z$c,z$d)
  free<-welfare(Q,cs,z$c,0)
  baseline<-max(v[1,1:2])
  eg<-apply(free,1,max)-baseline
  eq(range(eg),c(z$gross_lo,z$gross_hi),"gross EVSI extrema")
  eq(range(eg-z$d),c(z$net_lo,z$net_hi),"net information extrema")
  eq(baseline,z$immediate,"baseline")
  stopifnot(as.integer(max(eg)>z$d+tol)==z$possible_strict_gain,as.integer(min(eg)>z$d+tol)==z$uniform_strict_gain)
  low<-apply(v,2,min); high<-apply(v,2,max)
  regret<-apply(apply(v,1,max)-v,2,max)
  eq(low,as.numeric(z[1,paste0(labels,"_worst")]),"worst policy value")
  eq(high,as.numeric(z[1,paste0(labels,"_best")]),"best policy value")
  eq(regret,as.numeric(z[1,paste0(labels,"_max_regret")]),"policy regret")
  eq(max(low),z$maximin,"maximin")
  eq(min(regret),z$minimax_regret,"minimax")
  stopifnot(picks(low,max(low))==z$maximin_policy,picks(regret,min(regret))==z$minimax_policy)
  # PLUS with x=threshold is exactly equal to best immediate policy.
  eq(z$plus_threshold-z$c*z$s-z$d,baseline,"strict threshold")
}
cat("PASS direct 8-cell LP vertex oracle:",nrow(g),"policy rows;",length(ls(cache)),"unique feasible LPs\n")
w<-read.csv(file.path(dir,"signal-witnesses.csv"),stringsAsFactors=FALSE)
for(ca in unique(w$case)) for(md in unique(w$variant)) for(tg in unique(w$target)){
  q<-subset(w,case==ca & variant==md & target==tg)
  z<-subset(g,case==ca & variant==md & s==.5)[1,]
  stopifnot(nrow(q)==8,all(q$mass>=-tol),!anyDuplicated(q[,c("sig","y0","y1")]))
  eq(c(sum(q$mass),sum(q$mass*q$y0),sum(q$mass*q$y1),sum(q$mass*q$sig)),c(1,z$p0,z$p1,.5))
  x<-sum(q$mass*q$sig*(q$y1-q$y0))
  expected<-switch(tg,low=z$x_lo,high=z$x_hi,independent=z$delta*.5)
  eq(x,expected)
  if(tg=="independent") for(a in 0:1) for(b in 0:1) {
    eq(sum(q$mass[q$sig==1 & q$y0==a & q$y1==b]),.5*sum(q$mass[q$y0==a & q$y1==b]),"full signal independence")
  }
  if(startsWith(md,"monotone")) eq(sum(q$mass[q$y0>q$y1]),0)
  if(endsWith(md,"oriented")) stopifnot(x>=.5*z$delta-tol)
}
cat("PASS",nrow(w),"explicit joint signal witness cells in",nrow(w)/8,"distributions\n")
w<-read.csv(file.path(dir,"response-witnesses.csv"),stringsAsFactors=FALSE)
for(ca in unique(w$case)) for(tg in unique(w$target)){
  q<-subset(w,case==ca & target==tg);z<-subset(cases,case==ca)
  stopifnot(nrow(q)==4,all(q$mass>=-tol),!anyDuplicated(q[,c("y0","y1")]))
  eq(c(sum(q$mass),sum(q$mass*q$y0),sum(q$mass*q$y1)),c(1,z$p0,z$p1))
  eq(sum(q$mass*(q$y0==0 & q$y1==1)),if(tg=="low") z$benefit_lo else z$benefit_hi)
  eq(sum(q$mass*(q$y0==1 & q$y1==0)),if(tg=="low") z$harm_lo else z$harm_hi)
}
cat("PASS",nrow(w),"explicit potential-outcome witness cells in",nrow(w)/4,"distributions\n")
cat("PASS source contrast identity, independent LP, policy values, regret and thresholds\n")
