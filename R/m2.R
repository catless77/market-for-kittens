# M2 deterministic public-evidence constraints; no statistical fit or probability weights.
M2_DESIGN <- "EQUAL_WEIGHT_FINITE_DESIGN_NOT_PROBABILITY"
load_m2 <- function(root=".") {
  base <- load_inputs(root)
  tbl <- function(rel) read_table(file.path(root,rel))
  b <- tbl("data/industry-benchmarks.csv"); k <- tbl("data/industry-context.csv")
  a <- tbl("config/m2-axes.csv"); pr <- tbl("config/parameter-provenance.csv"); w <- tbl("config/m2-provider-worlds.csv")
  require_cols(b,c("benchmark_id","source_id","source_url","source_locator","retrieved","period","population","measure","value","unit","evidence_class","allowed_use","qualification"),"benchmarks")
  require_cols(k,c("context_id","source_url","source_locator","retrieved","period","population","observation","qualification"),"context")
  require_cols(a,c("key","value","unit","origin","description"),"M2 axes")
  require_cols(pr,c("parameter_id","evidence_class","source_or_config","permitted_use","uncertainty"),"provenance")
  unique_col(b,"benchmark_id"); unique_col(k,"context_id"); unique_col(pr,"parameter_id")
  require_cols(w,c("world_id","origin","intensive_placement","intensive_delivery_cost","light_placement","light_delivery_cost","description"),"provider worlds")
  unique_col(w,"world_id"); if (!all(w$origin=="SYNTHETIC")) stop("provider worlds must be synthetic")
  prob(w$intensive_placement,"intensive p"); prob(w$light_placement,"light p"); nonneg(w$intensive_delivery_cost,"intensive cost"); nonneg(w$light_delivery_cost,"light cost")
  nonneg(b$value,"benchmark values"); numeric_finite(a$value,"M2 axis values")
  if (!all(a$origin=="SCENARIO") || anyDuplicated(a[c("key","value")])) stop("invalid M2 axes")
  if (!all(b$allowed_use %in% c("competition_context","context_only","nominal_fee_scenario","comparator_selection_only"))) stop("unknown benchmark use")
  if (!all(b$evidence_class %in% c("EXTERNAL_PRIMARY","EXTERNAL_SECONDARY","EXTERNAL_PROVIDER_REPORTED"))) stop("unknown evidence class")
  if (!all(grepl("^https://",c(b$source_url,k$source_url)))) stop("non-public benchmark URL")
  prob(b$value[b$unit=="fraction"],"benchmark fractions")
  if (!all(b$unit[b$allowed_use=="nominal_fee_scenario"]=="RUB_month_reported")) stop("invalid salary benchmark unit")
  if (!all(b$unit[b$allowed_use=="competition_context"]=="ratio")) stop("invalid competition unit")
  if (!all(b$unit[b$allowed_use=="comparator_selection_only"]=="fraction")) stop("invalid comparator unit")
  list(base=base,benchmarks=b,context=k,axes=a,provenance=pr,worlds=w)
}
m2_axis <- function(input,key) { v <- input$axes$value[input$axes$key==key]; if (!length(v)) stop("missing M2 axis: ",key); v }
benchmark <- function(input,id,use,unit) {
  v <- input$benchmarks[input$benchmarks$benchmark_id==id,,drop=FALSE]
  if (nrow(v)!=1L || v$allowed_use!=use || v$unit!=unit) stop("incompatible benchmark: ",id)
  v$value
}
# P required under hypothetical same-cohort accounting, not an actual cohort estimate.
required_p <- function(reports,stock,active_factor,throughput,coverage,authentic,multiplicity) {
  compatible(reports,stock,active_factor,throughput,coverage,authentic,multiplicity)
  nonneg(reports,"reports"); positive(stock,"stock"); positive(active_factor,"active factor")
  positive(throughput,"throughput"); prob(coverage,"coverage"); positive(coverage,"coverage")
  prob(authentic,"authentic"); positive(multiplicity,"multiplicity")
  if (any(multiplicity<1)) stop("multiplicity < 1")
  n <- stock*active_factor*throughput
  p <- reports*authentic/(n*coverage*multiplicity)
  data.frame(hypothetical_enrollments=n,required_placement=p,probability_domain_compatible=p<=1,
             accounting_status=ifelse(p<=1,"COMPATIBLE_CONDITIONAL","INCOMPATIBLE_CONDITIONAL"))
}
mixture_bounds <- function(selected_share,conditional_success) {
  compatible(selected_share,conditional_success); prob(selected_share,"selected share"); prob(conditional_success,"conditional success")
  data.frame(lower=selected_share*conditional_success,upper=selected_share*conditional_success+1-selected_share)
}
review_ratio <- function(reported_negative,target_d) {
  compatible(reported_negative,target_d); prob(reported_negative,"negative share"); prob(target_d,"target dissatisfaction")
  if (any(reported_negative>=1 | target_d<=0 | target_d>=1)) stop("interior target and non-unit negative share required")
  reported_negative*(1-target_d)/(target_d*(1-reported_negative))
}
quality_threshold <- function(fee,collection,discount,royalty,cost,reputation) {
  compatible(fee,collection,discount,royalty,cost,reputation)
  positive(fee,"fee"); prob(collection,"collection"); positive(collection,"collection")
  prob(discount,"discount"); positive(discount,"discount"); prob(royalty,"royalty")
  if (any(royalty>=1)) stop("royalty must be below 1")
  nonneg(cost,"cost"); nonneg(reputation,"reputation")
  t <- (cost-reputation)/(fee*collection*discount*(1-royalty))
  data.frame(delta_placement_break_even=t,threshold_status=ifelse(t<0,"ALREADY_POSITIVE_AT_ZERO",ifelse(t==0,"ZERO_BREAK_EVEN",ifelse(t>=1,"NO_STRICT_GAIN_WITHIN_UNIT_INTERVAL","INTERIOR_BREAK_EVEN"))))
}
# Exact first and total variance shares over a complete, balanced factorial design.
design_sensitivity <- function(d,factors,outcome,model_id) {
  if (!length(factors) || anyDuplicated(factors) || outcome %in% factors || !all(c(factors,outcome) %in% names(d))) stop("invalid sensitivity schema")
  y <- d[[outcome]]; numeric_finite(y,"sensitivity outcome")
  levels <- vapply(d[factors],function(x) length(unique(x)),integer(1))
  if (anyNA(d[factors]) || anyDuplicated(d[factors]) || nrow(d)!=prod(levels)) stop("not a complete factorial grid")
  pv <- function(x) mean((x-mean(x))^2)
  variance <- pv(y); if (variance<=0) stop("constant sensitivity outcome")
  group_mean <- function(keys) {
    if (!length(keys)) return(rep(mean(y),length(y)))
    groups <- do.call(interaction,c(unname(lapply(d[keys],factor)),list(drop=TRUE,lex.order=TRUE)))
    ave(y,groups,FUN=mean)
  }
  do.call(rbind,lapply(factors,function(f) data.frame(model_id=model_id,outcome=outcome,factor=f,
    first_order=pv(group_mean(f))/variance,total_order=1-pv(group_mean(setdiff(factors,f)))/variance,
    design_rows=nrow(d),weighting=M2_DESIGN,interpretation=MARK)))
}
visibility_tie <- function(organic,bids) {
  if (length(organic)!=2L || length(bids)!=2L) stop("two providers required")
  nonneg(organic,"organic"); nonneg(bids,"bids"); positive(sum(organic),"total organic"); positive(sum(bids),"total bids")
  a <- diff(organic/sum(organic)); z <- diff(bids/sum(bids))
  if (a==z) return(data.frame(organic_difference=a,paid_difference=z,threshold=NA_real_,status=ifelse(a==0,"TIE_ALL_WEIGHTS","NO_TIE")))
  w <- -a/(z-a)
  data.frame(organic_difference=a,paid_difference=z,threshold=w,status=ifelse(w>=0 & w<=1,"TIE_IN_UNIT_INTERVAL","NO_TIE"))
}
sign_summary <- function(x,model_id,quantity) {
  numeric_finite(x,"summary values")
  data.frame(model_id=model_id,quantity=quantity,n=length(x),min=min(x),max=max(x),negative=sum(x<0),zero=sum(x==0),positive=sum(x>0),interpretation=MARK)
}
analyse_m2 <- function(input) {
  b <- input$base; a <- function(k) axis(b,k); z <- function(k) m2_axis(input,k); o <- function(i,u) obs(b,i,u)
  m1 <- analyse(b)
  cap <- grid(active_factor=z("active_factor"),throughput=z("throughput"),coverage=a("review_coverage"),authenticity=a("authentic_fraction"),multiplicity=a("case_multiplicity"))
  cap$anchor_id <- "ANTON_OFFER_2026"; cap$catalogue_id <- "CAT_COUNT"; cap$cohort_alignment <- "HYPOTHETICAL_SAME_COHORT"
  cap$reported_cases <- o("ANTON_OFFER_2026","offer_scenario_anchor"); cap$catalogue_stock <- o("CAT_COUNT","context_only")
  cap <- cbind(cap,required_p(cap$reported_cases,cap$catalogue_stock,cap$active_factor,cap$throughput,cap$coverage,cap$authenticity,cap$multiplicity))
  cap$stationary_typical <- cap$active_factor==1 & cap$throughput>=o("MENTOR_THROUGHPUT_LOW","context_only") & cap$throughput<=o("MENTOR_THROUGHPUT_HIGH","context_only")
  cap$compatible_operator_opinion <- cap$probability_domain_compatible & cap$required_placement>=o("ANTON_P_LOW","scenario_context") & cap$required_placement<=o("ANTON_P_HIGH","scenario_context")
  cap <- mark(cap)
  sub <- function(d,id) data.frame(subset=id,scenario_rows=nrow(d),domain_compatible=sum(d$probability_domain_compatible),domain_incompatible=sum(!d$probability_domain_compatible),opinion_compatible=sum(d$compatible_operator_opinion),min_required_p=min(d$required_placement),max_required_p=max(d$required_placement),interpretation=MARK)
  caps <- rbind(sub(cap,"expanded_stress"),sub(cap[cap$stationary_typical,,drop=FALSE],"stationary_typical_hypothesis"))
  comp <- data.frame(benchmark_id="YP_EMP_6M",selected_share=z("comparator_selected_share"),conditional_success=benchmark(input,"YP_EMP_6M","comparator_selection_only","fraction"))
  comp <- mark(cbind(comp,mixture_bounds(comp$selected_share,comp$conditional_success))); comp$scope <- "COMPARATOR_ONLY_NO_2R_TRANSFER"
  review <- data.frame(anchor_id="ANTON_NEG_SHARE",reported_negative_share=o("ANTON_NEG_SHARE","negative_scenario_anchor"),target_dissatisfaction=z("target_dissatisfaction"))
  review$required_negative_to_positive_publication_ratio <- review_ratio(review$reported_negative_share,review$target_dissatisfaction); review <- mark(review)
  tariff <- data.frame(upfront_id="CRIT_TARIFF_UP",contingent_id="CRIT_TARIFF_POST",placement=a("placement"))
  tariff$required_collection_times_discount <- tariff_break_even(o("CRIT_TARIFF_UP","tariff_scenario_anchor"),o("CRIT_TARIFF_POST","tariff_scenario_anchor"),1,tariff$placement)
  tariff$possible_in_unit_interval <- tariff$required_collection_times_discount<=1; tariff <- mark(tariff)
  sal <- input$benchmarks$benchmark_id[input$benchmarks$allowed_use=="nominal_fee_scenario"]
  q <- grid(salary_id=sal,multiplier=a("success_salary_multiple"),delta_p=a("delta_placement"),collection=a("collection"),discount=a("discount"),cost=a("cost_premium"),reputation=a("reputation_value"),royalty=z("royalty"))
  q$nominal_reference_rub <- vapply(q$salary_id,function(i) benchmark(input,i,"nominal_fee_scenario","RUB_month_reported"),numeric(1))
  q$assumed_fee_rub <- q$nominal_reference_rub*q$multiplier
  q <- cbind(q,quality_threshold(q$assumed_fee_rub,q$collection,q$discount,q$royalty,q$cost,q$reputation))
  q$incremental_margin_rub <- incremental_quality_margin(q$assumed_fee_rub,q$delta_p,q$collection,q$discount,q$cost,q$reputation,q$royalty); q <- mark(q)
  pols <- grid(world_id=input$worlds$world_id,paid_weight=z("paid_weight"),royalty=z("royalty")); providers <- b$providers
  if (!identical(providers$provider_id,c("intensive_delivery","light_delivery"))) stop("expected ordered synthetic providers")
  rank <- do.call(rbind,lapply(seq_len(nrow(pols)),function(i) {
    p <- pols[i,]; policy <- data.frame(policy_id=paste0("m2_",i),paid_weight=p$paid_weight,bid_scale=1,royalty_upfront=p$royalty,royalty_success=p$royalty,lead_pool=100)
    w <- input$worlds[input$worlds$world_id==p$world_id,,drop=FALSE]
    actual <- providers; actual$placement <- c(w$intensive_placement,w$light_placement); actual$delivery_cost_rub <- c(w$intensive_delivery_cost,w$light_delivery_cost)
    rr <- market_policy(actual,policy)
    data.frame(world_id=p$world_id,paid_weight=p$paid_weight,royalty=p$royalty,intensive_visibility=rr$visibility_share[1],light_visibility=rr$visibility_share[2],light_minus_intensive_visibility=diff(rr$visibility_share),intensive_customers=rr$expected_customers[1],light_customers=rr$expected_customers[2],intensive_net_rub=rr$cohort_net_contribution_pv_rub[1],light_net_rub=rr$cohort_net_contribution_pv_rub[2],light_minus_intensive_net_rub=diff(rr$cohort_net_contribution_pv_rub))
  })); rank <- mark(rank)
  tie <- mark(visibility_tie(providers$organic_score,providers$bid_rub))
  brackets <- do.call(rbind,lapply(split(rank,list(rank$world_id,rank$royalty),drop=TRUE),function(d) {
    d <- d[order(d$paid_weight),]; j <- which(head(d$light_minus_intensive_net_rub,-1)*tail(d$light_minus_intensive_net_rub,-1)<0); zz <- which(d$light_minus_intensive_net_rub==0)
    out <- rbind(data.frame(world_id=rep(d$world_id[1],length(j)),royalty=rep(d$royalty[1],length(j)),lower_weight=d$paid_weight[j],upper_weight=d$paid_weight[j+1L],status=rep("SIGN_CHANGE_BRACKET",length(j))),data.frame(world_id=rep(d$world_id[1],length(zz)),royalty=rep(d$royalty[1],length(zz)),lower_weight=d$paid_weight[zz],upper_weight=d$paid_weight[zz],status=rep("EXACT_GRID_TIE",length(zz))))
    if (!nrow(out)) out <- data.frame(world_id=d$world_id[1],royalty=d$royalty[1],lower_weight=NA_real_,upper_weight=NA_real_,status="NO_GRID_SIGN_CHANGE_OR_TIE")
    out
  }))
  sens <- rbind(design_sensitivity(cap,c("active_factor","throughput","coverage","authenticity","multiplicity"),"required_placement","capacity"),design_sensitivity(m1$m1_review_selection,c("complaint","settlement","q_positive","verification"),"implied_dissatisfaction","review"),design_sensitivity(q,c("salary_id","multiplier","delta_p","collection","discount","cost","reputation","royalty"),"incremental_margin_rub","quality"),design_sensitivity(rank,c("world_id","paid_weight","royalty"),"light_minus_intensive_net_rub","ranking"))
  signs <- rbind(sign_summary(q$incremental_margin_rub,"quality","incremental_margin_rub"),sign_summary(rank$light_minus_intensive_net_rub,"ranking","light_minus_intensive_net_rub"))
  list(m2_industry_benchmarks=input$benchmarks,m2_industry_context=input$context,m2_parameter_provenance=input$provenance,m2_capacity_constraints=cap,m2_capacity_summary=caps,m2_comparator_bounds=comp,m2_review_tipping=review,m2_tariff_tipping=tariff,m2_quality_tipping=q,m2_ranking_sweep=rank,m2_visibility_tie=tie,m2_margin_brackets=mark(brackets),m2_sensitivity=sens,m2_sign_summary=signs)
}
write_m2 <- function(root=".",out="results-m2") {
  if (file.exists(out)) { if (!dir.exists(out) || length(list.files(out,all.files=TRUE,no..=TRUE))) stop("output directory must be new or empty") }
  else if (!dir.create(out,recursive=TRUE,showWarnings=FALSE)) stop("cannot create output directory")
  x <- load_m2(root); r <- analyse_m2(x)
  for (n in names(r)) write.csv(r[[n]],file.path(out,paste0(n,".csv")),row.names=FALSE,fileEncoding="UTF-8")
  rel <- c("data/sources.csv","data/observations.csv","data/claims.csv","config/axes.csv","config/providers.csv","config/policies.csv","data/industry-benchmarks.csv","data/industry-context.csv","config/m2-axes.csv","config/parameter-provenance.csv","config/m2-provider-worlds.csv")
  dir.create(file.path(out,"inputs"))
  for (f in rel) if (!file.copy(file.path(root,f),file.path(out,"inputs",basename(f)))) stop("input snapshot copy failed")
  writeLines(c("# M2 public evidence constraints","No empirical fit, causal effect, or prevalence inference.","Rows and min/max describe a finite equal-weight scenario design, not uncertainty probabilities or confidence intervals.","Capacity calculations require hypothetical same-cohort attribution and hypothetical annual throughput; no sum with STATS_CASES.","External competition ratios are context only. Comparator bounds are not transferred to 2R.",paste("Numeric external benchmark rows:",nrow(x$benchmarks)),paste("Capacity scenarios:",nrow(r$m2_capacity_constraints)),paste("Quality scenarios:",nrow(r$m2_quality_tipping)),paste("Ranking scenarios:",nrow(r$m2_ranking_sweep)),"See individual output labels and M2 model contract."),file.path(out,"SUMMARY.md"))
  writeLines(capture.output(sessionInfo()),file.path(out,"session-info.txt")); invisible(r)
}
