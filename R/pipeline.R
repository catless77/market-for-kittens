# Base-R deterministic file pipeline; execute from repository root.
read_table <- function(path) {
  if (!file.exists(path)) stop("Missing input: ", path, call. = FALSE)
  read.csv(path, stringsAsFactors = FALSE, check.names = FALSE, fileEncoding = "UTF-8")
}
require_cols <- function(d, cols, name) {
  if (!all(cols %in% names(d))) stop("missing columns in ", name, call. = FALSE)
  for (col in cols) {
    if (anyNA(d[[col]]) || (is.character(d[[col]]) && any(!nzchar(trimws(d[[col]])))))
      stop("missing value in ", name, ":", col, call. = FALSE)
  }
}
unique_col <- function(d, col) {
  if (anyDuplicated(d[[col]])) stop("duplicate key: ", col, call. = FALSE)
}
load_inputs <- function(root = ".") {
  tbl <- function(rel) read_table(file.path(root, rel))
  s <- tbl("data/sources.csv"); o <- tbl("data/observations.csv")
  h <- tbl("data/claims.csv"); a <- tbl("config/axes.csv")
  p <- tbl("config/providers.csv"); z <- tbl("config/policies.csv")
  require_cols(s, c("source_id","source_type","locator","accessed","description","scope"), "sources")
  require_cols(o, c("obs_id","source_id","locator","quantity","value","unit","period",
                    "population","evidence_class","allowed_use","qualification"), "observations")
  require_cols(h, c("hypothesis_id","claim","crit_locator","anton_locator","other_source","status",
                    "required_evidence"), "claims")
  require_cols(a, c("key","value","unit","origin","description"), "axes")
  require_cols(p, c("provider_id","origin","upfront_rub","success_fee_rub","placement","collection",
                     "discount","refund_probability","refund_fraction","delivery_cost_rub",
                     "other_variable_rub","admission","purchase","capacity","organic_score",
                     "bid_rub","subscription_rub"), "providers")
  require_cols(z, c("policy_id","origin","paid_weight","bid_scale","royalty_upfront",
                    "royalty_success","lead_pool"), "policies")
  unique_col(s,"source_id"); unique_col(o,"obs_id"); unique_col(h,"hypothesis_id")
  unique_col(p,"provider_id"); unique_col(z,"policy_id")
  if (!all(o$source_id %in% s$source_id) || !all(h$other_source %in% s$source_id))
    stop("orphaned evidence source ID", call. = FALSE)
  if (!all(h$hypothesis_id %in% sprintf("H%02d", 1:9)) || nrow(h) != 9L)
    stop("expected exact H01-H09 claim register", call. = FALSE)
  numeric_finite(o$value, "observation values"); nonneg(o$value, "observation values")
  prob(o$value[o$unit == "fraction"], "reported fractions")
  numeric_finite(a$value, "axis values")
  if (anyDuplicated(a[c("key","value")]) || !all(a$origin == "SCENARIO") ||
      !all(p$origin == "SYNTHETIC") || !all(z$origin == "SYNTHETIC"))
    stop("duplicate or mislabelled scenario inputs", call. = FALSE)
  list(sources=s, observations=o, claims=h, axes=a, providers=p, policies=z)
}
axis <- function(input, key) {
  v <- input$axes$value[input$axes$key == key]
  if (!length(v)) stop("missing scenario axis: ", key, call. = FALSE)
  v
}
obs <- function(input, id, allowed_use) {
  ix <- which(input$observations$obs_id == id)
  if (length(ix) != 1L || input$observations$allowed_use[ix] != allowed_use)
    stop("missing/incompatible observation: ", id, call. = FALSE)
  input$observations$value[ix]
}
mark <- function(d) {
  d$interpretation <- MARK
  d
}
grid <- function(...) expand.grid(..., KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
analyse <- function(input) {
  ax <- function(k) axis(input,k)
  offers <- grid(anchor_id=c("ANTON_OFFER_2026","STATS_CASES"), placement=ax("placement"),
                 coverage=ax("review_coverage"), authentic_fraction=ax("authentic_fraction"),
                 multiplicity=ax("case_multiplicity"))
  offers$reported_cases <- vapply(offers$anchor_id, function(i)
    obs(input, i, "offer_scenario_anchor"), numeric(1))
  offers <- mark(cbind(offers, implied_enrollment(offers$reported_cases, offers$placement,
                      offers$coverage, offers$authentic_fraction, offers$multiplicity)))
  reviews <- grid(complaint=ax("complaint_rate"), settlement=ax("settlement_rate"),
                  q_positive=ax("positive_publish"), verification=ax("negative_verification"))
  reviews$anchor_id <- "ANTON_NEG_SHARE"
  reviews$reported_negative_share <- obs(input,"ANTON_NEG_SHARE","negative_scenario_anchor")
  reviews$q_negative <- negative_q(reviews$complaint,reviews$settlement,reviews$verification)
  reviews$implied_dissatisfaction <- implied_dissatisfaction(reviews$reported_negative_share,
                                             reviews$q_negative,reviews$q_positive)
  reviews$reconstructed_negative_share <- published_negative_share(reviews$implied_dissatisfaction,
                                             reviews$q_negative,reviews$q_positive)
  reviews <- mark(reviews)
  tariffs <- grid(collection=ax("collection"), discount=ax("discount"))
  tariffs$upfront_id <- "CRIT_TARIFF_UP"; tariffs$contingent_id <- "CRIT_TARIFF_POST"
  tariffs$upfront_rub <- obs(input,"CRIT_TARIFF_UP","tariff_scenario_anchor")
  tariffs$contingent_rub <- obs(input,"CRIT_TARIFF_POST","tariff_scenario_anchor")
  tariffs$break_even_placement <- tariff_break_even(tariffs$upfront_rub,tariffs$contingent_rub,
                                                    tariffs$collection,tariffs$discount)
  tariffs$feasible_in_unit_interval <- tariffs$break_even_placement <= 1
  tariffs <- mark(tariffs)
  acq <- data.frame(admission=ax("admission"))
  acq$spend_rub <- obs(input,"CRIT_AD_SPEND","ad_scenario_anchor")
  acq$leads <- obs(input,"CRIT_LEADS","ad_scenario_anchor")
  acq$conversion <- obs(input,"CRIT_CONVERSION","ad_scenario_anchor")
  acq$anchor_ids <- "CRIT_AD_SPEND;CRIT_LEADS;CRIT_CONVERSION"
  acq <- mark(cbind(acq, acquisition_cost(acq$spend_rub,acq$leads,acq$admission,acq$conversion)))
  quality <- grid(salary_id=c("HABR_INTERN","HABR_JUNIOR","HABR_MIDDLE","STATS_MEDIAN_NEW",
                             "STATS_MEDIAN_ALL"), multiplier=ax("success_salary_multiple"),
                  delta_placement=ax("delta_placement"), collection=ax("collection"),
                  discount=ax("discount"), cost_premium_rub=ax("cost_premium"),
                  reputation_rub=ax("reputation_value"))
  quality$salary_reference_rub <- vapply(quality$salary_id, function(i)
    obs(input,i,"salary_scenario_anchor"), numeric(1))
  quality$assumed_success_fee_rub <- quality$salary_reference_rub * quality$multiplier
  quality$incremental_margin_rub <- incremental_quality_margin(quality$assumed_success_fee_rub,
      quality$delta_placement,quality$collection,quality$discount,quality$cost_premium_rub,
      quality$reputation_rub)
  quality <- mark(quality)
  market <- mark(do.call(rbind, lapply(seq_len(nrow(input$policies)), function(i)
    market_policy(input$providers,input$policies[i,,drop=FALSE]))))
  list(m0_observations=input$observations,m0_claims=input$claims,
       m1_offer_coverage=offers,m1_review_selection=reviews,
       m1_tariff_break_even=tariffs,m1_acquisition=acq,m1_quality_margin=quality,
       m1_market_policy=market)
}
write_analysis <- function(root=".", out="results") {
  if (file.exists(out)) {
    if (!dir.exists(out) || length(list.files(out,all.files=TRUE,no..=TRUE)))
      stop("output directory must be new or empty: ", out, call. = FALSE)
  } else if (!dir.create(out,recursive=TRUE,showWarnings=FALSE)) {
    stop("could not create output directory: ", out, call. = FALSE)
  }
  input <- load_inputs(root)
  results <- analyse(input)
  for (n in names(results))
    write.csv(results[[n]],file.path(out,paste0(n,".csv")),row.names=FALSE,fileEncoding="UTF-8")
  # Freeze exact input copies for this run, not raw private material.
  dir.create(file.path(out,"inputs"))
  rels <- c("data/sources.csv","data/observations.csv","data/claims.csv","config/axes.csv",
             "config/providers.csv","config/policies.csv")
  for (rel in rels)
    if (!file.copy(file.path(root,rel),file.path(out,"inputs",basename(rel))))
      stop("unable to copy input: ", rel, call.=FALSE)
  txt <- c("# M0\u2013M1 run summary",
    "", "Evidence and conditional sensitivity only; NO empirical prevalence, causal or fraud estimate.",
    "All M1 rows: CONDITIONAL_SCENARIO_NOT_ESTIMATE.",
    paste0("M0 records: ", nrow(results$m0_observations), " numeric source observations; ",
           nrow(results$m0_claims), " hypotheses."),
    paste0("M1 rows: ", sum(vapply(results[grepl("^m1_",names(results))],nrow,integer(1))), "."),
    "", "Read the model contract and the qualifications in the input CSVs before interpreting any row.",
    "The 2,550 and 2,602 case anchors are separate scenarios; never add them.",
    "The observed negative fraction is not the fraction of dissatisfied students.",
    "Static policy results are not an auction equilibrium or actual revenue.",
    "Salary references are from incompatible sample frames; scenario inputs only.")
  writeLines(txt,file.path(out,"SUMMARY.md"),useBytes=TRUE)
  writeLines(capture.output(sessionInfo()),file.path(out,"session-info.txt"))
  invisible(results)
}
