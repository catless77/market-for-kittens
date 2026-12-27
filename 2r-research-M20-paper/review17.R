# Base-R exact-moment sensitivity examples; no population data or estimator.
args <- commandArgs(TRUE)
out <- if(length(args)) args[1] else "generated"
dir.create(out, recursive=TRUE, showWarnings=FALSE)
a <- read.csv("public-package/anchors.csv"); b <- read.csv("review17-anchors.csv")
v <- function(id) { x <- rbind(a,b); stopifnot(sum(x$id==id)==1); x$value[x$id==id] }
r0 <- v("survey_rate"); yes <- v("survey_yes")
m <- seq_len(10000L)
m <- m[(2000*yes>=1323*m & 2000*yes<1325*m) | (1000*yes>=662*m & 1000*yes<663*m)]
stopifnot(length(m)==10L)
rlo <- min(yes/m); rhi <- max(yes/m)
elig <- function(eps,alpha,gamma,c=1,s=1,d=1) {
  elo <- max(0,(rlo-eps)/(1-eps)); ehi <- min(1,rhi/(1-eps))
  zlo <- max(0,(elo+d-1)/d); zhi <- min(1,ehi/s)
  gl <- if(is.infinite(gamma)) 0 else zlo/(zlo+gamma*(1-zlo))
  gu <- if(is.infinite(gamma)) 1 else zhi/(zhi+(1-zhi)/gamma)
  c(c*max(gl,alpha*zlo),1-c*(1-min(gu,1-alpha*(1-zhi))))
}
e <- rbind(no_outsiders_response=elig(0,.8,Inf), ten_percent_equal=elig(.1,0,1),
           ten_percent_response=elig(.1,.8,Inf), no_floor= c(0,1))
e <- data.frame(scenario=rownames(e),lower=e[,1],upper=e[,2],row.names=NULL)
# Exact integer category checks for two possible display rules.
p <- vapply(c("never","sometimes","rarely","often"), function(x) v(paste0("p06_",x)), numeric(1))
ranges <- function(n,rule) lapply(p,function(q) {
  k <- 0:n
  if(rule=="nearest") k[200*k >= (2*q-1)*n & 200*k < (2*q+1)*n]
  else k[100*k>=q*n & 100*k<(q+1)*n]
})
round_rows <- do.call(rbind,lapply(c("nearest","truncation"),function(rule) do.call(rbind,lapply(c(198L,200L),function(n) {
  rr <- ranges(n,rule); w <- expand.grid(rr); good <- w[rowSums(w)==n,,drop=FALSE]
  data.frame(rule=rule,n=n,min_sum=sum(vapply(rr,min,integer(1))),max_sum=sum(vapply(rr,max,integer(1))),
             feasible=nrow(good)>0,witness=if(nrow(good)) paste(as.integer(good[1,]),collapse="/") else "")
}))))
odds <- function(x) x/(1-x)
w <- v("worker_share")
g <- sqrt(odds(r0)/odds(w)); meet <- odds(r0)/g/(1+odds(r0)/g)
reg <- v("habr_rate"); n <- 100L; h <- 2L
ex <- v("firm_rate"); overall <- 1-(1-ex)^(1/n)
sg <- function(w) c(max(0,(overall-1+w)/w),min(1,overall/w))
audit_n <- 5000; succ <- v("case_n"); failures <- 1898
claims <- c(eligibility_response_cutoff=(.8*rlo-.5)/(.8-.5),eligibility_equal_cutoff=2*rlo-1,
            common_gamma=g,common_prevalence=meet,
            p07_union_min=(v("p07_weekly")+v("p07_monthly")-1)/100,
            p07_union_max=(v("p07_weekly")+v("p07_monthly")+1)/100,
            p07_regular_min=reg-.005,p07_regular_max=reg+.005,
            regularity_lower=reg*h/n,regularity_upper=reg+(1-reg)*(h-1)/n,
            iid_marginal=overall,heterogeneous_iid_lower=overall,heterogeneous_iid_upper=ex,
            subgroup_1_lower=sg(.01)[1],subgroup_1_upper=sg(.01)[2],subgroup_5_upper=sg(.05)[2],
            subgroup_outside_zero=overall/.99,subgroup_outside_one=(overall-.01)/.99,
            audited_start_lower=succ/audit_n,audited_start_upper=(audit_n-failures)/audit_n,
            moderate_benefit=(succ-2500)/audit_n,moderate_harm=(succ-2750)/audit_n)
# Exact example using firm count k=130 and volume T=20,000
k <- 130; N <- v("firm_n"); T <- 20000; bmax <- 500; amin <- 5
claims <- c(claims,fixed_volume_lower=k/T,fixed_volume_equal_upper=k*100/T,
            fixed_volume_variable_upper=min(k*bmax,T-(N-k)*amin)/T)
write.csv(e,file.path(out,"eligibility17.csv"),row.names=FALSE)
write.csv(round_rows,file.path(out,"category_rounding17.csv"),row.names=FALSE)
write.csv(data.frame(id=names(claims),value=unname(claims)),file.path(out,"claims17.csv"),row.names=FALSE)
pct <- function(x,n=2) sprintf(paste0("%.",n,"f\\%%"),100*x)
get <- function(k) unname(claims[k])
mac <- c(EligibleEqualLo=pct(e$lower[2]),EligibleEqualHi=pct(e$upper[2]),EligibleResponseLo=pct(e$lower[3]),
         EligibleResponseHi=pct(e$upper[3]),EligibleResponseCutoff=pct(get("eligibility_response_cutoff")),
         EligibleEqualCutoff=pct(get("eligibility_equal_cutoff")),WorkerGamma=sprintf("%.3f",g),WorkerMeet=pct(meet),
         RegularLower=pct(get("regularity_lower")),RegularUpper=pct(get("regularity_upper")),
         SubgroupFiveUpper=pct(get("subgroup_5_upper")),AuditedLower=pct(get("audited_start_lower")),
         AuditedUpper=pct(get("audited_start_upper")),FixedVolumeUpper=pct(get("fixed_volume_variable_upper")))
writeLines(sprintf("\\newcommand{\\%s}{%s}",names(mac),mac),file.path(out,"review17-values.tex"))
cat("PASS: generated M17 conditional examples\n")
