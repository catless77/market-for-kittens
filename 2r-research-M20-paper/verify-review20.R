# Independent closed-form frames, realized count witnesses, display-bin inequalities,
# and payoff/count checks. Does not source the generator.
args <- commandArgs(TRUE); out <- if(length(args)) args[1] else "generated"
must <- function(ok,id) if(!isTRUE(ok)) stop(paste0(id,": failed"),call.=FALSE)
eq <- function(x,y,id) must(length(x)==length(y)&&all(is.finite(x))&&all(is.finite(y))&&all(abs(x-y)<1e-10),id)
readg <- function(f) read.csv(file.path(out,f),stringsAsFactors=FALSE)
r <- readg("reverse_display20.csv")
must(identical(r$denominator,4263:4269),"M20_REVERSE_KEYS")
must(all(floor(1000*(1-2822/r$denominator))==338),"M20_REVERSE_VALUES")
W <- readg("wide_frame20.csv")
F <- 3832:5336
must(identical(W$frame,F),"M20_WIDE_FRAME_KEYS")
# For any feasible frame, min and max choose opposite extreme admissible m.
d <- ceiling(.8*F-1e-10)
mhi <- pmin(4269,floor(10*F/9)); mlo <- pmax(4257,d)
Dhi <- pmax(d,ceiling(.9*mhi-1e-10)); Dlo <- pmax(d,ceiling(.9*mlo-1e-10))
L <- 2822-mhi+Dhi; H <- 2822+F-Dlo
eq(W$min_yes,L,"M20_WIDE_FRAME_LOW"); eq(W$max_yes,H,"M20_WIDE_FRAME_HIGH")
eq(W$lower,L/F,"M20_WIDE_SHARE_LOW"); eq(W$upper,H/F,"M20_WIDE_SHARE_HIGH")
must(identical(W$majority,2*L>F),"M20_WIDE_MAJORITY")
must(identical(F[2*L<=F],4792:4822),"M20_WIDE_WINDOW")
S <- readg("specificity20.csv")
must(identical(S$dnum,c(100L,97L,1444L,95L))&&identical(S$dden,c(100L,100L,1500L,100L)),"M20_SPEC_KEYS")
eq(S$min_yes,c(2556,2512,2500,2480),"M20_SPEC_LOW")
eq(S$false_pos,c(0,44,56,76),"M20_SPEC_WITNESS")
eq(S$lower,S$min_yes/5000,"M20_SPEC_SHARE")
# Witness uses 1444 recorded no; check floor and integer impossibility of one more true negative.
H <- 4000-S$min_yes
must(all(H*S$dnum<=1444*S$dden)&&all((H+1)*S$dnum>1444*S$dden)&&
     all(S$min_yes+S$false_pos+266==2822),"M20_SPEC_WITNESS")
E <- readg("p06_any20.csv")
expected_keys <- c(paste(c("half_up","half_even","half_down","truncation"),198),paste(c("half_up","half_even","half_down","truncation"),200))
must(identical(paste(E$rule,E$n),expected_keys),"M20_AGG_KEYS")
# Independent explicit count solutions: build all compatible allocations, exact tie logic using intervals.
fits <- function(k,n,j,r){
 x <- 100*k/n
 switch(r,half_up=x>=j-.5 & x<j+.5,half_down=x>j-.5 & x<=j+.5,
 half_even=(abs(x-j)<.5 | (abs(x-j)==.5 & j%%2==0)),truncation=x>=j & x<j+1)
}
candidates <- function(n,r){
 j<-c(45,24,17,13); A<-expand.grid(lapply(j,function(v)(0:n)[fits(0:n,n,v,r)]))
 A[rowSums(A)==n & fits(n-A[[1]],n,54,r),,drop=FALSE]
}
eq(E$solutions,vapply(seq_len(nrow(E)),function(i)nrow(candidates(E$n[i],E$rule[i])),integer(1)),"M20_AGG_VALUES")
eq(E$solutions,c(0,0,0,1,0,0,3,3),"M20_AGG_VALUES")
v <- c(wide_nonmajority_min=4792,wide_nonmajority_max=4822,wide_min=2396/4803,wide_min_frame=4803,
       wide_4813=2404,wide_5000=2553,wide_continuous_no_outsiders=.8*2822/4269,
       wide_continuous_ten_outsiders=.8*(2822/4269-.1)/.9,specificity_cutoff=1444/1500,coverage_extra=112,
       audit_compatible_positive=.02,exact_full_pp=20.96,exact_partial_pp=7.96,
       rounded_full_pp=20.46,rounded_partial_pp=7.46,rounded_exact_upper_pp=-.46,rounded_low_upper_pp=.04,
       opportunity_threshold=.8375,opportunity_additive=.55,opportunity_interaction_pp=28.75,
       opportunity_additive_delta=-.161,opportunity_claim_only_delta=-.049)
V <- readg("claims20.csv")
must(identical(V$id,names(v)),"M20_CLAIM_KEYS"); eq(V$value,unname(v),"M20_CLAIM_VALUES")
must(identical(readLines(file.path(out,"review20-values.tex")),
 c("\\newcommand{\\BenchExactFullPP}{20.96}","\\newcommand{\\BenchExactPartialPP}{7.96}","\\newcommand{\\OpportunityInteractionPP}{28.75}")),"M20_BINDINGS")
cat(sprintf("PASS: M20 %d expanded-frame keys, 7 reverse-display keys, 4 specificity witnesses, 8 aggregate display cases and %d optional claim values\n",nrow(W),length(v)))
