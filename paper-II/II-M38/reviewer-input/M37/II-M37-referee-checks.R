#!/usr/bin/env Rscript
# The Market for Kittens II, M37. Independent review, 2026-12-28.
# Unpack the main M37 ZIP and the unchanged M36 replay engine side by side.
# Rscript II-M37-referee-checks.R /path/to/parent-of-paper-II
# A direct path to paper-II or II-M37 also works. Base R, no writes, no network.
# No author programs are sourced. We condition on the supplied tables of transition
# kernels and on prior numerical certificates where explicitly used.
options(digits=12, warn=2)
args <- commandArgs(TRUE)
home <- if(length(args)) args[1] else "."
for(d in c("paper-II","II-M37")) if(dir.exists(file.path(home,d))) home <- file.path(home,d)
home <- normalizePath(home)
engine <- file.path(dirname(home),"II-M27")
if(!file.exists(file.path(home,"m37-results","ledger-results.csv"))) stop("Missing M37 tree")
if(!file.exists(file.path(engine,"baseline","m17","expected","marginal.csv")))
  stop("The M36 replay ZIP must supply paper-II/II-M27 alongside paper-II/II-M37")
readtab <- function(...) read.csv(file.path(...),stringsAsFactors=FALSE)
basefile <- function(n,name) readtab(engine,"baseline",paste0("m",n),"expected",paste0(name,".csv"))
evidence <- function(n,name) readtab(home,"evidence",paste0("II-M",n),"expected",paste0(name,".csv"))
out <- function(name) readtab(home,"m37-results",paste0(name,".csv"))
check <- function(x,y,tol=1e-10) stopifnot(length(x)==length(y),all(is.finite(x)),all(abs(x-y)<tol))
sc <- "low_heavy_J3_B26"
finite <- subset(basefile(16,"kernels"),scenario==sc)
closure <- subset(basefile(17,"marginal"),scenario==sc)
edges <- subset(basefile(17,"reach_states"),graph_id==paste0(sc,":baseline:2:0.75:2"))
stopifnot(all(c(84,784,2184)%in%edges$start[edges$end==2184]))
early <- function(id,init) subset(closure,base_environment==id & path_id=="early" &
                         state==ifelse(t==1,init,2184))
A <- early("p01:w006",784)
X <- subset(finite,environment=="frozen:late_deep:p01:w012")
Y <- early("p01:w005",84)
reg <- readtab(engine,"expected","regimes.csv")
check(unlist(subset(reg,regime=="r110",select=c(screen,retention,training))),c(.65,.8,1))
ww <- subset(basefile(17,"worlds"),scenario==sc & base_environment%in%c("p01:w005","p01:w006","p01:w012"))
stopifnot(all(ww$train_success==.35),all(ww$pass_scale==.75))
# r110, no duration penalty. H5 hold repeats date four.
bank <- function(df){
  k <- array(NA_real_,dim=c(4,2,2,2))
  stopifnot(nrow(df)==16)
  for(i in 1:16) {
    j <- df[i,]
    k[j$t,1+(j$skill=="H"),1+(j$action=="evidence"),] <- c(.65*j$hire,j$flag)
  }
  stopifnot(all(k>=0),all(k[,,,1]+k[,,,2]<=1))
  k
}
a <- bank(A); x <- bank(X); y <- bank(Y)
# For every policy, 6 min E + min U <= 6 E_x + U_y. Maximize the RHS
# without the distress cap. Carry the probabilities of each public history
# in both worlds. There is only ONE decision at that history. Linearity
# gives the same upper bound for ex-ante lotteries over such policies.
bound <- function(H,ex,uy,wait,basic,bridge,gate) {
  visit <- function(t,cash,z="U",s=1L,ready=FALSE,used=FALSE,px=1,py=1) {
    if(t>H) {
      term <- switch(z,O=.10,X=-.30,1.15*(z=="E")+.18*(s==2)+.06*ready)
      return(6*px*(z=="E")+py*.85^H*term)
    }
    go <- function(dc,reward,p=1,q=p,mode=z,sk=s,rd=ready,spent=used) {
      py*q*.85^(t-1)*reward+max(visit(t+1,cash+dc,mode,sk,rd,spent,px*p,py*q))
    }
    if(z=="E") {
      r <- c(.70,.91)[s]*.8
      return(c(work=go(1,1,r)+go(1,.82,1-r,mode="U")))
    }
    if(z=="O")return(c(outside=go(1,.18)))
    if(z=="X"){
      v <- c(distress=go(0,-.22))
      if(!used)v["recover"] <- go(2,-.15,.45,mode="U",spent=TRUE)+go(0,-.15,.55,spent=TRUE)
      return(v)
    }
    if(cash<min(1,gate,wait,basic))return(c(default=go(0,-.55,mode="X")))
    v <- numeric()
    if(cash>=wait)v["wait"] <- go(-wait,.05)
    if(cash>=gate)v["bridge"] <- go(bridge,.12)
    if(cash>=1)v["stop"] <- go(-1,.08,mode="O")
    if(cash>=1 && !ready)v["build"] <- go(-1,-.08,rd=TRUE)
    if(cash>=2 && s==1)v["train"] <- go(-2,-.15,.35,sk=2L)+go(-2,-.15,.65)
    for(j in 1:2){
      cost <- c(basic,2)[j]
      if(cash<cost || (j==2 && !ready))next
      reward <- c(-.02,-.17)[j]
      p <- ex[min(t,4),s,j,]; q <- uy[min(t,4),s,j,]
      v[c("basic","evidence")[j]] <- go(-cost,reward,p[1],q[1],"E")+
         go(-cost,reward-.45,p[2],q[2])+go(-cost,reward,1-sum(p),1-sum(q))
    }
    v
  }
  visit(1,3)
}
stopval <- function(H) .08+sum(.18*.85^(1:(H-1)))+.10*.85^H
grid <- expand.grid(wait=c(.5,1),basic=c(.5,1),bridge=c(.5,1),gate=c(.5,1))
runs <- function(H,k1,k2){
  v <- lapply(1:nrow(grid),function(i) do.call(bound,c(list(H,k1,k2),as.list(grid[i,]))))
  b <- do.call(rbind,v)
  data.frame(grid,root=colnames(b)[max.col(b,ties.method="first")],
             adv=apply(b,1,max)-stopval(H),
             other=apply(b,1,function(w)sort(w,decreasing=TRUE)[2])-stopval(H))
}
u3 <- runs(3,a,a)
u5 <- runs(5,x,y)
print(u3);print(u5)

# Reconstruct the full set of path indices from period-specific reach sets.
# Keep prefix multiplicities. One index addresses the relevant probabilities in that state.
extract <- function(df,keys){
  b <- subset(df,skill=="L" & action=="basic",select=c(keys,"hire"))
  e <- subset(df,skill=="L" & action=="evidence",select=c(keys,"hire","flag"))
  names(b)[ncol(b)] <- "basic"
  v <- merge(b,e,by=keys)
  stopifnot(nrow(v)==nrow(b),!anyDuplicated(v[keys]))
  v
}
ft <- extract(finite,c("environment","t"))
ct <- extract(closure,c("base_environment","path_id","t","graph_id","state","prefix_count"))
layers <- subset(basefile(17,"layers"),scenario==sc)
ct <- merge(ct,layers[c("base_environment","path_id","t","graph_id","activated")])
reach <- subset(basefile(17,"reach_states"),startsWith(graph_id,paste0(sc,":")))
ct$idx <- seq_len(nrow(ct))
ct$id <- paste(ct$base_environment,ct$path_id)
seqs <- matrix(which(ct$t==1),ncol=1)
stopifnot(!anyDuplicated(ct$id[seqs]))
for(i in 2:4){
  now <- subset(ct,t==i,select=c("idx","id","state","graph_id","activated"))
  prev <- subset(ct,t==i-1,select=c("idx","id","state"))
  names(prev) <- c("from","id","start")
  now <- now[c("id","graph_id","state","idx","activated")]
  names(now)[3] <- "end"
  ar <- merge(subset(now,activated),reach,by=c("graph_id","end"))
  hold <- subset(now,!activated)
  hold$start <- hold$end
  link <- merge(prev,rbind(ar,hold[names(ar)]),by=c("id","start"))
  stopifnot(!anyDuplicated(link[c("from","idx")]))
  ext <- merge(data.frame(row=seq_len(nrow(seqs)),from=seqs[,i-1]),link[c("from","idx")],by="from")
  seqs <- cbind(seqs[ext$row,,drop=FALSE],ext$idx)
  check(tabulate(seqs[,i],nbins=nrow(ct))[now$idx],ct$prefix_count[now$idx])
}
ids <- unique(ft$environment)
fi <- sapply(1:4,function(i)match(paste(ids,i),paste(ft$environment,ft$t)))
stopifnot(length(ids)==1080,nrow(seqs)==306108,!anyNA(fi),nrow(reg)==8)
mass <- function(var,t)c(ft[[var]][fi[,t]],ct[[var]][seqs[,t]])
b1 <- mass("basic",1); b2 <- mass("basic",2); b3 <- mass("basic",3)
e3 <- mass("hire",3); e4 <- mass("hire",4)
f3 <- mass("flag",3); f4 <- mass("flag",4)
# Check the actual rules that enter the algebra.
rules <- readtab(engine,"expected","rules.csv")
jrule <- subset(rules,query_id=="d02:o02")
stopifnot(nrow(jrule)==12,all(jrule$action==ifelse(jrule$status=="E","work",
           ifelse(endsWith(jrule$path,"work:separate"),"stop","basic"))))
d3 <- out("rescaled-rules"); d5 <- out("hold/rescaled-rules")
stopifnot(identical(d3$action,c("bridge","build","evidence")),nrow(d5)==10,
          all(d5$action==ifelse(d5$status=="E","work",
             c("bridge","build","evidence","bridge","evidence")[d5$t])),
          all(d5$node_cash[d5$t==5]==4),all(d5$node_cash[d5$t==4]==2))
# Closed-form path evaluations. All viable lower witnesses have distress zero.
# H3 bridge-build-apply leaves b >= 0 after applying. H5 with b=1 pays
# for a second application after either a failed attempt or a separation.
replay <- function(i){
  s <- reg$screen[i]; r <- .70*reg$retention[i]
  h1 <- s*b1; h2 <- s*b2; h3 <- s*b3
  job2 <- h1*r+(1-h1)*h2
  K <- r*job2
  late <- (1-h1)*(1-h2)*h3
  E <- K+late
  J <- 1-(1-h1)*(1-h2)*(1-h3)
  p <- s*e3; q <- s*e4
  u3 <- .12-.85*.08+.85^2*(-.17-.45*f3)+.85^3*(1.15*p+.06)
  E5 <- p*r^2+(1-p*r)*q
  work <- .82+.18*r
  u5 <- .12-.85*.08+.85^2*(-.17-.45*f3)+.85^3*(p*work+(1-p)*.12)+
    .85^4*(p*r*work+(1-p*r)*(-.17-.45*f4))+.85^5*(1.15*E5+.06)
  c(K=min(K),E=min(E),J=min(J),E3=min(p),U3=min(u3),E5=min(E5),U5=min(u5),lastMin=min(late),lastMax=max(late))
}
vv <- t(vapply(1:8,replay,numeric(9)))
rownames(vv) <- reg$regime
cat("\nIndependent floors over 1080 finite + 306108 closure paths per regime\n")
print(vv)
rr <- out("retention-regimes")
for(k in c("K","E","J")){
  z <- subset(rr,query_id=="d02:o02")
  check(vv[z$regime,k],z[[k]])
}
zz <- subset(rr,query_id=="d02:o01")
check(vv[zz$regime,"E3"],zz$E); check(zz$K,rep(0,8))
check(vv[zz$regime,"U3"],zz$U)
stopifnot(nrow(rr)==16,all(rr$worlds==307188))
v <- apply(vv,2,min)
w <- out("retention-witnesses")
check(w$K,c(0,v["K"])); check(w$J,c(v["E3"],v["J"]))
check(w$E,c(v["E3"],v["E"]))
# Show why subtracting two guaranteed endpoints is unsafe.
profile <- function(p){
  r <- .70*.8
  last <- (1-p[1])*(1-p[2])*p[3]; job2 <- p[1]*r+(1-p[1])*p[2]
  c(job2=job2,K=job2*r,new_last=last,E=job2*r+last,J=1-prod(1-p))
}
m <- match("frozen:early:p01:w012",ids)
pf <- profile(.65*c(b1[m],b2[m],b3[m]))
pc <- profile(a[1:3,1,1,1])
print(rbind(frozen=pf,closure=pc))
check(pf[c("K","J")],v[c("K","J")]); check(pc["E"],v["E"])
stopifnot(pf["E"]>v["E"],pc["K"]>v["K"])
cat("Minimum and maximum mass of final-period new hires:",v["lastMin"],max(vv[,"lastMax"]),"\n")
L3 <- out("ledger-results"); L5 <- out("hold/ledger-results")
check(c(L3$E[1],L3$U[1],L5$E[1],L5$U[1]),v[c("E3","U3","E5","U5")])
adv3 <- unname(6*v["E3"]+v["U3"]-stopval(3))
adv5 <- unname(6*v["E5"]+v["U5"]-stopval(5))
check(L3$adv_lower,rep(adv3,2)); check(L5$adv_lower,c(adv5,0))
for(L in list(L3,L5)){
  check(7*L$upper-L$stop,L$adv_upper)
  stopifnot(all(L$worlds==2457504),all(L$D==0),all(L$gap<2e-9))
}
check(u3$adv,rep(adv3,16))
check(u5$adv,ifelse(u5$bridge==1,adv5,0))
stopifnot(all(u3$root=="bridge"),all(u3$adv-u3$other>.0299),
          all(u5$root==ifelse(u5$bridge==1,"bridge","stop")),
          max(u5$other[u5$bridge==.5]) < -.0253)
cat("PASS. All 32 two-world upper bounds meet full-support feasible scores within 1e-10.\n")

# Reclassification. The same endpoints, tested at different thresholds.
gen37 <- function(f) readtab(home,"generated",paste0(f,".csv"))
cl <- gen37("astra-corruption-classification")
d <- evidence(29,"outcomes")
det <- gen37("deterministic-reference")
counts <- function(l,u,cut){
  stopifnot(all(l<=u+1e-12))
  c(positive=sum(l>cut),no_above=sum(u<=cut),open=sum(l<=cut & u>cut))
}
mm <- gen37("scope-margin-sensitivity")
dd <- gen37("scope-det-cost-margin-sensitivity")
stopifnot(nrow(cl)==72,nrow(d)==72,nrow(mm)==8,nrow(dd)==4)
for(i in 1:nrow(mm)){
  z <- cl[cl$cost==mm$cost[i],]
  check(counts(z$lower,z$upper,mm$margin[i]),unlist(mm[i,3:5]))
}
for(i in 1:nrow(dd)){
  check(counts(d$randomization_cost_lower,d$randomization_cost_upper,dd$margin[i]),unlist(dd[i,2:4]))
}
check(as.numeric(tapply(det$lower>1e-6,det$preference_id,sum)),c(31,25))
print(mm); print(dd)
front <- evidence(10,"frontiers")
first <- front[which.min(front$prefix_end),]
stopifnot(nrow(front)==12,sum(front$conditions)==420,first$scenario=="low_heavy_J3_B20",
          first$prefix_end<.0885,!first$prefix_end_included,first$first_failure_kind=="point")
check(first$prefix_end,.088498011,1e-12)
print(first)
# Analytic piecewise-linear toy regrets have extrema at the following knots.
jt <- gen37("scope-joint-vertex-example")
t0 <- c(0,.25,.5,.75,1)
s <- pmin(t0,1-t0)
check(jt$a,t0); check(jt$joint_ideal,pmax(.25,s)); check(jt$regret,pmax(.25,s)-.25)
rt <- gen37("scope-rectangular-regret-example")
for(q in seq(0,1,by=.01)) {
  check(max(pmax(.25,s)-(.25+q*(s-.25))),max(q,1-q)/4)
  check(max(pmax(t0,1-t0)-q*t0-(1-q)*(1-t0)),max(q,1-q))
}
check(rt$regret,pmax(rt$q,1-rt$q))
# Table 26. V and F regret lines cross at this mixture; P is dominated by V.
qF <- 5.13/(5.13+4.77)
check(5.13*(1-qF),4.77*qF)
print(c(weight_F=qF,worst_regret_pp=4.77*qF))

# Repeat the previous referee's tests on M37's retained evidence. Isolate
# variable names. This also supplies the source-selection and paid-tree tests.
local({
csv <- function(...) read.csv(file.path(...),stringsAsFactors=FALSE)
rd <- function(n,file) csv(home,"evidence",paste0("II-M",n),"expected",paste0(file,".csv"))
gen <- function(file) csv(home,"generated",paste0("astra-",file,".csv"))
chk <- function(x,y,tol=1e-10) stopifnot(length(x)==length(y),all(is.finite(x)),all(abs(x-y)<tol))
sc <- "low_heavy_J3_B26"
orig <- subset(rd(11,"origins"),scenario==sc)
envs <- subset(rd(11,"worlds"),scenario==sc)
stopifnot(nrow(orig)==22,nrow(envs)==12,all(as.integer(table(orig$environment))==envs$source_count))
# Independent queue recursion. Indices per type: out, basic, evidence, inaccurate.
# Slots are computed before processing. The recursion returns eight expected screen counts.
stage <- function(n,tech,gap,reg,J,scale) {
  strict <- reg>2
  focus <- reg%%2==0
  enhanced <- rep(c(FALSE,FALSE,TRUE,TRUE),2)
  inaccurate <- rep(1:4==4,2)
  tickets <- rep(c(0,1,2,2),2)
  wt <- tickets*ifelse(enhanced & focus,1.7,1)
  p <- if(strict)c(0,.38,.48,.18,0,.77,.91,.55) else c(0,.58,.67,.70,0,.82,.91,.87)
  f <- if(strict)c(0,.03,.025,.48,0,.025,.02,.38) else c(0,.02,.02,.07,0,.015,.01,.06)
  f <- f+(1-scale)*p/4
  p <- scale*p
  load <- sum(n*if(tech=="equal_intake")(tickets>0) else tickets)
  b <- max(0,floor((26-load)/if(strict && tech!="faster_strict")3 else 2))
  memo <- new.env(parent=emptyenv())
  Q <- function(count,j,left) {
    w <- count*wt
    v <- numeric(8)
    if(j==0 || left==0 || sum(w)==0)return(v)
    key <- paste(c(count,j,left),collapse="/")
    if(!is.null(memo[[key]]))return(memo[[key]])
    for(i in which(w>0)){
      m <- count; m[i] <- m[i]-1
      z <- p[i]*Q(m,j-1,left-1)+(1-p[i])*Q(m,j,left-1)
      z[i] <- z[i]+1
      v <- v+w[i]*z/sum(w)
    }
    memo[[key]] <- v
    v
  }
  S <- Q(n,J,b); H <- p*S; F <- f*S
  r <- rep(c(.70,.91),each=4); r[inaccurate] <- c(.70,.91)-gap*c(.25,.19)
  u <- (H*(1+.85*(r-.18*(1-r)))-.45*F)/pmax(n,1)-rep(c(0,.07,.22,.10),2)
  profit <- rep(c(.15,1.45),each=4)
  firm <- sum(H*(profit+.85*(r*profit-.30*(1-r)))-F*ifelse(inaccurate,.06,.24))-
    .018*load-(if(strict).09 else .045)*sum(S)
  list(h=H/pmax(n,1),f=F/pmax(n,1),u=u,firm=firm)
}
# Rebuild the 3-period application kernels for the two bounding worlds.
# State 784 = 84 + 700 (light-focus), 2184 = 84 + 2100 (strict-focus).
# Profile 84 has four low and three high evidence applicants.
rivals <- c(0,0,4,0,0,0,3,0)
kernel <- function(whichWorld) {
  w <- if(whichWorld=="A")"w006" else "w012"
  tab <- envs[envs$environment==w,]
  chk(as.numeric(tab[8:15]),rivals)
  out <- expand.grid(t=1:3,skill=c("L","H"),action=c("basic","evidence"),stringsAsFactors=FALSE)
  out$hire <- out$flag <- NA_real_
  for(i in seq_len(nrow(out))){
    t <- out$t[i]; a <- 2+(out$skill[i]=="H")*4+(out$action[i]=="evidence")
    n <- rivals; n[a] <- n[a]+1
    z <- stage(n,tab$source_world,tab$source_lambda,if(w=="w006" && t==1)2 else 4,
               if(t==1)3 else 2,.75)
    out$hire[i] <- z$h[a]; out$flag[i] <- z$f[a]
  }
  out
}
A <- kernel("A"); B <- kernel("B")
wA <- "r110|closure:early:p01:w006:784.2184.2184.2184"
wB <- "r110|frozen:early:p01:w012"
if(dir.exists(engine)){
  base <- function(n,f) csv(engine,"baseline",paste0("m",n),"expected",paste0(f,".csv"))
  k <- subset(base(17,"marginal"),scenario==sc & base_environment=="p01:w006" &
              path_id=="early" & t<=3 & state==ifelse(t==1,784,2184))
  w <- subset(base(16,"kernels"),scenario==sc & environment=="frozen:early:p01:w012" & t<=3)
  reach <- subset(base(17,"reach_states"),graph_id==paste0(sc,":baseline:2:0.75:2"))
  stopifnot(all(c(784,2184)%in%reach$start[reach$end==2184]))
  compare <- function(u,v){
    x <- merge(u,v,by=c("t","skill","action"))
    stopifnot(nrow(x)==12)
    chk(x$hire.x,x$hire.y); chk(x$flag.x,x$flag.y)
  }
  compare(A,k); compare(B,w)
  du <- csv(engine,"expected","dual.csv")
  for(q in c("d02:o01","d02:o02")){
    r <- subset(du,query_id==q & multiplier!=0 & row!="sum")
    stopifnot(nrow(r)==2,all(endsWith(r$row,if(q=="d02:o01")wA else wB)))
    chk(sort(r$multiplier),c(1,6)/7)
  }
  cat("Checked membership, reachability, 24 independent kernel rows and both M27 dual supports.\n")
}
# Relax the distress cap and let the planner know one admissible world.
# For nonnegative weights the resulting action values upper-bound every
# robust continuation starting that way, including randomized ones.
# At H=3 and cash=3 forced default can occur only in the final period.
dp <- function(K,weights){
  evaluate <- function(t,cash,skill="L",ready=0,mode="U",first=0,slots=0){
    if(t==4){
      term <- switch(mode, O=.10,X=-.30,1.15*(mode=="E")+.18*(skill=="H")+.06*ready)
      return(sum(weights*c(mode=="E",first>0,slots/3,if(first>0)(4-first)/3 else 0,.85^3*term)))
    }
    go <- function(dc,rew,s=skill,r=ready,m=mode){
      .85^(t-1)*weights[5]*rew+max(evaluate(t+1,cash+dc,s,r,m,
           if(first==0 && m=="E")t else first,slots+(m=="E")))
    }
    if(mode=="E"){
      pr <- .8*if(skill=="L").70 else .91
      return(c(work=pr*go(1,1)+(1-pr)*go(1,.82,m="U")))
    }
    if(mode=="O")return(c(outside=go(1,.18)))
    stopifnot(mode=="U")
    if(cash==0){stopifnot(t==3);return(c(default=go(0,-.55,m="X")))}
    choices <- c(wait=go(-1,.05),bridge=go(1,.12),stop=go(-1,.08,m="O"))
    if(!ready)choices["build"] <- go(-1,-.08,r=1)
    if(cash>=2 && skill=="L")choices["train"] <- .35*go(-2,-.15,s="H")+.65*go(-2,-.15)
    for(ac in c("basic","evidence")){
      if(ac=="evidence" && (!ready || cash<2)) next
      j <- which(K$t==t & K$skill==skill & K$action==ac)
      stopifnot(length(j)==1)
      h <- .65*K$hire[j]; f <- K$flag[j]
      cost <- if(ac=="basic")1 else 2; u <- if(ac=="basic")-.02 else -.17
      choices[ac] <- h*go(-cost,u,m="E")+f*go(-cost,u-.45)+(1-h-f)*go(-cost,u)
    }
    choices
  }
  evaluate
}
E <- dp(A,c(6,0,0,0,1)/7)
J <- dp(B,c(0,6,0,0,1)/7)
M <- dp(B,c(1.5,1.5,1.5,1.5,1)/7)
upper <- rbind(deadline=E(1,3),ever=J(1,3),joint_balanced=M(1,3))
cat("\nIndependent fixed-world upper bounds by first action, d02\n");print(upper)
obs <- rd(27,"queries")
joint <- csv(home,"new-results","objective-comparison.csv")
lower <- c(obs$lower[match(c("d02:o01","d02:o02"),obs$query_id)],joint$own_lower[2])
chk(apply(upper,1,max),lower)
gap <- lower-apply(upper,1,function(x)sort(x,decreasing=TRUE)[2])
print(cbind(lower,gap))
stopifnot(all(c("bridge","basic","basic")==colnames(upper)[max.col(upper)]))
print(list(after_bridge=E(2,4),after_bridge_build=E(3,3,ready=1)))
stopifnot(all(gap>1e-6))


stopifnot(which.max(E(2,4))==match("build",names(E(2,4))),names(which.max(E(3,3,ready=1)))=="evidence")
# Strict continuation gaps conditional on each distinct public state reached.
branch <- list(E2=E(2,4),E3=E(3,3,ready=1),J2=J(2,2),J3=J(3,1),J3separated=J(3,3,first=1,slots=1))
print(sapply(branch,function(v)names(which.max(v))))
print(sapply(branch,function(v)-diff(sort(v,decreasing=TRUE)[1:2])))
stopifnot(identical(unname(sapply(branch,function(v)names(which.max(v)))),
                  c("build","evidence","basic","basic","stop")))
# Compare the two distinct M27/M35 criteria at the level of saved rules.
z <- rd(27,"rules")
h <- csv(home,"new-results","joint-witness-rules.csv")
select <- function(x) x[order(x$path),c("path","action")]
stopifnot(all(as.matrix(select(subset(z,query_id=="d02:o02")))==as.matrix(select(h))))
print(subset(rd(27,"support"),query_id=="d02:o09"))
cat("The joint balanced rule agrees with the ever-entry rule on all displayed histories.\n")

# Reconstruct the one-step worker-first and firm-first updates, prior to
# tagged-worker stress, keeping the otherwise hidden origin parameters.
regs <- c("light_neutral","light_focus","strict_neutral","strict_focus")
step <- function(o,J,scale,order){
  n <- as.numeric(envs[envs$environment==o$environment,8:15])
  r <- match(o$regime,regs)
  gain <- function(n,r)stage(n,o$world,o$lambda,r,J,scale)
  response <- function(x){
    if(max(x)<=1e-8)return(0L)
    which(x>1e-8 & x>=max(x)-1e-8)[1]
  }
  for(actor in order){
    if(actor=="W"){
      u <- gain(n,r)$u; v <- numeric(); ns <- list()
      for(i in which(n>0))for(j in (seq_len(4)+4*(i>4)))if(j!=i){
        m <- n; m[i] <- m[i]-1; m[j] <- m[j]+1
        ns[[length(ns)+1]] <- m
        v <- c(v,gain(m,r)$u[j]-u[i])
      }
      k <- response(v); if(k>0)n <- ns[[k]]
    }else{
      p <- vapply(1:4,function(a)gain(n,a)$firm,0.)
      k <- response(p-p[r]); if(k>0)r <- k
    }
  }
  add <- n; add[2] <- add[2]+1
  kr <- gain(add,r)
  data.frame(source=o$environment,tech=o$world,ell=o$lambda,J,scale,order=paste0(order,collapse=""),
             n=paste(n,collapse=""),regime=regs[r],h=kr$h[2],f=kr$f[2])
}
dup <- orig$environment %in% names(which(table(orig$environment)>1))
cases <- list()
for(i in which(dup))for(j in c(2,1))for(s in c(.75,1))for(act in list(c("W","F"),c("F","W"))){
  cases[[length(cases)+1]] <- step(orig[i,],j,s,act)
}
res <- do.call(rbind,cases)
keep <- with(res,tech==envs$source_world[match(source,envs$environment)] &
                 ell==envs$source_lambda[match(source,envs$environment)])
byvars <- c("source","J","scale","order")
test <- merge(res[!keep,],res[keep,],by=byvars,suffixes=c("_alt","_saved"))
different <- with(test,abs(h_alt-h_saved)>1e-10 | abs(f_alt-f_saved)>1e-10)
cat("\nOrigin diagnostic. J3 bank has 22 origin rows, 12 representatives, six groups with multiple origins.\n")
cat("Different low-basic kernels among the",nrow(test),"one-step paired checks:",sum(different),"\n")
print(head(test[different,],8))
if(dir.exists(engine)){
  recorded <- subset(base(16,"kernels"),scenario==sc & skill=="L" & action=="basic")
  worlds <- subset(base(16,"worlds"),scenario==sc & train_success==.35)
  retained <- res[keep,]
  for(i in seq_len(nrow(retained))){
    a <- retained[i,]; policy <- if(a$order=="WF")"worker_first" else "firm_first"
    path <- if(a$J==2)"early" else "late_deep"
    whichID <- with(worlds,environment[feedback_id==policy & source_environment==a$source &
                                     path_id==path & pass_scale==a$scale])
    stopifnot(length(whichID)==1)
    target <- recorded[recorded$environment==whichID & recorded$t==(if(a$J==2)2 else 4),]
    chk(c(target$hire,target$flag),c(a$h,a$f))
  }
  cat("Retained cases match all",nrow(retained),"corresponding M16 kernels.\n")
}


stopifnot(nrow(test)==80,sum(different)==4)
if(dir.exists(engine)){
  all4 <- function(x)subset(x,scenario==sc & t==4 & skill=="L" & action=="basic",select=c(hire,flag))
  union4 <- rbind(all4(base(16,"kernels")),all4(base(17,"marginal")))
  unique_pairs <- unique(test[different,c("h_alt","f_alt")])
  unique_pairs$matches <- apply(unique_pairs,1,function(y)sum(
      abs(union4$hire-y[1])<1e-10 & abs(union4$flag-y[2])<1e-10))
  cat("Paired hire and flag matches in all declared fourth-period baseline kernels, before tagged stress:\n")
  print(unique_pairs)
  # A last-period match alone does not establish a persistent-world match.
  slice <- function(x)subset(x,scenario==sc & skill=="L" & action=="basic" & t%in%c(1,4))
  endpoints <- function(z,keys){
    x <- slice(z)
    merge(x[x$t==1,c(keys,"hire","flag")],x[x$t==4,c(keys,"hire","flag")],
          by=keys,suffixes=c("1","4"))[c("hire1","flag1","hire4","flag4")]
  }
  ep <- rbind(endpoints(base(16,"kernels"),"environment"),
              endpoints(base(17,"marginal"),c("base_environment","path_id")))
  for(ii in which(different)){
    ex <- test[ii,]
    n <- c(0,1,0,4,0,0,0,3)
    rg <- if(ex$source=="w001")1 else 2
    first <- stage(n,ex$tech_alt,0,rg,3,1)
    first0 <- stage(n,ex$tech_saved,0,rg,3,1)
    chk(c(first$h[2],first$f[2]),c(first0$h[2],first0$f[2]))
    matched <- function(h,f)sum(with(ep,abs(hire1-first$h[2])<1e-10 &
       abs(flag1-first$f[2])<1e-10 & abs(hire4-h)<1e-10 & abs(flag4-f)<1e-10))
    stopifnot(matched(ex$h_saved,ex$f_saved)>0,matched(ex$h_alt,ex$f_alt)==0)
    cat(ex$source,ex$order,"initial hire",first$h[2],"and flag",first$f[2],
        "alternate first/fourth joint matches",matched(ex$h_alt,ex$f_alt),"\n")
  }
}

cat("\nRecomputing the reported mixture games\n")
K <- c("E","J","C","T","U"); W <- paste0("weight_",K)
hull <- gen("hull"); hm <- gen("hull-mixtures"); ha <- gen("hull-adversary")
root <- rd(28,"queries"); dual <- rd(28,"dual")
for(i in seq_len(nrow(hull))){
  a <- hull[i,]; filterrow <- function(d)d[d$context==a$context & d$set==a$set,]
  m <- filterrow(hm); adv <- filterrow(ha)
  ca <- obs[match(m$policy,obs$query_id),]
  v <- obs[match(paste(a$context,adv$vertex,sep=":"),obs$query_id),]
  stopifnot(all(m$mass>=0),all(adv$mass>=0),sum(m$mass*ca$D)<=.10000001)
  chk(c(sum(m$mass),sum(adv$mass)),c(1,1))
  cost <- outer(v$upper,rep(1,nrow(ca)))-as.matrix(v[W])%*%t(as.matrix(ca[K]))
  upper <- max(cost%*%m$mass); lower <- min(adv$mass%*%cost)
  chk(upper,a$hull_upper); chk(lower,a$hull_game_lower)
  stopifnot(upper-lower<1e-8)
  low_cost <- cost-(v$upper-v$lower)
  sL <- min(apply(low_cost,2,max)); sU <- min(apply(cost,2,max))
  r <- root$lower[root$query_id==paste(a$context,a$set,sep=":")]
  chk(max(0,sL-upper)/(sU-r),a$fraction_lower)
}
print(by(hull$fraction_lower,hull$set,summary))
cat("Minimum, median, maximum and counts at the 50 percent recovered-share threshold\n")
print(t(sapply(split(hull$fraction_lower,hull$set),function(x)c(min(x),median(x),max(x),sum(x>.5)))))

# Test the common-distribution proof and a cost-aware extension.
# Each row represents a preference, each column a complete transcript.
tree <- function(code,Z){
  if(code=="STOP")return(matrix(TRUE,nrow(Z),1,dimnames=list(NULL,"")))
  q <- as.integer(strsplit(code,"",fixed=TRUE)[[1]])
  ans <- list()
  for(b in 1:2){
    nm <- c("Y","N")[b]; alive <- Z[,q[1]]*c(1,-1)[b]>=0
    j <- q[b+1]
    if(!j)ans[[nm]] <- alive else {
      ans[[paste0(nm,"Y")]] <- alive & Z[,j]>=0
      ans[[paste0(nm,"N")]] <- alive & Z[,j]<=0
    }
  }
  do.call(cbind,ans)
}
menu <- function(n){
  unlist(c(list("STOP"),lapply(seq_len(n),function(i){
    choices <- setdiff(0:n,i)
    as.vector(outer(choices,choices,function(a,b)paste0(i,a,b)))
  })),use.names=FALSE)
}
sgn <- function(x)cbind(sign(x[,1]-x[,2]),sign(x[,3]-x[,4]),sign(28-14*x[,5]))
vertices <- rbind(cbind(24*diag(4),4),cbind(28*diag(4),0))
allrows <- gen("cover-trees")
candidates <- list()
for(i in seq_len(nrow(root))){
  r <- root[i,]
  d <- dual[dual$run_id==r$lower_run,]
  p <- d$multiplier[match(sprintf("pref:o%02d",seq_len(r$vertices)),d$row)]
  stopifnot(all(p>=0)); chk(sum(p),1,1e-12)
  chk(sum(d$multiplier*d$rhs),5-r$lower)
  # Weighted lower bound from M28 (shift 5). Allow an extra 1e-8 haircut.
  L <- (5*sum(p)-sum(d$multiplier*d$rhs))/sum(p)-1e-8
  p <- p/sum(p)
  for(code in menu(if(r$vertices==4)2 else 3)){
    ok <- tree(code,sgn(vertices[seq_along(p),]))
    fee <- .001*nchar(colnames(ok))
    first <- apply(ok,1,function(z)max(fee[z]))
    best <- -Inf; hit <- FALSE; hit3 <- FALSE
    for(j in seq_along(fee))for(k in j:length(fee)){
      missing <- !(ok[,j] | ok[,k])
      if(!any(missing & p>0))hit <- TRUE
      if(any(colSums(ok[missing & p>0,,drop=FALSE])==sum(missing & p>0)))hit3 <- TRUE
      # For covered v, (Sj+Sk)/2 <= V - (cj+ck)/2.
      # For uncovered v, <= 2V - (cj+ck)/2 - max truthful cost.
      lo <- (L+mean(fee[c(j,k)])+sum(p[missing]*first[missing]))/(1+sum(p[missing]))
      best <- max(best,lo)
    }
    candidates[[length(candidates)+1]] <- data.frame(context=r$context_id,set=r$preference_id,
          tree=code,covered=hit,three=hit3,paid_lower=best,root_upper=r$upper)
  }
}
trees <- do.call(rbind,candidates)
stopifnot(nrow(trees)==1332,nrow(merge(trees,allrows,by=c("context","set","tree","covered")))==1332)
summary1 <- do.call(rbind,lapply(split(trees,paste(trees$context,trees$set,sep=":")),function(x){
  active <- x$tree!="STOP"
  data.frame(context=x$context[1],set=x$set[1],two=all(x$covered),three=all(x$three),
     cheapest_tree_bound=min(x$paid_lower[active]),root_upper=x$root_upper[1],
     net_upper=max(0,x$root_upper[1]-min(x$paid_lower[active])))
}))
p2 <- subset(summary1,set=="p02")
print(with(summary1,table(set,two,three)))
print(subset(p2,!two))
cat("P2 counts excluding gains above margin by two-leaf coverage, paid weighted bound, three-leaf coverage at 2/3:\n")
print(c(sum(p2$two),sum(p2$net_upper<=1e-6),sum(p2$three)))
stopifnot(setequal(p2$context[!p2$two & p2$net_upper<=1e-6],c("d10","d13","d16","d31")),
          identical(p2$context[!p2$three],"d32"))
print(subset(trees,!three))
stopifnot(sum(!trees$three)==1,all(trees$tree[!trees$three]=="312"))
print(subset(p2,net_upper<=1e-6 & !two))

# Independent arithmetic for nine submitted feasible lotteries. All source
# guarantees are inherited, including the M29/M30 guarantees.
named <- gen("named-plan")
reports <- gen("corruption-witnesses"); records <- gen("corruption-rows")
pool <- list(obs,root,rd(29,"outcomes"),rd(30,"posteriors"))
bank <- do.call(rbind,lapply(1:4,function(i){
  e <- pool[[i]]
  data.frame(policy=paste0("M",26+i,":",e$query_id),e[c(K,"D")])
}))
stopifnot(!anyDuplicated(bank$policy),all(named$policy%in%bank$policy))
anc <- subset(rd(33,"anchors"),source=="INHERITED")
grid <- do.call(rbind,lapply(12:14,function(w)cbind(w*rbind(2*diag(4),c(1,1,0,0),c(0,0,1,1)),28-2*w)))
audit <- list()
for(ctx in unique(named$context)){
  a <- anc[anc$context_id==ctx,]; Z <- round(as.matrix(a[W])*28)
  key <- function(z)apply(z,1,paste,collapse=",")
  chk(as.numeric(as.matrix(a[W])*28),as.numeric(Z))
  stopifnot(nrow(a)==18,setequal(key(Z),key(grid)))
  x <- named[named$context==ctx,]
  stopifnot(all(x$mass_units==round(x$mass_units)),all(x$mass_units>0),all(startsWith(x$policy,paste0(substr(x$policy,1,4),ctx,":"))))
  cover <- tree(as.character(unique(x$tree)),sgn(Z)); paths <- colnames(cover)
  g <- sapply(paths,function(b){
    m <- x[x$path==b,]; stopifnot(sum(m$mass_units)==1e8)
    colSums(as.matrix(bank[match(m$policy,bank$policy),c(K,"D")])*m$mass_units/1e8)
  })
  stopifnot(all(g["D",]==0))
  regret <- outer(a$upper,rep(1,4))-Z%*%g[K,]/28
  vals <- list()
  for(j in seq_along(paths))for(k in seq_along(paths)){
    yes <- cover[,j]
    vals[[length(vals)+1]] <- data.frame(context=ctx,vertex=a$objective_id[yes],truth=paths[j],
                       corrupt=paths[k],computed=(regret[yes,j]+regret[yes,k])/2)
  }
  rows <- do.call(rbind,vals)
  d <- merge(rows,records,by=c("context","vertex","truth","corrupt"))
  stopifnot(nrow(d)==160);chk(d$risk,d$computed)
  L <- root$lower[root$query_id==paste0(ctx,":p02")]
  gain <- L-max(d$computed)
  chk(gain,reports$gain_lower[reports$context==ctx]);stopifnot(gain>1e-6)
  audit[[ctx]] <- gain
}
print(unlist(audit))
stopifnot(length(audit)==9,nrow(records)==1440,sum(p2$two)==24,
          !any(p2$context[p2$two]%in%names(audit)))
cat("Free questions, open:",setdiff(p2$context[!p2$two],names(audit)),"\n")
cat("Numerical conclusions are conditional on the stated upstream certificates.\n")


# Add the four *specific* alternate late-deep histories as a sensitivity check.
# This is not a reconstruction of every missing origin or SCC trajectory.
# Include matched retained controls and compare each witness to its published
# coordinate floors and distress ceiling. Use the actual mixtures.
ex <- test[different,]
worlds <- expand.grid(variant=1:nrow(ex),alt=c(FALSE,TRUE),train=c(.35,.65,.90),
                      hs=c(1,.65),ret=c(1,.80),ts=c(1,.60))
reg <- c("light_neutral","light_focus","strict_neutral","strict_focus")
applykernel <- function(i,alt,t,action,skill){
  a <- 2+(skill=="H")*4+(action=="evidence")
  tech <- if(alt)"faster_strict" else "baseline"
  if(t==1){
    n <- c(0,0,0,4,0,0,0,3); rg <- if(ex$source[i]=="w001")1 else 2
  }else{
    n <- as.numeric(strsplit(if(alt)ex$n_alt[i] else ex$n_saved[i],"")[[1]])
    rg <- match(if(alt)ex$regime_alt[i] else ex$regime_saved[i],reg)
  }
  n[a] <- n[a]+1; b <- stage(n,tech,0,rg,if(t==1)3 else 1,1)
  c(b$h[a],b$f[a])
}
kern <- list()
for(ac in c("basic","evidence"))for(s in c("L","H"))for(t in c(1,4)){
  x <- sapply(1:8,function(i)applykernel(1+(i-1)%%4,i>4,t,ac,s))
  kern[[paste(ac,s,t)]] <- x[,worlds$variant+4*worlds$alt]
}
weighted <- function(rule,H,rho,tail){
  N <- nrow(worlds)
  scores <- matrix(0,N,7,dimnames=list(NULL,c(K,"D","mass")))
  recurse <- function(path,t,prob,reward,mode,high,ready,distress,first,slots,spell){
    if(t>H){
      term <- switch(mode,O=.10,X=-.30,1.15*(mode=="E")+.18*high+.06*ready)
      scores <<- scores+prob*matrix(rep(c(mode=="E",first>0,slots/H,
        if(first>0)(H+1-first)/H else 0,reward+.85^H*term,distress,1),each=N),N)
      return(invisible(NULL))
    }
    ac <- rule[[path]]
    go <- function(label,r,p=1,m=mode,h=high,b=ready){
      recurse(paste0(path,"/",ac,":",label),t+1,prob*p,reward+.85^(t-1)*r,m,h,b,
              distress||m=="X",if(m=="E" && first==0)t else first,
              slots+(m=="E"),if(m=="E")0 else spell+1)
    }
    if(ac%in%c("basic","evidence")){
      k <- kern[[paste(ac,if(high)"H" else "L",if(t<4 || (t==5 && tail=="first"))1 else 4)]]
      h <- k[1,]*worlds$hs*rho^spell; f <- k[2,]
      u <- if(ac=="basic")-.02 else -.17
      go("hire",u,h,"E"); go("flag",u-.45,f); go("reject",u,1-h-f)
    }else if(ac=="work"){
      p <- worlds$ret*(if(high).91 else .70)
      go("stay",1,p);go("separate",.82,1-p,"U")
    }else if(ac=="train"){
      p <- worlds$train*worlds$ts
      go("success",-.15,p,h=TRUE); go("fail",-.15,1-p)
    }else if(ac=="recover"){
      go("grant",-.15,.45,"U");go("fail",-.15,.55)
    }else switch(ac,wait=go("wait",.05),bridge=go("bridge",.12),
       stop=go("exit",.08,m="O"),build=go("ready",-.08,b=TRUE),
       outside=go("outside",.18),default=go("distress",-.55,m="X"),
       distress=go("distress",-.22),stop("unknown action"))
  }
  recurse("root",1,rep(1,N),0,"U",FALSE,FALSE,FALSE,0,0,0)
  chk(scores[,"mass"],rep(1,N))
  scores
}
design <- rd(27,"design")
against <- function(n){
  q <- rd(n,"queries"); support <- rd(n,"support"); rules <- rd(n,"rules")
  group <- split(rules,paste(rules$run_id,rules$column))
  do.call(rbind,lapply(seq_len(nrow(q)),function(i){
    s <- q[i,]
    d <- design[design$context_id==s$context_id,]
    m <- support[support$run_id==s$witness_run,]
    chk(sum(m$lambda),1,1e-8)
    y <- 0
    for(j in seq_len(nrow(m))){
      b <- group[[paste(m$run_id[j],m$column[j])]]
      policy <- setNames(b$action,b$path)
      y <- y+weighted(policy,d$H,d$rho,d$tail)*m$lambda[j]/sum(m$lambda)
    }
    active <- d$support=="joint" | (worlds$hs==1 & worlds$ts==1 & worlds$ret==1)
    dlt <- sweep(y[,c(K,"D")],2,as.numeric(s[c(K,"D")]),"-")
    dlt[,"D"] <- -dlt[,"D"]
    kept <- dlt[active & !worlds$alt,,drop=FALSE]
    alt <- dlt[active & worlds$alt,,drop=FALSE]
    stopifnot(min(kept)>-1e-8)
    data.frame(query=s$query_id,altRows=nrow(alt),control=min(kept),floor_delta=min(alt[,K]),
               risk_delta=-min(alt[,"D"]),D=max(y[active & worlds$alt,"D"]))
  }))
}
cat("\nAdditional late-deep finite-path sensitivity, original mixtures kept fixed\n")
check <- rbind(against(27),against(28))
print(c(queries=nrow(check),additional_rows=sum(check$altRows),min_control=min(check$control),
        worst_floor_change=min(check$floor_delta),worst_risk_increase=max(check$risk_delta),
        Dmax=max(check$D)))
print(subset(check,floor_delta< -1e-8 | risk_delta>1e-8))
cat("End of supplementary stress checks. Only the four displayed extra paths were tested.\n")
stopifnot(nrow(check)==396,sum(check$altRows)==32472,min(check$floor_delta)>-1e-8,
          max(check$risk_delta)<1e-8,max(check$D)<.1+1e-8)
costwidth <- max(subset(root,preference_id=="p02" & context_id%in%p2$context[p2$two])$gap)
print(c(maximum_covered_width=costwidth))
stopifnot(costwidth<5.98e-8, sum(p2$net_upper<=1e-6)==28,
          sum(table(orig$environment)>1)==6)
})
cat("PASS. M37 referee diagnostics. See report for scope and numerical qualifications.\n")

