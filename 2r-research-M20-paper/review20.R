# Optional editorial sensitivities, separate from the M19 main display premise.
args <- commandArgs(TRUE); out <- if(length(args)) args[1] else "generated"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
a <- rbind(read.csv("public-package/anchors.csv"),read.csv("review17-anchors.csv"),
           read.csv("review18-anchors.csv"),read.csv("review19-anchors.csv"),read.csv("review20-anchors.csv"))
get <- function(id) {stopifnot(sum(a$id==id)==1); a$value[a$id==id]}
Y <- get("survey_yes"); neg <- 1000*get("p05_no"); M <- Y:(2*Y)
reverse <- M[neg*M<=1000*(M-Y) & 1000*(M-Y)<(neg+1)*M]
old <- 4257:4266; wide <- sort(union(old,reverse))
write.csv(data.frame(denominator=reverse),file.path(out,"reverse_display20.csv"),row.names=FALSE)
# Enumerate respondent counts first, then all eligible frame sizes.
F <- (min(wide)-min(wide)%/%10):((5*max(wide))%/%4)
lo <- rep(Inf,length(F)); hi <- -lo
for(m in wide) for(D in (m-m%/%10):m){
 ix <- (D:((5*D)%/%4)) - F[1]+1
 lo[ix] <- pmin(lo[ix],Y-m+D)
 hi[ix] <- pmax(hi[ix],min(Y,D)+F[ix]-D)
}
stopifnot(all(is.finite(lo)),all(lo<=hi),all(hi<=F))
W <- data.frame(frame=F,min_yes=lo,max_yes=hi,lower=lo/F,upper=hi/F,majority=2*lo>F)
write.csv(W,file.path(out,"wide_frame20.csv"),row.names=FALSE)
# At F=5000, cap maximum true negatives via integer specificity floor.
dnum <- c(100,97,1444,95); dden <- c(100,100,1500,100)
S <- data.frame(dnum=dnum,dden=dden,false_pos=NA_integer_,min_yes=NA_integer_)
for(i in seq_len(nrow(S))){
 possible <- unlist(lapply(old,function(m){
   D <- max(4000,m-m%/%10):m
   D-pmin(D,((m-Y)*dden[i])%/%dnum[i])
 }))
 S$min_yes[i] <- min(possible)
 S$false_pos[i] <- 4000-(4266-Y)-S$min_yes[i] # attaining witness m=4266,D=4000
}
S$lower <- S$min_yes/5000
write.csv(S,file.path(out,"specificity20.csv"),row.names=FALSE)
# The extra 54% is only informative if separately displayed on the same item/base.
q <- vapply(c("p06_never","p06_sometimes","p06_rarely","p06_often"),get,numeric(1))
rule <- c("half_up","half_even","half_down","truncation")
display <- function(k,n,r) {
 i <- (100*k)%/%n; t <- 2*((100*k)%%n)
 i+switch(r,half_up=t>=n,half_even=t>n | (t==n & i%%2==1),half_down=t>n,truncation=FALSE)
}
E <- expand.grid(rule=rule,n=c(198,200),stringsAsFactors=FALSE)
E$solutions <- vapply(seq_len(nrow(E)),function(i){
 n <- E$n[i]; r <- E$rule[i]; k <- 0:n
 cells <- expand.grid(lapply(q,function(j)k[display(k,n,r)==j]))
 sum(rowSums(cells)==n & display(n-cells[[1]],n,r)==get("p06_any"))
},integer(1))
write.csv(E,file.path(out,"p06_any20.csv"),row.names=FALSE)
# Exact benchmark count scenarios; opportunity complementarity at fixed promotion.
b <- get("practicum_report_share")
centres <- c(b,b-.005); maxS <- c(2602,3252)
exact <- 100*(b-maxS/5000); rounded <- 100*(centres[2]-maxS/5000)
phi <- c(.65,.75,.45,.90); pay00 <- .6+.8*phi[1]*.95-.4-.5*.05
net11 <- .6-.1-.5*.6; slope <- .8*.7
threshold <- (pay00-net11)/slope; additive <- phi[2]+phi[3]-phi[1]
v <- c(wide_nonmajority_min=min(F[!W$majority]),wide_nonmajority_max=max(F[!W$majority]),
       wide_min=min(W$lower),wide_min_frame=F[which.min(W$lower)],
       wide_4813=W$min_yes[F==4813],wide_5000=W$min_yes[F==5000],
       wide_continuous_no_outsiders=.8*Y/max(wide),
       wide_continuous_ten_outsiders=.8*(Y/max(wide)-.1)/.9,
       specificity_cutoff=(4266-Y)/1500,coverage_extra=2*S$min_yes[1]-5000,
       audit_compatible_positive=(3000-2900)/5000,
       exact_full_pp=exact[1],exact_partial_pp=exact[2],
       rounded_full_pp=rounded[1],rounded_partial_pp=rounded[2],
       rounded_exact_upper_pp=100*(3252/5000-(b-.075)),
       rounded_low_upper_pp=100*(3252/5000-(centres[2]-.075)),
       opportunity_threshold=threshold,opportunity_additive=additive,
       opportunity_interaction_pp=100*(threshold-additive),
       opportunity_additive_delta=net11+slope*additive-pay00,
       opportunity_claim_only_delta=net11+slope*phi[2]-pay00)
write.csv(data.frame(id=names(v),value=unname(v)),file.path(out,"claims20.csv"),row.names=FALSE)
bindings <- c(BenchExactFullPP=sprintf("%.2f",exact[1]),BenchExactPartialPP=sprintf("%.2f",exact[2]),OpportunityInteractionPP=sprintf("%.2f",100*(threshold-additive)))
writeLines(sprintf("\\newcommand{\\%s}{%s}",names(bindings),bindings),file.path(out,"review20-values.tex"))
cat("PASS: generated M20 separate display/order, validation, encounter-aggregate, benchmark and opportunity sensitivities\n")
