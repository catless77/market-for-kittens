# Independent checks by integer enumeration and direct witness construction.
args <- commandArgs(TRUE); out <- if(length(args)) args[1] else "generated"
e <- read.csv(file.path(out,"eligibility17.csv")); d <- read.csv(file.path(out,"category_rounding17.csv"))
c <- read.csv(file.path(out,"claims17.csv")); vals <- setNames(c$value,c$id)
stopifnot(nrow(e)==4,nrow(c)==25, !anyDuplicated(c$id))
keys <- paste(d$rule,d$n)
if(length(keys)!=4L || anyDuplicated(keys) || !setequal(keys,c("nearest 198","nearest 200","truncation 198","truncation 200"))) stop("M17_CATEGORY_KEYS: expected each recognized rule and n exactly once",call.=FALSE)
same <- function(a,b) stopifnot(isTRUE(all.equal(unname(a),unname(b),tolerance=1e-11)))
pick <- function(id) {stopifnot(id %in% names(vals)); vals[[id]]}
bound <- function(id) {s <- e[e$scenario==id,]; stopifnot(nrow(s)==1); c(s$lower,s$upper)}
L <- 2822/4266; H <- 2822/4257
# Construct endpoints by placing every outsider in the affirmative or negative group.
cont <- c((L-.1)/.9,H/.9)
same(bound("ten_percent_equal"),cont)
same(.1+.9*cont[1],L); same(.9*cont[2],H)
# 80% response: all observed positives, or all observed negatives, exhaust that class.
same(bound("no_outsiders_response"),c(.8*L,.8*H+.2))
same(bound("ten_percent_response"),c(.8*cont[1],.8*cont[2]+.2))
stopifnot(bound("no_outsiders_response")[1]>.5,bound("ten_percent_response")[1]<.5)
same(bound("no_floor"),c(0,1))
e0 <- pick("eligibility_response_cutoff"); same(.8*(L-e0)/ (1-e0),.5)
e1 <- pick("eligibility_equal_cutoff"); same((L-e1)/(1-e1),.5)
# Independent exhaustive allowed-count enumeration (half-up or floor).
for(i in seq_len(nrow(d))) {
  z <- d[i,]; n <- z$n; q <- c(45,24,17,13); k <- 0:n
  mask <- if(z$rule=="nearest") floor(100*k/n + .5 + 1e-12) else floor(100*k/n + 1e-12)
  combos <- expand.grid(lapply(q,function(t) k[mask==t]))
  totals <- rowSums(combos)
  same(min(totals),z$min_sum); same(max(totals),z$max_sum)
  stopifnot(z$feasible==(n %in% totals))
  if(z$feasible) {
    w <- as.integer(strsplit(z$witness,"/",fixed=TRUE)[[1]])
    stopifnot(length(w)==4,sum(w)==n,identical(as.numeric(mask[w+1L]),q))
  } else stopifnot(is.na(z$witness)||z$witness=="")
}
# Common prevalence witness produces both survey moments at opposite response ratios.
g <- pick("common_gamma"); p <- pick("common_prevalence")
same(p/(p+(1-p)/g),.662); same(p/g/(p/g+1-p),.29); stopifnot(g>=1)
# Disjoint rounding intervals; exact extrema of threshold counts.
same(c(pick("p07_union_min"),pick("p07_union_max")),c(.65,.67))
same(c(pick("p07_regular_min"),pick("p07_regular_max")),c(.635,.645))
stopifnot(pick("p07_union_min")>pick("p07_regular_max"))
same(pick("regularity_lower"),(64*2)/(100*100))
same(pick("regularity_upper"),(64*100+36)/(100*100))
r <- pick("iid_marginal"); same((1-r)^100,.35)
same(pick("heterogeneous_iid_lower"),r); same(pick("heterogeneous_iid_upper"),.65)
same(pick("subgroup_1_lower"),0); same(pick("subgroup_1_upper"),1)
same(.99*pick("subgroup_outside_zero"),r); same(.01+.99*pick("subgroup_outside_one"),r)
same(.05*pick("subgroup_5_upper"),r)
# Audited successes plus unknowns only; potential outcome cross-classification.
same(pick("audited_start_lower"),2602/5000); same(pick("audited_start_upper"),3102/5000)
same(pick("moderate_benefit"),(102-0)/5000); same(pick("moderate_harm"),(0-148)/5000)
same(pick("fixed_volume_lower"),130/20000); same(pick("fixed_volume_equal_upper"),13000/20000)
same(pick("fixed_volume_variable_upper"),19650/20000)
# Bind values actually displayed in manuscript.
s <- readLines(file.path(out,"review17-values.tex"))
pct <- function(x) sprintf("%.2f\\%%",100*x)
expect <- c(EligibleEqualLo=pct(cont[1]),EligibleEqualHi=pct(cont[2]),EligibleResponseLo=pct(.8*cont[1]),
  EligibleResponseHi=pct(.8*cont[2]+.2),EligibleResponseCutoff=pct(e0),EligibleEqualCutoff=pct(e1),
  WorkerGamma=sprintf("%.3f",g),WorkerMeet=pct(p),RegularLower=pct(pick("regularity_lower")),
  RegularUpper=pct(pick("regularity_upper")),SubgroupFiveUpper=pct(r/.05),AuditedLower=pct(2602/5000),
  AuditedUpper=pct(3102/5000),FixedVolumeUpper=pct(19650/20000))
stopifnot(identical(s,sprintf("\\newcommand{\\%s}{%s}",names(expect),expect)))
cat("PASS: M17 independent integer/witness checks and manuscript bindings\n")
