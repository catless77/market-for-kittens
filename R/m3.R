# M3 stochastic individual engagements; all generated data are synthetic.
M3_MARK <- "SYNTHETIC_SIMULATION_NOT_ESTIMATE"
M3_FACTORS <- c("world_id","paid_weight","royalty","job_slots","dropout_hazard","rep_feedback","audit","conduct_world")
M3_METRICS <- c("enrolled","placements","dropouts","net_diff","light_enrolled","detected","unpublished_dissatisfied","ongoing_at_intake","platform_receipts","light_placements","retained_upfront","contingent_collected")
load_m3 <- function(root=".") {
  m2 <- load_m2(root); tbl <- function(f) read_table(file.path(root,f))
  d <- tbl("config/m3-design.csv"); a <- tbl("config/m3-axes.csv"); w <- tbl("config/m3-conduct-worlds.csv"); s <- tbl("config/m3-stress.csv")
  e <- tbl("data/m3-stakeholder-evidence.csv"); k <- tbl("data/m3-stakeholder-context.csv")
  require_cols(d,c("key","value","origin","description"),"design"); require_cols(a,c("key","value","origin","description"),"axes")
  require_cols(w,c("conduct_world","intensive_risk","light_risk","origin","description"),"conduct worlds")
  require_cols(s,c("stress_id","key","value","origin","description"),"stress")
  require_cols(e,c("claim_id","source_url","retrieved","locator","value","unit","population","evidence_class","qualification"),"stakeholder")
  require_cols(k,c("claim_id","source_url","retrieved","locator","statement","qualification"),"stakeholder context")
  unique_col(d,"key"); unique_col(w,"conduct_world"); unique_col(s,"stress_id"); unique_col(e,"claim_id"); unique_col(k,"claim_id")
  numeric_finite(d$value,"design"); numeric_finite(a$value,"axes"); numeric_finite(s$value,"stress"); nonneg(e$value,"stakeholder")
  if (anyDuplicated(a[c("key","value")]) || !all(c(d$origin,a$origin,s$origin)=="SCENARIO") || !all(w$origin=="SYNTHETIC") || !all(e$evidence_class=="STAKEHOLDER_SELF_REPORT")) stop("invalid provenance")
  prob(w$intensive_risk,"conduct risk"); prob(w$light_risk,"conduct risk")
  if (!all(s$key %in% d$key)) stop("unknown stress key")
  p <- as.list(setNames(d$value,d$key)); validate_m3_params(p)
  ax <- function(key) { v <- a$value[a$key==key]; if(!length(v)) stop("missing axis: ",key); v }
  if (!all(ax("paid_weight") %in% m2_axis(m2,"paid_weight")) || !all(ax("royalty") %in% m2_axis(m2,"royalty"))) stop("M3 policy outside declared M2 axes")
  if (!identical(m2$base$providers$provider_id,c("intensive_delivery","light_delivery"))) stop("unexpected providers")
  design <- grid(world_id=m2$worlds$world_id,paid_weight=ax("paid_weight"),royalty=ax("royalty"),job_slots=ax("job_slots"),dropout_hazard=ax("dropout_hazard"),rep_feedback=ax("rep_feedback"),audit=ax("audit"),conduct_world=w$conduct_world)
  design$cell_id <- seq_len(nrow(design))
  prob(design$paid_weight,"paid weight"); prob(design$royalty,"royalty"); prob(design$dropout_hazard,"dropout hazard"); prob(design$rep_feedback,"reputation"); prob(design$audit,"audit")
  if (any(design$dropout_hazard>=1)) stop("dropout hazard must be <1"); nonneg(design$job_slots,"job slots"); if(any(design$job_slots%%1!=0)) stop("fractional job slots")
  list(m2=m2,params=p,axes=a,worlds=w,stress=s,evidence=e,context=k,design=design)
}
validate_m3_params <- function(p) {
  ints <- c("intake_months","leads","training_months","suspension_months","replicates","seed_start")
  for(k in ints) { scalar(p[[k]],k); nonneg(p[[k]],k); if(p[[k]]%%1!=0) stop("noninteger ",k) }
  if(p$intake_months<1 || p$training_months<1 || p$replicates<2) stop("invalid schedule or replication count")
  for(k in c("low_budget_share","ability_spread","satisfaction_success","satisfaction_failure","satisfaction_dropout","complaint","settlement","verification","positive_publish")) { scalar(p[[k]],k); prob(p[[k]],k) }
  for(k in c("low_budget","high_budget","reputation_prior","bid_scale","upfront_scale","success_fee_scale")) { scalar(p[[k]],k); nonneg(p[[k]],k) }
  if(p$reputation_prior<=0 || p$bid_scale<=0 || p$low_budget>p$high_budget) stop("invalid reputation or budgets")
  invisible(TRUE)
}
# Exogenous common random numbers keyed by (month, lead id, event), independent
# of branch order. Tape reused across policy cells; local RNG state restored.
m3_tape <- function(p,seed) {
  had <- exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE); if(had) old <- get(".Random.seed",envir=.GlobalEnv)
  kinds <- RNGkind(); on.exit({do.call(RNGkind,as.list(kinds)); if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv)},add=TRUE)
  RNGkind("Mersenne-Twister","Inversion","Rejection"); set.seed(seed)
  keys <- c("ability","budget","choice","admission","purchase","seat","drop","conduct","audit","match","priority","refund","collection","satisfaction","publish")
  matrix(runif(p$intake_months*p$leads*length(keys)),ncol=length(keys),dimnames=list(NULL,keys))
}
# Two eligible providers; reputation modifies organic score only; if none eligible
# all leads remain outside, no reallocation to suspended providers.
m3_visibility <- function(organic,bids,eligible,weight) {
  if(!any(eligible)) return(c(0,0))
  o <- organic*eligible; b <- bids*eligible
  if(sum(o)<=0 || (weight>0 && sum(b)<=0)) stop("invalid visibility denominator")
  (1-weight)*o/sum(o)+if(weight>0) weight*b/sum(b) else c(0,0)
}
m3_simulate <- function(input,cell,p=input$params,seed=p$seed_start,tape=NULL,keep_trace=FALSE) {
  validate_m3_params(p)
  if(!is.data.frame(cell)||nrow(cell)!=1L) stop("one design cell required")
  for(k in c("paid_weight","royalty","dropout_hazard","rep_feedback","audit")) { scalar(cell[[k]],k); prob(cell[[k]],k) }
  scalar(cell$job_slots,"job slots"); if(cell$dropout_hazard>=1 || cell$job_slots<0 || cell$job_slots%%1!=0) stop("invalid cell")
  w <- input$m2$worlds[input$m2$worlds$world_id==cell$world_id,,drop=FALSE]; cnd <- input$worlds[input$worlds$conduct_world==cell$conduct_world,,drop=FALSE]
  if(nrow(w)!=1L||nrow(cnd)!=1L) stop("unknown world")
  b <- input$m2$base$providers; b$placement <- c(w$intensive_placement,w$light_placement); b$delivery_cost_rub <- c(w$intensive_delivery_cost,w$light_delivery_cost)
  b$bid_rub <- b$bid_rub*p$bid_scale; b$upfront_rub <- b$upfront_rub*p$upfront_scale; b$success_fee_rub <- b$success_fee_rub*p$success_fee_scale
  risk <- c(cnd$intensive_risk,cnd$light_risk); if(is.null(tape)) tape <- m3_tape(p,seed)
  N <- p$intake_months*p$leads; T <- p$intake_months+p$training_months
  if(!is.matrix(tape)||!identical(colnames(tape),c("ability","budget","choice","admission","purchase","seat","drop","conduct","audit","match","priority","refund","collection","satisfaction","publish"))||nrow(tape)!=N || any(!is.finite(tape)) || any(tape<0|tape>=1)) stop("invalid random tape")
  provider <- integer(N); due <- integer(N); isdrop <- rep(FALSE,N); active <- rep(FALSE,N)
  pos <- neg <- suspended_until <- numeric(2); rows <- vector("list",T)
  tab <- function(i) tabulate(i,nbins=2L)
  for(t in seq_len(T)) {
    # Resolve before admitting: dropout, one matching opportunity, refund, review.
    old <- which(active & due==t); pr <- provider[old]; drop <- isdrop[old]
    conduct <- !drop & tape[old,"conduct"]<risk[pr]; detected <- conduct & tape[old,"audit"]<cell$audit
    pot_p <- pmin(1,b$placement[pr]*(1+ifelse(tape[old,"ability"]<.5,-p$ability_spread,p$ability_spread)))
    qualified <- !drop & !detected & tape[old,"match"]<pot_p
    candid <- which(qualified); chosen <- head(candid[order(tape[old[candid],"priority"],old[candid])],cell$job_slots)
    placed <- rep(FALSE,length(old)); placed[chosen] <- TRUE
    refund <- tape[old,"refund"]<b$refund_probability[pr]; collected <- placed & tape[old,"collection"]<b$collection[pr]
    sat <- tape[old,"satisfaction"]<ifelse(drop,p$satisfaction_dropout,ifelse(placed,p$satisfaction_success,p$satisfaction_failure))
    positive_review <- sat & tape[old,"publish"]<p$positive_publish
    negative_review <- !sat & tape[old,"publish"]<negative_q(p$complaint,p$settlement,p$verification)
    positive_n <- tab(pr[positive_review]); negative_n <- tab(pr[negative_review]); pos <- pos+positive_n; neg <- neg+negative_n
    detect_n <- tab(pr[detected]); suspended_until[detect_n>0] <- pmax(suspended_until[detect_n>0],t+p$suspension_months-1)
    active[old] <- FALSE
    refunds <- tab(pr[refund])*b$upfront_rub*b$refund_fraction; postpay <- tab(pr[collected])*b$success_fee_rub
    # Reputation is a bounded multiplier with symmetric prior; no actual rank curve.
    rep_score <- (pos+p$reputation_prior/2)/(pos+neg+p$reputation_prior)
    eligible <- t>suspended_until; visibility <- m3_visibility(b$organic_score*(1+cell$rep_feedback*(rep_score-.5)),b$bid_rub,eligible,cell$paid_weight)
    new <- integer(0); assigned <- integer(2); before_cap <- integer(2)
    if(t<=p$intake_months && p$leads>0 && any(eligible)) {
      ids <- (t-1)*p$leads+seq_len(p$leads); offer <- ifelse(tape[ids,"choice"]<visibility[1],1L,2L)
      assigned <- tab(offer); budgets <- ifelse(tape[ids,"budget"]<p$low_budget_share,p$low_budget,p$high_budget)
      pass <- eligible[offer] & budgets>=b$upfront_rub[offer] & tape[ids,"admission"]<b$admission[offer] & tape[ids,"purchase"]<b$purchase[offer]
      before_cap <- tab(offer[pass]); free <- pmax(0,pmin(b$capacity,b$capacity*p$training_months-tab(provider[active])))
      for(j in 1:2) { z <- ids[pass & offer==j]; z <- head(z[order(tape[z,"seat"],z)],free[j]); provider[z] <- j; new <- c(new,z) }
      delay <- if(cell$dropout_hazard==0) rep(Inf,length(new)) else floor(log1p(-tape[new,"drop"])/log1p(-cell$dropout_hazard))+1
      isdrop[new] <- delay<=p$training_months; due[new] <- t+pmin(delay,p$training_months); active[new] <- TRUE
    }
    enroll <- tab(provider[new]); fee <- enroll*b$upfront_rub; delivery <- enroll*(b$delivery_cost_rub+b$other_variable_rub)
    # Cash basis, no discount; upfront royalty reversed on refund. Fixed bid cost
    # even at zero paid weight (M2 convention); suspended providers pay no bids.
    subscription <- if(t<=p$intake_months) b$subscription_rub else c(0,0)
    bids <- if(t<=p$intake_months) b$bid_rub*eligible else c(0,0)
    royalty <- cell$royalty*(fee-refunds+postpay); receipts <- royalty+subscription+bids
    net <- fee-refunds+postpay-delivery-receipts
    rows[[t]] <- data.frame(month=t,provider_id=b$provider_id,assigned=assigned,pre_capacity=before_cap,enrolled=enroll,
      dropped=tab(pr[drop]),completed=tab(pr[!drop]),qualified=tab(pr[qualified]),placed=tab(pr[placed]),collected=tab(pr[collected]),
      conduct=tab(pr[conduct]),detected=detect_n,dissatisfied=tab(pr[!sat]),positive_reviews=positive_n,negative_reviews=negative_n,
      active=tab(provider[active]),suspended=as.integer(!eligible),visibility=visibility,reputation=rep_score,refund_count=tab(pr[refund]),
      upfront=fee,refund=refunds,postpay=postpay,delivery=delivery,royalty=royalty,subscription=subscription,bid=bids,platform_receipts=receipts,mentor_net=net)
  }
  tr <- do.call(rbind,rows); m3_invariants(tr,p,cell,b)
  sums <- function(k) sum(tr[[k]])
  net <- tapply(tr$mentor_net,tr$provider_id,sum); light <- tr$provider_id=="light_delivery"
  result <- data.frame(enrolled=sums("enrolled"),placements=sums("placed"),dropouts=sums("dropped"),completed=sums("completed"),net_diff=unname(net["light_delivery"]-net["intensive_delivery"]),light_enrolled=sum(tr$enrolled[light]),light_placements=sum(tr$placed[light]),intensive_net=unname(net["intensive_delivery"]),light_net=unname(net["light_delivery"]),retained_upfront=sums("upfront")-sums("refund"),contingent_collected=sums("postpay"),detected=sums("detected"),conduct=sums("conduct"),unpublished_dissatisfied=sums("dissatisfied")-sums("negative_reviews"),ongoing_at_intake=sum(tr$active[tr$month==p$intake_months]),platform_receipts=sums("platform_receipts"),mentor_net=sums("mentor_net"),positive_reviews=sums("positive_reviews"),negative_reviews=sums("negative_reviews"),unmatched_qualified=sums("qualified")-sums("placed"),unconverted_leads=N-sums("enrolled"),total_leads=N,interpretation=M3_MARK)
  list(result=result,trace=if(keep_trace) tr else NULL)
}
# Runtime invariants run on EVERY simulated world, not just fixtures.
m3_invariants <- function(tr,p,cell,b) {
  fail <- function(msg) stop("M3 invariant: ",msg,call.=FALSE)
  counts <- c("assigned","pre_capacity","enrolled","dropped","completed","qualified","placed","collected","conduct","detected","dissatisfied","positive_reviews","negative_reviews","active","refund_count")
  if(any(!is.finite(as.matrix(tr))) && FALSE) fail("nonfinite") # numeric fields checked below
  if(any(!is.finite(as.matrix(tr[vapply(tr,is.numeric,logical(1))])))) fail("nonfinite numeric")
  if(any(as.matrix(tr[counts])<0)||any(as.matrix(tr[counts])%%1!=0)) fail("count domain")
  if(any(tr$enrolled>tr$pre_capacity|tr$pre_capacity>tr$assigned|tr$placed>tr$qualified|tr$qualified>tr$completed|tr$collected>tr$placed|tr$detected>tr$conduct|tr$conduct>tr$completed)) fail("transition subset")
  resolved <- tr$dropped+tr$completed
  if(any(tr$dissatisfied>resolved|tr$negative_reviews>tr$dissatisfied|tr$positive_reviews>resolved-tr$dissatisfied|tr$refund_count>resolved)) fail("review/refund subset")
  if(any(abs(tapply(tr$visibility,tr$month,sum)-as.numeric(tapply(1-tr$suspended,tr$month,sum)>0))>1e-10)) fail("visibility conservation")
  if(any(tr$enrolled[tr$suspended==1]>0)||any(tr$visibility[tr$suspended==1]!=0)||any(tr$bid[tr$suspended==1]!=0)) fail("suspension")
  if(any(tr$enrolled[tr$month>p$intake_months]>0)||any(tr$assigned[tr$month>p$intake_months]>0)) fail("drain admission")
  if(any(tapply(tr$placed,tr$month,sum)>cell$job_slots)||any(tapply(tr$assigned,tr$month,sum)>p$leads)) fail("monthly resource")
  for(j in 1:2) { z <- tr[tr$provider_id==b$provider_id[j],]; if(any(cumsum(z$enrolled-z$dropped-z$completed)!=z$active)||tail(z$active,1)!=0||any(z$active>b$capacity[j]*p$training_months)||any(z$enrolled>b$capacity[j])) fail("population/capacity") }
  if(any(abs(tr$mentor_net+tr$platform_receipts+tr$delivery-(tr$upfront-tr$refund+tr$postpay))>1e-6)) fail("cash conservation")
  if(any(abs(tr$platform_receipts-tr$royalty-tr$subscription-tr$bid)>1e-6)||any(abs(tr$royalty-cell$royalty*(tr$upfront-tr$refund+tr$postpay))>1e-6)) fail("royalty ledger")
  invisible(TRUE)
}
# Selection arithmetic on the mentor's approximate reported snapshot, no calibration.
m3_belman <- function(input) {
  e <- input$evidence; v <- function(id) { r <- e[e$claim_id==id,,drop=FALSE]; if(nrow(r)!=1L) stop("missing claim"); r$value }
  n <- v("B_ENROL"); o <- v("B_OFFER"); live <- v("B_ONGOING"); no <- v("B_NO_OFFER"); drop <- v("B_DROPOUT"); search <- v("B_SEARCH")
  if(n<=0||search<=0||o>search||o+live+no+drop!=n) stop("reported approximate stock arithmetic changed; review rather than force reconciliation")
  data.frame(quantity=c("offers_over_all_reported_arrivals","ongoing_over_all","no_offer_over_all","dropout_over_all","offers_over_selected_searchers"),numerator=c(o,live,no,drop,o),denominator=c(n,n,n,n,search),fraction=c(o/n,live/n,no/n,drop/n,o/search),interpretation="APPROXIMATE_STAKEHOLDER_SNAPSHOT_NOT_COHORT_ESTIMATE")
}
# Summaries retain within-cell Monte Carlo error, never a market uncertainty CI.
m3_summary <- function(r,keys,metrics=M3_METRICS) {
  if(length(unique(r$seed))<2) stop("replication required")
  idx <- split(seq_len(nrow(r)),do.call(interaction,c(unname(lapply(r[keys],factor)),list(drop=TRUE,lex.order=TRUE))))
  do.call(rbind,lapply(idx,function(i) {
    if(anyDuplicated(r$seed[i])||length(i)!=length(unique(r$seed))) stop("incomplete/duplicate seed panel")
    z <- r[i,,drop=FALSE]; out <- do.call(rbind,lapply(metrics,function(k) {
      x <- z[[k]]; numeric_finite(x,k); data.frame(metric=k,mean=mean(x),sd=sd(x),mcse=sd(x)/sqrt(length(x)),minimum=min(x),maximum=max(x),replicates=length(x)) }))
    cbind(z[rep(1,nrow(out)),keys,drop=FALSE],out,interpretation=M3_MARK)
  }))
}
m3_paired <- function(r,factor,lo,hi) {
  keys <- setdiff(M3_FACTORS,factor); joint <- c(keys,"seed")
  a <- r[r[[factor]]==lo,c(joint,M3_METRICS),drop=FALSE]; b <- r[r[[factor]]==hi,c(joint,M3_METRICS),drop=FALSE]
  if(!nrow(a)||anyDuplicated(a[joint])||anyDuplicated(b[joint])) stop("invalid contrast cells")
  z <- merge(a,b,by=joint,suffixes=c("_lo","_hi")); if(nrow(z)!=nrow(a)||nrow(z)!=nrow(b)) stop("unpaired cells")
  for(k in M3_METRICS) z[[k]] <- z[[paste0(k,"_hi")]]-z[[paste0(k,"_lo")]]
  out <- m3_summary(z,keys); out$contrast <- factor; out$low <- lo; out$high <- hi; out
}
m3_sensitivity <- function(r) {
  # Cell means and independent finite Cartesian design. Replicate noise contributes
  # residual estimation error; no distribution assigned to real-world parameters.
  cell <- aggregate(r[M3_METRICS],r[M3_FACTORS],mean)
  if(nrow(cell)!=prod(vapply(cell[M3_FACTORS],function(x) length(unique(x)),integer(1)))) stop("incomplete design")
  do.call(rbind,lapply(M3_METRICS,function(k) {
    if(all(cell[[k]]==cell[[k]][1])) return(data.frame(model_id="M3",outcome=k,factor=M3_FACTORS,first_order=NA_real_,total_order=NA_real_,design_rows=nrow(cell),weighting=M2_DESIGN,interpretation=M3_MARK,status="CONSTANT_OUTCOME_UNDEFINED"))
    t <- design_sensitivity(cell,M3_FACTORS,k,"M3"); t$interpretation <- M3_MARK; t$status <- "FINITE_DESIGN_CELL_MEAN"; t
  }))
}
run_m3_design <- function(input,progress=FALSE) {
  p <- input$params; seeds <- p$seed_start+seq_len(p$replicates)-1L; tape <- lapply(seeds,function(s) m3_tape(p,s))
  d <- input$design; runs <- vector("list",nrow(d)*length(seeds)); traces <- list(); n <- 0L
  for(i in seq_len(nrow(d))) {
    for(j in seq_along(seeds)) {
      keep <- j==1 && i %in% c(1,nrow(d)); z <- m3_simulate(input,d[i,,drop=FALSE],p,seeds[j],tape[[j]],keep)
      n <- n+1L; runs[[n]] <- cbind(d[i,,drop=FALSE],seed=seeds[j],z$result)
      if(keep) traces[[length(traces)+1L]] <- cbind(cell_id=d$cell_id[i],seed=seeds[j],z$trace,interpretation=M3_MARK)
    }
    if(progress && i%%48==0) cat("M3 cells complete:",i,"/",nrow(d),"\n")
  }
  r <- do.call(rbind,runs); summary <- m3_summary(r,c("cell_id",M3_FACTORS)); sens <- m3_sensitivity(r)
  contrasts <- list(paid=m3_paired(r,"paid_weight",0,1),audit=m3_paired(r,"audit",0,.5))
  list(runs=r,summary=summary,sensitivity=sens,contrasts=contrasts,traces=do.call(rbind,traces))
}
# OAT stress on a fixed, declared cell, same seeds as main design; not Sobol shares.
run_m3_stress <- function(input) {
  d <- input$design; ix <- which(d$world_id=="strong_training_return" & d$paid_weight==.5 & d$royalty==.25 & d$job_slots==3 & d$dropout_hazard==.12 & d$rep_feedback==1 & d$audit==.5 & d$conduct_world=="equal")
  if(length(ix)!=1) stop("missing stress reference cell")
  rows <- list(); seeds <- input$params$seed_start+seq_len(input$params$replicates)-1L
  for(i in seq_len(nrow(input$stress))) for(seed in seeds) {
    p <- input$params; s <- input$stress[i,]; p[[s$key]] <- s$value
    z <- m3_simulate(input,d[ix,,drop=FALSE],p,seed)
    rows[[length(rows)+1L]] <- cbind(stress_id=s$stress_id,key=s$key,value=s$value,seed=seed,z$result)
  }
  r <- do.call(rbind,rows); m3_summary(r,c("stress_id","key","value"))
}
write_m3 <- function(root=".",out="results-m3",progress=TRUE) {
  if(file.exists(out)) { if(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))) stop("output directory must be new or empty") }
  else if(!dir.create(out,recursive=TRUE,showWarnings=FALSE)) stop("cannot create output")
  x <- load_m3(root); z <- run_m3_design(x,progress); stress <- run_m3_stress(x)
  tables <- list(m3_runs=z$runs,m3_cell_summary=z$summary,m3_sensitivity=z$sensitivity,m3_paired_paid=z$contrasts$paid,m3_paired_audit=z$contrasts$audit,m3_trace_examples=z$traces,m3_stress_summary=stress,m3_stakeholder_arithmetic=m3_belman(x),m3_stakeholder_evidence=x$evidence,m3_stakeholder_context=x$context)
  for(k in names(tables)) write.csv(tables[[k]],file.path(out,paste0(k,".csv")),row.names=FALSE,fileEncoding="UTF-8")
  rel <- c("data/sources.csv","data/observations.csv","data/claims.csv","config/axes.csv","config/providers.csv","config/policies.csv","data/industry-benchmarks.csv","data/industry-context.csv","config/m2-axes.csv","config/parameter-provenance.csv","config/m2-provider-worlds.csv","config/m3-design.csv","config/m3-axes.csv","config/m3-conduct-worlds.csv","config/m3-stress.csv","data/m3-stakeholder-evidence.csv","data/m3-stakeholder-context.csv")
  dir.create(file.path(out,"inputs")); for(f in rel) if(!file.copy(file.path(root,f),file.path(out,"inputs",basename(f)))) stop("input copy failed")
  writeLines(c("# M3 dynamic synthetic market", "NO empirical calibration, causal or prevalence estimate.",paste("Design cells:",nrow(x$design)),paste("Replicates per cell:",x$params$replicates),paste("Main simulations:",nrow(z$runs)),paste("OAT stress runs:",nrow(x$stress)*x$params$replicates),"MCSE measures simulation noise only. Reported mentor snapshot not used as calibration; no translation of HH indices to job odds.","All cohorts drained; ongoing at intake snapshot separately recorded."),file.path(out,"SUMMARY.md"))
  writeLines(capture.output(sessionInfo()),file.path(out,"session-info.txt")); invisible(tables)
}
