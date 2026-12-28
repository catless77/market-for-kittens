#!/usr/bin/env Rscript
# Independent report-level checks and reviewer diagnostics. Base R only.
# Run: Rscript II-M34-referee-checks.R path/to/paper-II/II-M34 [path/to/II-M28]
# The first argument can also be the root of the unpacked M34 ZIP.
# If the second directory is supplied, check the exact preference support
# extracted below and inspect selected M28 rules. First run make verify in
# that directory to validate the upstream dual and full-world calculations.
# No source files are modified. No upstream solver is called by this script.
options(warn=2, digits=9, width=140)
args <- commandArgs(TRUE)
root <- if(length(args)) args[1] else "."
if(dir.exists(file.path(root,"paper-II","II-M34"))) root <- file.path(root,"paper-II","II-M34")
stopifnot(dir.exists(file.path(root,"evidence")))
rd <- function(m,n) read.csv(file.path(root,"evidence",sprintf("II-M%02d",m),"expected",paste0(n,".csv")),stringsAsFactors=FALSE)
closeTo <- function(x,y,tol=1e-9) stopifnot(length(x)==length(y),all(is.finite(x)),all(abs(x-y)<=tol))
key <- function(x,keys) do.call(paste,c(x[keys],sep=":"))
ids <- sprintf("d%02d",1:36)
pair <- c("context_id","preference_id")
vec <- c("E","J","C","T","U")
cat("\n1. Static choice and background\n")
p <- rd(1,"funnel")
closeTo(p$sustained,p$opportunity*(1-p$rejection_cond)*p$retention_cond)
u <- rd(1,"utility")
for(criterion in unique(u$objective)){
  z <- subset(u,objective==criterion)
  V <- xtabs(utility~world+strategy,z)
  loss <- -sweep(V,1,apply(V,1,max))
  stopifnot(all(V[,"V"]>V[,"P"]))
  f <- loss[1,"V"]/sum(loss[cbind(1:2,match(c("V","F"),colnames(V)))])
  cat(criterion,"maximin",colnames(V)[which.max(apply(V,2,min))],
      "pure minimax",colnames(V)[which.min(apply(loss,2,max))],
      "hypothetical mixed regret",max((1-f)*loss[,"V"]+f*loss[,"F"]),"\n")
}
s <- subset(rd(10,"samples"),scope=="all")
fields <- c("truthful_only","coexist","inaccurate_only","no_pure")
stopifnot(nrow(s)==1680,!anyDuplicated(s[c("scenario","world","lambda","cost")]),
          all(rowSums(s[fields])==1),min(rd(10,"frontiers")$prefix_end)==.088498011)
print(aggregate(s[fields],list(cost=s$cost),sum))
orig <- subset(s,cost==.22 & world%in%c("baseline","equal_intake","faster_strict") & lambda%in%0:2)
anchors <- subset(orig,scenario%in%c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26"))
stopifnot(nrow(orig)==108,sum(orig$no_pure)==13,nrow(anchors)==27,sum(anchors$no_pure)==0)
cat("Initial pure exclusions",sum(orig$no_pure),"at the selected anchor markets",sum(anchors$no_pure),"\n")
cat("\n2. Market design, stress and feasibility\n")
e <- subset(rd(22,"endpoints"),J=="J3"&axis%in%c("base","path_support","bridge","training")&cash%in%c(2,6))
print(e[c("axis","path_set","cash","train_tokens","bridge_net","max_E_lower","max_E_upper")],row.names=FALSE)
l <- rd(25,"liquidity_summary")
n <- subset(l,support=="nominal")
j <- subset(l,support=="joint")
stopifnot(identical(n$cash,j$cash),all(l$flex_E_lower<=l$flex_E_upper))
print(data.frame(cash=n$cash,nominal=100*n$flex_E_lower,joint=100*j$flex_E_lower,
                 pp_loss=100*(n$flex_E_lower-j$flex_E_lower),relative_loss=1-j$flex_E_lower/n$flex_E_lower))
tfr <- subset(rd(23,"transfer"),lambda==Inf&cash==2&policy=="nominal")
stopifnot(nrow(tfr)==8,max(tfr$D)>.1)
cat("Max transferred D",max(tfr$D),"\n")
mix <- subset(rd(25,"best_pure"),cash==3&support=="nominal"&lambda==3)
closeTo(mix$flex_lower-mix$pure_upper,mix$mixing_gap_lower)
print(mix)
cat("\n3. Reconstruct the 324 scalar scores, feasibility and participation thresholds\n")
o <- rd(27,"outcomes")
stopifnot(nrow(o)==324,!anyDuplicated(o$query_id),all(table(o$context_id)==9),all(o$D<=.1+1e-8),
          all(o$E<=o$J+1e-10),all(o$C<=o$T+1e-10),all(o$T<=o$J+1e-10),all(o$E<=o$C*o$H+1e-10),
          all(o$lower<=o$upper+1e-10),all(o$upper-o$lower<2e-7))
G <- as.matrix(o[vec])
W <- t(vapply(seq_len(nrow(o)),function(i){
  w <- if(is.finite(o$lambda[i])) 6/7 else 1
  c(if(o$objective[i]=="balanced") rep(w/4,4) else w*(vec[1:4]==o$objective[i]),1-w)
},numeric(5)))
closeTo(rowSums(G*W),o$lower)
S <- .08+.18*.85*(1-.85^(o$H-1))/.15+.1*.85^o$H
closeTo(S,o$stop_value)
fi <- o$lambda==6
closeTo((7*o$lower-S)[fi],o$advantage_lower[fi])
closeTo((7*o$upper-S)[fi],o$advantage_upper[fi])
cat("Zero distress at lambda 6",sum(o$D[fi]==0),"of",sum(fi),
    " / career only",sum(o$D[!fi]==0),"of",sum(!fi),"\n")
panels <- unique(o$panel)
cuts <- function(obj,d){
  vapply(panels,function(p){
    a <- subset(o,panel==p&objective==obj&lambda==6&support=="joint")
    hit <- a$cash[a$advantage_lower>d]
    possible <- a$cash[a$advantage_upper>d]
    stopifnot(identical(hit,possible))
    if(length(hit))min(hit) else NA_real_
  },0.0)
}
tol <- c(.000001,.0005,.00075,.0009,.001,.01,.05)
cc <- sapply(tol,function(d)cuts("E",d))
colnames(cc) <- format(tol,scientific=FALSE)
print(cc)
stopifnot(identical(as.numeric(cc[,5]),c(2,4,6,2,NA_real_,2)))
print(sapply(c(vec[1:4],"balanced"),cuts,d=.001))
print(subset(o,panel=="hold5"&lambda==6&support=="joint"&objective=="E",select=c(cash,E,U,advantage_lower,advantage_upper,witness_root)))
print(subset(o,context_id=="d02"&lambda==6,select=c(objective,E,J,C,T,U,L,witness_root)))
dc <- subset(rd(27,"contrasts"),grepl("^duration",contrast))
stopifnot(nrow(dc)==108,sum(dc$upper< -1e-6)==94,sum(dc$upper< -1e-6&is.infinite(dc$lambda))==48)
cat("\n4. Minimax regret, deterministic restriction and a stronger saved-policy comparator\n")
a <- rd(28,"outcomes")
b <- rd(29,"outcomes")
b <- b[match(key(a,pair),key(b,pair)),]
stopifnot(nrow(a)==72,!anyDuplicated(a[pair]),all(b$det_lower<=b$det_upper+1e-9),all(b$D==0),
          all(a$D==0),all(a$upper-a$lower<=2e-7),all(a$upper>=a$lower-1e-10))
closeTo(a$lower,b$mixed_lower)
closeTo(a$upper,b$mixed_upper)
closeTo(b$randomization_cost_lower,pmax(0,b$det_lower-a$upper))
closeTo(b$randomization_cost_upper,pmax(0,b$det_upper-a$lower))
stopifnot(all(b$randomization_cost_lower>1e-6))
cat("Deterministic closures",sum(b$status=="CLOSED_NUMERIC"),"max width",max(b$det_gap),
    "minimum cost lower",min(b$randomization_cost_lower),"\n")
cat("Initial mixtures",sum(grepl("|",a$witness_root,fixed=TRUE)),"\n")
# Solve a small zero-sum game by primal simplex on a positive shifted
# matrix. Both strategies are normalized and verified by a saddle gap.
# Reported upper bounds only require feasible primal mixtures.
game <- function(L){
  B <- L+1
  stopifnot(min(B)>0)
  nr <- nrow(B); nc <- ncol(B)
  A <- cbind(B,diag(nr))
  y <- c(rep(1,nc),rep(0,nr))
  bas <- nc+seq_len(nr)
  for(it in 1:1000){
    inv <- solve(A[,bas,drop=FALSE])
    x <- rowSums(inv)
    dual <- drop(y[bas]%*%inv)
    rc <- y-drop(dual%*%A)
    enter <- which(rc>1e-10)
    if(!length(enter))break
    j <- enter[1]
    d <- drop(inv%*%A[,j])
    ii <- which(d>1e-10)
    stopifnot(length(ii)>0,min(x)> -1e-7)
    rat <- pmax(0,x[ii])/d[ii]
    cand <- ii[rat<=min(rat)+1e-12]
    bas[cand[which.min(bas[cand])]] <- j
  }
  stopifnot(it<1000)
  p <- numeric(ncol(A)); p[bas] <- x
  p <- pmax(p[seq_len(nc)],0); p <- p/sum(p)
  z <- pmax(dual,0); z <- z/sum(z)
  ub <- max(L%*%p); lb <- min(z%*%L)
  stopifnot(abs(ub-lb)<1e-8)
  list(p=p,ub=ub,lb=lb)
}
loss <- function(i,policies,side="upper"){
  rows <- which(o$context_id==a$context_id[i]&o$objective_id%in%sprintf("o%02d",seq_len(if(a$preference_id[i]=="p01")4 else 8)))
  sweep(-W[rows,,drop=FALSE]%*%t(as.matrix(policies[vec])),1,o[[side]][rows],"+")
}
comp <- do.call(rbind,lapply(seq_len(nrow(a)),function(i){
  id <- a$context_id[i]; set <- a$preference_id[i]
  cand <- o[o$context_id==id&(set=="p02"|o$lambda==6),]
  L <- loss(i,cand)
  closeTo(max(loss(i,a[i,])),a$upper[i])
  closeTo(max(loss(i,b[i,])),b$det_upper[i])
  closeTo(min(apply(L,2,max)),a$best_finite_upper[i])
  closeTo(min(apply(loss(i,cand,"lower"),2,max)),a$best_finite_lower[i])
  g <- game(L)
  stopifnot(sum(g$p*cand$D)<=.1+1e-8, max(loss(i,cand)%*%g$p)<=g$ub+1e-10, g$ub>=a$lower[i]-1e-8)
  data.frame(id,set,single=a$best_finite_upper[i],hull=g$ub,global=a$upper[i],
             residual_UB=g$ub-a$lower[i],fraction=(a$best_finite_lower[i]-g$ub)/(a$best_finite_upper[i]-a$lower[i]))
}))
for(v in split(comp,comp$set)){
  cat(v$set[1],"medians single/hull/global",sapply(v[3:5],median),
      "median upper residual",median(v$residual_UB),"matches to 1e-6",sum(v$residual_UB<=1e-6),
      "median conservative fraction recovered",median(v$fraction),"\n")
}
print(subset(comp,id%in%c("d02","d32")))
cat("\n5. Elicitation checks\n")
q <- rd(30,"questions")
ans <- rd(30,"posteriors")
stopifnot(nrow(q)==180,nrow(ans)==360)
ix <- c(pair,"question_id")
for(side in c("lower","upper")){
  m <- tapply(ans[[side]],key(ans,ix),max)
  closeTo(unname(m[key(q,ix)]),q[[paste0("worst_",side)]])
}
closeTo(q$gain_lower,pmax(0,q$root_lower-q$worst_upper))
closeTo(q$gain_upper,pmax(0,q$root_upper-q$worst_lower))
q3 <- subset(q,question_id=="q03")
cat("q03 gains: min, median, max\n")
print(sapply(q3[c("gain_lower","gain_upper","fraction_lower")],function(v)c(min(v),median(v),max(v))))
classify <- function(x,metric="net",margin=1e-6){
  lo <- x[[paste0(metric,"_gain_lower")]]; hi <- x[[paste0(metric,"_gain_upper")]]
  c(positive=sum(lo>margin),none=sum(hi<=margin),open=sum(lo<=margin&hi>margin))
}
g <- lapply(31:33,rd,n="gains")
stopifnot(all(sapply(g,nrow)==c(936,19656,15408)))
for(t in g){
  ii <- match(key(t,pair),key(a,pair))
  closeTo(t$root_lower,a$lower[ii]); closeTo(t$root_upper,a$upper[ii])
  for(k in c("root","one","static","adaptive"))stopifnot(all(t[[paste0(k,"_lower")]]<=t[[paste0(k,"_upper")]]+1e-9))
  for(k in c("net","second","adaptive")){
    h <- c(net="root",second="one",adaptive="static")[[k]]
    closeTo(t[[paste0(k,"_gain_lower")]],pmax(0,t[[paste0(h,"_lower")]]-t$adaptive_upper))
    closeTo(t[[paste0(k,"_gain_upper")]],pmax(0,t[[paste0(h,"_upper")]]-t$adaptive_lower))
  }
}
for(cost0 in c(0,.001)){
 x <- subset(g[[1]],preference_id=="p02"&cost==cost0)
 cat("Exact P2, cost",cost0,"\n")
 print(sapply(c("net","second","adaptive"),function(m)classify(x,m)))
 print(sapply(c(1e-6,.0001,.001,.002,.005),function(v)classify(x,margin=v)))
 print(quantile(x$net_gain_lower))
}
e1 <- subset(g[[2]],error_id=="E1"&profile_id=="k01"&scale==0)
print(subset(e1,net_gain_lower>1e-6,select=c(context_id,preference_id,net_gain_lower,net_gain_upper)))
stopifnot(sum(e1$net_gain_lower>1e-6)==1,sum(e1$net_gain_upper>1e-6)==1)
z <- subset(g[[3]],profile_id=="k01"&preference_id=="p02"&scale%in%c(0,.001))
for(f in unique(z$family))for(v in sort(unique(z$param[z$family==f]))){
 t <- subset(z,family==f&param==v)
 cat(f,v,"free",classify(t[t$scale==0,]),"paid",classify(t[t$scale>0,]),"\n")
}
anc <- rd(33,"anchors")
print(subset(anc,method=="NUMERIC_BOUND",select=c(context_id,objective_id,lower,upper,pricing_issue)))
cat("Anchors and posteriors open",sum(anc$status=="BOUNDED"),sum(rd(33,"imprecision_posteriors")$status=="BOUNDED"),"\n")

cat("\n6. Reviewer extension: common-transcript lower bound, epsilon >= 1/2\n")
# Exactly nonzero preference-row multipliers of the M28 lower_run dual.
# Order d01:p01, d01:p02, ... d36:p02. Digit j denotes o0j.
# These are extracted data, not inferred from the primal witness.
# No rounding cutoff, even for 1e-18 entries. See the report for the proof.
masks <- c("14","45","124","45","123","345","24","35","24","35",
 "14","245","124","35","124","45","14","45","14","345",
 "23","36","14","45","124","345","23","345","234","1358",
 "23","356","23","35","14","45","134","35","124","45",
 "134","1345","13","35","1234","45","14","45","14","156",
 "12","345","12","136","12","16","12","136","124","45",
 "124","356","124","3456","123","356","23","36","23","356","14","45")
ord <- paste(rep(ids,each=2),c("p01","p02"),sep=":")
names(masks) <- ord
if(length(args)>1){
  m28 <- args[2]
  get28 <- function(f) read.csv(file.path(m28,"expected",paste0(f,".csv")),stringsAsFactors=FALSE)
  qs <- get28("queries"); du <- get28("dual")
  closeTo(qs$lower[match(key(a,pair),qs$query_id)],a$lower)
  closeTo(qs$upper[match(key(a,pair),qs$query_id)],a$upper)
  dd <- subset(du,grepl("^pref:",row)&run_id%in%qs$lower_run)
  stopifnot(nrow(dd)==432,all(dd$multiplier>=0),min(tapply(dd$multiplier,dd$query_id,sum))>1-1e-10)
  nz <- subset(dd,multiplier!=0)
  actual <- tapply(sub("pref:o0","",nz$row),nz$query_id,paste,collapse="")
  stopifnot(all(actual[ord]==masks))
  rules <- get28("rules")
  used <- subset(rules,run_id%in%qs$witness_run)
  print(table(used$action))
  stopifnot(!any(used$action%in%c("train","wait","recover","default")))
  if(dir.exists(file.path(dirname(m28),"II-M27","expected"))){
    r27 <- read.csv(file.path(dirname(m28),"II-M27","expected","rules.csv"))
    test14 <- subset(r27,run_id=="d14:o01:01")
    stopifnot(nrow(test14)>0,all(test14$action%in%c("bridge","build","evidence","work")))
    print(subset(r27,query_id%in%c("d02:o01","d02:o02"),select=c(query_id,path,action)))
  }
  cat("Verified dual supports from local M28 files.\n")
} else cat("Using embedded nonzero supports. Full dual rows require the M28 archive.\n")
# q01 and q02 cut independent career-share pairs. q03 splits the two weight levels.
# A leaf is a vector of exact branch constraints, zero for an unasked question.
trees <- function(n){
  ans <- list(STOP=matrix(0,1,n))
  for(i in seq_len(n))for(y in setdiff(0:n,i))for(no in setdiff(0:n,i)){
    branch <- function(s,j){
      x <- matrix(0,if(j==0)1 else 2,n)
      x[,i] <- s
      if(j>0)x[,j] <- c(1,-1)
      x
    }
    ans[[paste0(i,y,no)]] <- rbind(branch(1,y),branch(-1,no))
  }
  ans
}
trees1 <- trees(2); trees2 <- trees(3)
stopifnot(length(trees1)==9,length(trees2)==28)
signs <- cbind(rep(c(1,-1,0,0),2),rep(c(0,0,1,-1),2),rep(c(-1,1),each=4))
compat <- function(A,B) vapply(seq_len(nrow(B)),function(j)
  rowSums(sweep(A,2,B[j,],"*")<0)==0,logical(nrow(A)))
twoCover <- function(mask,tree){
  v <- as.integer(strsplit(mask,"",fixed=TRUE)[[1]])
  ok <- compat(signs[v,seq_len(ncol(tree)),drop=FALSE],tree)
  any(vapply(seq_len(ncol(ok)),function(j)any(colSums(ok|ok[,j])==length(v)),TRUE))
}
failing <- lapply(ord,function(k){
  menu <- if(endsWith(k,"p01"))trees1 else trees2
  names(menu)[!vapply(menu,function(t)twoCover(masks[k],t),TRUE)]
})
names(failing) <- ord
covered <- ord[lengths(failing)==0]
print(table(set=substr(ord,5,7),all_trees_covered=ord%in%covered))
cat("Uncovered queries",ord[lengths(failing)>0],"\n")
cat("Max P2 root gap among covered",max((a$upper-a$lower)[key(a,pair)%in%covered&a$preference_id=="p02"]),"\n")
cat("Max root gap among covered",max((a$upper-a$lower)[key(a,pair)%in%covered]),"\n")
for(cost0 in c(0,.001)){
 x <- subset(z,family=="CORRUPTION"&param==.5&scale==cost0)
 hit <- key(x,pair)%in%covered
 cat("P2, cost",cost0,"previously open now ruled out",sum(hit&x$net_gain_upper>1e-6),
     "no material in union",sum(hit|x$net_gain_upper<=1e-6),"\n")
}

cat("\n7. Constructive gains at 50 percent corruption, free queries, P2\n")
# Sparse witnesses found with a restricted LP. Each row has context,
# tree (first, Y follow-up, N follow-up), path, bank index, probability
# in hundred-millionths. Verification needs no LP or search routine.
# Candidates in each context in order: 1 M28 p02, 2:10 M27 o01:o09,
# 11 M28 p01, 12:13 M29 p01:p02, 14:23 M30 posterior witnesses,
# ordered by p01 then p02, q01/q02/(q03), Y then N within question.
plan <- read.table(text="
d10 233 YY 1 97718162
d10 233 YY 2 75872
d10 233 YY 20 2205966
d10 233 YN 1 96825825
d10 233 YN 11 59033
d10 233 YN 20 3115142
d10 233 NY 1 97718162
d10 233 NY 2 75872
d10 233 NY 20 2205966
d10 233 NN 1 96851755
d10 233 NN 21 2101727
d10 233 NN 23 1046518
d14 233 YY 1 72511662
d14 233 YY 2 10989249
d14 233 YY 23 16499089
d14 233 YN 10 4877161
d14 233 YN 20 95122839
d14 233 NY 1 72511662
d14 233 NY 2 10989249
d14 233 NY 23 16499089
d14 233 NN 21 83782946
d14 233 NN 23 16217054
d16 133 YY 8 11131126
d16 133 YY 18 88868874
d16 133 YN 1 14059524
d16 133 YN 11 5767297
d16 133 YN 19 80173179
d16 133 NY 3 5473372
d16 133 NY 19 94526628
d16 133 NN 1 14059524
d16 133 NN 11 5767297
d16 133 NN 19 80173179
d21 322 YY 1 72609809
d21 322 YY 2 6507883
d21 322 YY 22 20882308
d21 322 YN 1 72609809
d21 322 YN 2 6507883
d21 322 YN 22 20882308
d21 322 NY 1 12756271
d21 322 NY 2 14626913
d21 322 NY 15 72616816
d21 322 NN 1 35534120
d21 322 NN 15 38415096
d21 322 NN 17 26050784
d26 233 YY 6 911125
d26 233 YY 20 99088875
d26 233 YN 20 97319061
d26 233 YN 23 2680939
d26 233 NY 6 911125
d26 233 NY 20 99088875
d26 233 NN 1 57511735
d26 233 NN 19 5732241
d26 233 NN 21 36756024
d31 312 YY 13 106512
d31 312 YY 18 99893488
d31 312 YN 1 64298019
d31 312 YN 12 1516452
d31 312 YN 21 34185529
d31 312 NY 4 45740
d31 312 NY 18 99954260
d31 312 NN 1 1e+08
d32 312 YY 7 2415756
d32 312 YY 13 12842886
d32 312 YY 20 84741358
d32 312 YN 19 85734340
d32 312 YN 22 14265660
d32 312 NY 4 3008705
d32 312 NY 20 96991295
d32 312 NN 12 7307164
d32 312 NN 13 22759390
d32 312 NN 21 69933446
d33 133 YY 6 11644923
d33 133 YY 18 87432952
d33 133 YY 22 922125
d33 133 YN 1 91752428
d33 133 YN 5 7033195
d33 133 YN 19 1214377
d33 133 NY 3 18394288
d33 133 NY 19 81605712
d33 133 NN 1 91752428
d33 133 NN 5 7033195
d33 133 NN 19 1214377
d35 133 YY 18 69798796
d35 133 YY 21 30201204
d35 133 YN 1 45132695
d35 133 YN 10 3653767
d35 133 YN 19 51213538
d35 133 NY 19 84500411
d35 133 NY 21 15499589
d35 133 NN 1 45132695
d35 133 NN 10 3653767
d35 133 NN 19 51213538
",col.names=c("id","tree","path","column","mass"),stringsAsFactors=FALSE)
# Rebuild exact vertices independently. Each career pair is cut only
# across its two axes, creating the corresponding midpoint. q03 splits
# the total-weight axis. Including irrelevant midpoints is harmless.
dirs <- rbind(diag(4),c(.5,.5,0,0),c(0,0,.5,.5))
grid <- do.call(rbind,lapply(12:14,function(w)cbind(w*dirs/14,1-w/14)))
paths <- c("YY","YN","NY","NN")
audits <- lapply(unique(plan$id),function(ctx){
  p <- plan[plan$id==ctx,]
  code <- unique(p$tree)
  stopifnot(length(code)==1,as.character(code)%in%names(trees2),setequal(p$path,paths),
            all(p$mass>0),all(p$column%in%1:23),!anyDuplicated(p[c("path","column")]))
  qq <- as.integer(strsplit(as.character(code),"",fixed=TRUE)[[1]])
  stopifnot(all(qq%in%1:3),!qq[1]%in%qq[2:3])
  xx <- matrix(0,4,23)
  xx[cbind(match(p$path,paths),p$column)] <- p$mass
  stopifnot(all(rowSums(xx)==1e8))
  xx <- xx/1e8
  same <- function(df)df[df$context_id==ctx,]
  v <- c(vec,"D")
  post <- same(ans)
  post <- post[order(post$preference_id,post$question_id,-as.integer(post$answer=="Y")),]
  stopifnot(nrow(post)==10,!anyDuplicated(post$cell_id))
  pp <- same(a); oo <- same(o); bb <- same(b)
  bank <- rbind(pp[match("p02",pp$preference_id),v],oo[order(oo$objective_id),v],
                pp[match("p01",pp$preference_id),v],bb[order(bb$preference_id),v],post[v])
  base <- pp$lower[pp$preference_id=="p02"]
  z0 <- same(anc); z0 <- z0[z0$source=="INHERITED",]
  stopifnot(nrow(z0)==18,all(bank$D<=.1+1e-8),all(xx%*%bank$D<=.1+1e-8))
  upper <- apply(grid,1,function(w){
    ok <- apply(as.matrix(z0[paste0("weight_",vec)]),1,function(x)max(abs(w-x))<1e-10)
    stopifnot(sum(ok)==1)
    z0$upper[ok]
  })
  lossM <- sweep(-grid%*%t(xx%*%as.matrix(bank[vec])),1,upper,"+")
  bound <- -Inf; rows <- 0L
  for(i in 1:nrow(grid)){
    w <- grid[i,]; contrast <- c(w[1]-w[2],w[3]-w[4],1-14*w[5])
    for(j in 1:4){
      y <- strsplit(paths[j],"",fixed=TRUE)[[1]]
      ask <- qq[c(1,if(y[1]=="Y")2 else 3)]
      if(any(ifelse(y=="Y",1,-1)*contrast[ask] < -1e-10))next
      for(k in 1:4){
        risk <- (lossM[i,j]+lossM[i,k])/2
        bound <- max(bound,risk); rows <- rows+1L
      }
    }
  }
  stopifnot(rows>0,base-bound>1e-6,!paste(ctx,"p02",sep=":")%in%covered)
  data.frame(context=ctx,tree=code,rows=rows,root_lower=base,tree_upper=bound,
             gain_lower=base-bound,max_leaf_D_bound=max(xx%*%bank$D))
})
audit <- do.call(rbind,audits)
print(audit,row.names=FALSE)
stopifnot(nrow(audit)==9,sum(endsWith(covered,"p02"))==24)
cat("Still open",setdiff(ids,c(audit$context,substr(covered[endsWith(covered,"p02")],1,3))),"\n")
cat("These are sufficient bounds conditional on the upstream numerical certificates.\n")

# The M27 d14 E witness is bridge, build, evidence, work or bridge,
# then work or evidence. No branch uses outside work. A decrease in
# outside flow therefore lowers the immediate-stop benchmark only
# in this comparison. It is a witness bound, not a new optimum.
witness <- subset(o,query_id=="d14:o01")
cat("d14 lower advantage with outside flow .17987:",
    witness$advantage_lower+.00013*sum(.85^(1:4)),"\n")
if(length(args)>1){
  cat("\n8. Replaying the d02 P2 policy with M28 reference code\n")
  runExample <- function(path){
    here <- setwd(path); on.exit(setwd(here))
    local({
      # Optional d02 full-world diagnostic, using the checked M28 reference routines.
      # Run this block from the M28 directory only.
      source("tests/reference28.R",local=TRUE)
      z0 <- ref_input22(read_ref19(),"low_heavy_J3_B26","full")
      bank <- ref_bank23(z0$A,z0$B); reg <- ref_reg23()
      d <- read_ref11("baseline/m11/config")
      ret <- d$retention$retention[match(c("L basic","H basic"),paste(d$retention$type,d$retention$action))]
      take <- function(f) subset(readt("expected",f),run_id=="d02:p02:01")
      ca <- subset(readt("expected","design"),context_id=="d02")
      ev <- strsplit(take("master")$environment,"|",fixed=TRUE)
      parts <- lapply(ev,function(k)ref_world23(z0$A,z0$B,bank,reg[match(k[1],reg$regime),],k[2]))
      master <- parts[[1]]
      for(k in c("worlds","kernels"))master[[k]] <- do.call(rbind,lapply(parts,"[[",k))
      gg <- ref_graph27(d,master,ca,z0$ids,"hidden")
      scores <- t(vapply(seq_len(nrow(reg)),function(k){
        rg <- reg[k,]
        v <- ref_full27(gg,ref_shockbank23(bank,rg),rg,ca,take("rules"),take("support"),
                        z0$B$worlds$train_success,ret,d$dyn$recovery_success)
        stopifnot(nrow(v)==307188)
        c(E=min(v[,"E"]),U=min(v[,"U"]),joint=min((6*v[,"E"]+v[,"U"])/7),
          balanced=min((1.5*rowSums(v[,c("E","J","C","T")])+v[,"U"])/7))
      },numeric(4)))
      g0 <- subset(readt("expected","queries"),query_id=="d02:p02")
      cat("Same d02 P2 witness, E weight 6/7: separate, within-world\n")
      print(c((6*min(scores[,"E"])+min(scores[,"U"]))/7,min(scores[,"joint"])),digits=11)
      cat("Balanced: separate, within-world\n")
      print(c((1.5*(g0$E+g0$J+g0$C+g0$T)+g0$U)/7,min(scores[,"balanced"])),digits=11)
      stopifnot(abs(min(scores[,"balanced"])-.065978124981)<1e-9)
    })
  }
  runExample(args[2])
}
cat("PASS. See the accompanying report for interpretation and limitations.\n")
