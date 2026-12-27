# Independent output checker. Quotient/remainder rounding, responses-first
# enumeration (generator optimizes frame-first), direct constructive witnesses.
args <- commandArgs(TRUE); out <- if(length(args)) args[1] else "generated"
read <- function(f) read.csv(file.path(out,f),stringsAsFactors=FALSE)
must <- function(ok,id) if(!isTRUE(ok)) stop(paste0(id,": failed"),call.=FALSE)
eq <- function(a,b,id) must(isTRUE(all.equal(unname(a),unname(b),tolerance=1e-11)),id)
exact <- function(act,expected,id) must(length(act)==length(expected)&&!anyDuplicated(act)&&setequal(act,expected),id)
display <- function(k,n,scale,rule) {
 u <- (scale*k) %/% n; t <- 2*((scale*k) %% n)
 u+switch(rule,up=t>=n,even=t>n | (t==n & u%%2==1),down=t>n,cut=FALSE,stop("unknown rule"))
}
m <- 2822:5644
a <- m[display(2822,m,1000,"up")==662 & display(m-2822,m,1000,"up")==338]
b <- m[display(2822,m,1000,"cut")==662]
c <- b[display(b-2822,b,1000,"cut")==338]
must(identical(a,4260:4266)&&identical(b,4257:4262)&&length(c)==0,"M19_DISPLAY_MATH")
x <- read("p05_display19.csv")
encode <- function(rule,m) paste(rule,m)
exact(encode(x$rule,x$denominator),c(encode("nearest_half_up_both",a),encode("truncate_yes_complement_no",b),encode("truncate_both",NA)),"M19_DISPLAY_KEYS")
# independently decode each witness and enumerate all allocations
d <- read("p06_ties19.csv")
rules <- c(half_up="up",half_even="even",half_down="down",truncation="cut")
exact(paste(d$rule,d$n),as.vector(outer(names(rules),c(198,200),paste)),"M19_TIE_KEYS")
q <- c(45,24,17,13)
for(i in seq_len(nrow(d))) {
 z <- d[i,]; n <- z$n; mask <- display(0:n,n,100,rules[[z$rule]])
 v <- expand.grid(lapply(q,function(j) (0:n)[mask==j]))
 totals <- rowSums(v); good <- sum(totals==n)
 eq(c(z$min_sum,z$max_sum,z$solutions),c(min(totals),max(totals),good),"M19_TIE_VALUES")
 if(good>0) {
   w <- as.integer(strsplit(z$witness,"/",fixed=TRUE)[[1]])
   must(length(w)==4 && sum(w)==n && all(display(w,n,100,rules[[z$rule]])==q),"M19_TIE_WITNESS")
 } else must(is.na(z$witness)||z$witness=="","M19_TIE_WITNESS")
}
eq(d$solutions[d$n==200][match(names(rules),d$rule[d$n==200])],c(0,0,6,6),"M19_TIE_200")
# All distinct eligible response counts are enumerated, then the compatible
# frame interval is updated. This enumerates both extrema, even at small frames.
f <- read("finite_frame19.csv")
denoms <- list(nearest_half_up_both=a,union_with_complement=sort(union(a,b)))
expected_keys <- c()
for(rule in names(denoms)) {
 den <- denoms[[rule]]; F <- (min(den)-floor(min(den)/10)):floor(5*max(den)/4)
 lo <- rep(Inf,length(F)); hi <- -lo
 for(n in den) for(D in (n-floor(n/10)):n) {
  ix <- D:floor(5*D/4)-F[1]+1
  lo[ix] <- pmin(lo[ix],max(0,2822-n+D)); hi[ix]<-pmax(hi[ix],min(2822,D)+F[ix]-D)
 }
 keys <- paste(rule,F); expected_keys <- c(expected_keys,keys)
 sub <- f[match(keys,paste(f$rule,f$frame)),]
 must(!anyNA(sub$frame),"M19_FRAME_KEYS")
 eq(sub$min_yes,lo,"M19_FRAME_LO");eq(sub$max_yes,hi,"M19_FRAME_HI")
 eq(sub$lower,lo/F,"M19_FRAME_LO_RATE");eq(sub$upper,hi/F,"M19_FRAME_HI_RATE")
 must(identical(sub$majority,2*lo>F),"M19_FRAME_MAJORITY")
 must(identical(as.integer(F[2*lo<=F]),4792:4812),"M19_FRAME_WINDOW")
 must(all(lo[F>=3840]==pmax(2396,ceiling(.8*F[F>=3840])-1444)),"M19_FRAME_FORMULA")
 eq(min(lo/F),2396/4800,"M19_FRAME_MINIMUM")
}
exact(paste(f$rule,f$frame),expected_keys,"M19_FRAME_KEYS")
# Check exact equality at the response-floor threshold, with strictness on either side.
z <- read("claims19.csv"); vv <- setNames(z$value,z$id)
ids <- c("outsider_cutoff_perfect","outsider_cutoff_sp95","finite_nonmajority_min","finite_nonmajority_max",
"finite_min","finite_frame5000","cap_flags","aggregate_cap","group_lower","group_upper","mtr_s","mtr_b","mtr_harmed","mtr_att")
exact(z$id,ids,"M19_CLAIM_KEYS")
for(s in c(1,.95)) {
 k <- if(s==1) ids[1] else ids[2]; e <- vv[[k]]
 lo <- function(e) .8*(1-(1-2822/4266)/((1-e)*s))
 eq(lo(e),.5,"M19_CUTOFF_EQUALITY")
 must(lo(e-1e-6)>.5 && lo(e+1e-6)<.5,"M19_CUTOFF_STRICT")
}
eq(vv[ids[3:6]],c(4792,4812,2396/4800,2556/5000),"M19_FINITE_CLAIMS")
# Each firm has 100 exposures, 131 positive firms can each have seven flags.
# Place 1,000 labels within the flagged/unflagged slots; both subgroup endpoints feasible.
flags <- c(rep(7,131),rep(0,69))
must(length(flags)==200 && max(flags)<=100 && sum(flags==0)==69 &&
     20000-sum(flags)>=1000 && 1000>=sum(flags),"M19_CAP_WITNESS")
eq(vv[ids[7:10]],c(sum(flags),sum(flags)/20000,0,sum(flags)/1000),"M19_CAP_CLAIMS")
w <- c(2500,102,100,2298)
must(sum(w)==5000 && w[3]>0 && w[2]>w[3],"M19_MTR_WITNESS")
eq(vv[ids[11:14]],c(sum(w[1:2]),sum(w[c(1,3)]),w[3],(w[2]-w[3])/5000),"M19_MTR_CLAIMS")
expected <- c(OutsiderSpCut="4.9852\\%",FrameAmbigLo="4792",FrameAmbigHi="4812",FrameFiniteMin="49.9167\\%",
   FrameFiveThousand="51.12\\%",CapGroupUpper="91.7\\%")
must(identical(readLines(file.path(out,"review19-values.tex")),sprintf("\\newcommand{\\%s}{%s}",names(expected),expected)),"M19_BINDINGS")
cat(sprintf("PASS: M19 %d finite frame keys, %d category keys, %d paired display rows; independent strict-threshold and witness checks\n",length(expected_keys),nrow(d),nrow(x)))
