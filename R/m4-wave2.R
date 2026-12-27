# Wave 2 public evidence: no calibration or change to M4 dynamic core.
W2_MARK <- "CONDITIONAL_NOMINAL_CHARGE_NOT_EXPECTED_PAYMENT_OR_CONTRACT_ADVICE"
W2_FILES <- c("m4-wave2-sources.csv","m4-wave2-tariffs.csv","m4-wave2-claims.csv","m4-wave2-observations.csv")
w2_read <- function(root=".") {
  tables <- lapply(file.path(root,"data",W2_FILES),function(f)
    read.csv(f,stringsAsFactors=FALSE,na.strings=c("","NA"),check.names=FALSE))
  names(tables) <- c("sources","tariffs","claims","observations")
  w2_validate(tables); tables
}
w2_rates <- function(schedule) {
  if(is.na(schedule)) return(numeric())
  as.numeric(strsplit(schedule,";",fixed=TRUE)[[1]])
}
w2_validate <- function(x) {
  s <- x$sources; t <- x$tariffs; c <- x$claims; o <- x$observations
  fail <- function(msg) stop("wave2 validation: ",msg,call.=FALSE)
  unique_key <- function(d,k) !anyNA(d[[k]]) && !anyDuplicated(d[[k]]) && all(nzchar(d[[k]]))
  if(!unique_key(s,"source_id") || !unique_key(s,"requested_url") || !unique_key(t,"tariff_id") ||
     !unique_key(c,"claim_id") || !unique_key(o,"observation_id")) fail("keys")
  if(!identical(sort(s$source_id),sprintf("C%02d",9:23))) fail("source coverage")
  for(d in list(t,c,o)) if(anyNA(d$source_id)||!all(d$source_id %in% s$source_id)) fail("source join")
  if(!all(s$tariff_status %in% c("complete","missing","partial","complete_cached"))) fail("source tariff status")
  if(!all(t$status %in% c("advertised","dated_offer","cached_unconfirmed","mixed_currency_unresolved","starting_price_only"))) fail("row status")
  if(!all(t$fee_currency %in% c("RUB","USD"))) fail("fee currency")
  if(!all(t$postpay_kind %in% c("earned_salary","offer_multiple","salary_delta_multiple","none","unknown"))) fail("kind")
  if(!all(t$job_loss %in% c("unknown","pause_resume","pause_recalculate_credit","not_applicable"))) fail("job loss")
  # Missing sources may not acquire tariff rows. Incomplete starting prices must not be interpreted as upfront.
  if(any(t$source_id %in% s$source_id[s$tariff_status=="missing"])) fail("imputed missing tariff")
  if(!setequal(unique(t$source_id),s$source_id[s$tariff_status!="missing"])) fail("tariff coverage")
  if(!all(t$status[t$source_id %in% s$source_id[s$tariff_status=="partial"]]=="starting_price_only") ||
     !all(t$status[t$source_id %in% s$source_id[s$tariff_status=="complete_cached"]]=="cached_unconfirmed")) fail("source/row admissibility")
  finite_nonneg <- function(v) all(is.finite(v)&v>=0)
  for(i in seq_len(nrow(t))) {
    z <- t[i,]; rate <- w2_rates(z$rate_schedule)
    if(z$status=="starting_price_only") {
      if(!is.finite(z$advertised_price_floor)||z$advertised_price_floor<=0 ||
         !all(is.na(z[c("upfront","recurring_fee","recurring_months","total_multiple","rate_schedule","parts_min","parts_max")])) ||
         z$postpay_kind!="unknown"||z$salary_basis!="unknown") fail("partial price treated as contract")
      next
    }
    if(!is.na(z$advertised_price_floor)||!finite_nonneg(c(z$upfront,z$recurring_fee,z$total_multiple))) fail("known formula")
    if(!(is.na(z$recurring_months)&&z$recurring_fee>0) &&
       (!finite_nonneg(z$recurring_months)||z$recurring_months%%1!=0 ||
        ((z$recurring_fee==0)!=(z$recurring_months==0)))) fail("recurring schedule")
    if(z$postpay_kind=="unknown"||z$salary_basis=="unknown") fail("unknown formula")
    if((z$salary_basis=="foreign_salary_currency_unspecified")!=(z$status=="mixed_currency_unresolved")) fail("mixed currency status")
    if((z$postpay_kind=="none")!=(z$total_multiple==0)|| (z$salary_basis=="none")!=(z$postpay_kind=="none")) fail("zero postpayment")
    if((z$postpay_kind=="salary_delta_multiple")!=(z$salary_basis=="net_fixed_salary_increase")) fail("increment basis")
    if(length(rate) && (!finite_nonneg(rate)||any(rate>1)||abs(sum(rate)-z$total_multiple)>1e-8 ||
       is.na(z$parts_min)||is.na(z$parts_max)||length(rate)!=z$parts_min||length(rate)!=z$parts_max)) fail("rate schedule")
    if(z$postpay_kind=="earned_salary"&&!length(rate)) fail("missing earned schedule")
    if(z$postpay_kind=="none" && (length(rate)||z$parts_min!=0||z$parts_max!=0)) fail("flat payment")
    if(xor(is.na(z$parts_min),is.na(z$parts_max)) || (!is.na(z$parts_min) &&
       (!finite_nonneg(c(z$parts_min,z$parts_max))||z$parts_min>z$parts_max||any(c(z$parts_min,z$parts_max)%%1!=0)))) fail("parts")
  }
  if(any(!is.finite(c$value)|c$value<0) || any(c$value[c$unit=="fraction"]>1)) fail("claim bounds")
  if(anyNA(c$qualification)||anyNA(o$restriction)) fail("evidence caveat")
  invisible(TRUE)
}
w2_nominal <- function(x) {
  w2_validate(x); t <- x$tariffs
  excluded <- t[!t$status %in% c("advertised","dated_offer"),]
  keep <- t[t$status %in% c("advertised","dated_offer"),]
  rows <- lapply(seq_len(nrow(keep)),function(i) {
    z <- keep[i,]
    salary <- if(z$postpay_kind=="none") NA_real_ else if(z$fee_currency=="RUB") c(200000,300000,400000) else c(4000,6000,8000)
    prior <- if(z$postpay_kind=="salary_delta_multiple") c(100000,200000,300000) else NA_real_
    months <- if(is.na(z$recurring_months)) c(3,6) else z$recurring_months
    g <- expand.grid(salary_base=salary,prior_salary=prior,fee_months=months)
    base <- if(z$postpay_kind=="none") rep(0,nrow(g)) else if(z$postpay_kind=="salary_delta_multiple") pmax(0,g$salary_base-g$prior_salary) else g$salary_base
    postpay <- if(z$postpay_kind=="earned_salary") vapply(base,function(b)sum(w2_rates(z$rate_schedule)*b),numeric(1)) else z$total_multiple*base
    data.frame(z[rep(1,nrow(g)),],g,contingent_base=base,nominal_contingent=postpay,
       nominal_noncontingent=z$upfront+z$recurring_fee*g$fee_months,
       nominal_total=round(z$upfront+z$recurring_fee*g$fee_months+postpay,8),
       currency_scenario=if(z$fee_currency=="USD")"HYPOTHETICAL_USD_INCOME_NO_FX" else "HYPOTHETICAL_RUB_BASE_NO_FX",
       interpretation=W2_MARK,row.names=NULL)
  })
  scenarios <- do.call(rbind,rows); rownames(scenarios)<-NULL
  stopifnot(all(is.finite(scenarios$nominal_total)),all(scenarios$nominal_total>=0),
            !any(scenarios$tariff_id %in% excluded$tariff_id),
            setequal(unique(scenarios$tariff_id),keep$tariff_id))
  list(scenarios=scenarios,excluded=excluded)
}
w2_write <- function(root=".",out="results-m4-wave2") {
  if(file.exists(out)&&(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))))stop("output directory must be new or empty")
  x<-w2_read(root); z<-w2_nominal(x)
  if(!dir.exists(out)&&!dir.create(out,recursive=TRUE)) stop("cannot create output")
  write.csv(z$scenarios,file.path(out,"nominal_scenarios.csv"),row.names=FALSE)
  write.csv(z$excluded,file.path(out,"excluded_tariffs.csv"),row.names=FALSE)
  stopifnot(all(file.copy(file.path(root,"data",W2_FILES),out)))
  counts <- c(sources=nrow(x$sources),tariff_rows=nrow(x$tariffs),nominal_eligible=length(unique(z$scenarios$tariff_id)),
              excluded=nrow(z$excluded),scenarios=nrow(z$scenarios),claims=nrow(x$claims),observations=nrow(x$observations))
  writeLines(c(W2_MARK,paste(names(counts),counts,sep=": "),"Not a representative sampling frame. No wage estimation, calibration, FX conversion, payment forecast or conduct classification of providers."),file.path(out,"SUMMARY.txt"))
  invisible(counts)
}
