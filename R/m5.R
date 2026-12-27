# M5: conditional specialty membership markets; NOT an estimated platform census.
M5_MARK <- "SYNTHETIC_CONDITIONAL_NOT_PLATFORM_ESTIMATE"
m5_csv <- function(root, name) read.csv(file.path(root,"data",name),stringsAsFactors=FALSE,na.strings=c("","NA"),check.names=FALSE)
m5_grade <- function(s) {
  ifelse(grepl("student",s),"student",
    ifelse(grepl("no_experience|beginner|no_commercial|manual_middle|manual_senior",s),"beginner",
      ifelse(grepl("switch",s),"switch",
        ifelse(grepl("experienced|growth|senior",s),"experienced","all"))))
}
m5_read <- function(root=".") {
  b <- m5_csv(root,"m3-advertised-tariffs.csv")
  a <- m5_csv(root,"m4-comparator-tariffs.csv")
  w <- m5_csv(root,"m4-wave2-tariffs.csv")
  p <- m5_csv(root,"m5-profile-tariffs.csv")
  s <- rbind(
    m5_csv(root,"m4-comparator-sources.csv")[c("source_id","url")],
    setNames(m5_csv(root,"m4-wave2-sources.csv")[c("source_id","requested_url")],c("source_id","url")))
  make <- function(id,provider,origin,url,markets,segment,product,currency,upfront,monthly,months,kind,basis,multiple,rates,lo,hi,loss,status,floor=NA_real_) {
    data.frame(tariff_id=id,provider=provider,origin=origin,url=url,markets=markets,segment=segment,
      grade=m5_grade(segment),product=product,currency=currency,upfront=upfront,monthly=monthly,
      months=months,kind=kind,basis=basis,multiple=multiple,rates=rates,parts_min=lo,parts_max=hi,
      loss=loss,status=status,floor=floor,stringsAsFactors=FALSE)
  }
  bseg <- ifelse(b$target=="prior experience","experienced","beginner")
  bb <- make(b$tariff_id,"B","M3",b$source_url,"GO",bseg,"mentoring","RUB",b$upfront_rub,0,0,
    "earned_salary","unspecified",b$rate_each_salary*b$number_salaries,
    mapply(function(r,n)paste(rep(r,n),collapse=";"),b$rate_each_salary,b$number_salaries),
    b$number_salaries,b$number_salaries,"unknown","advertised")
  am <- ifelse(a$source_id=="C01","DA",ifelse(a$source_id=="C02",ifelse(grepl("^ml",a$segment),"ML","DA"),
      ifelse(a$source_id=="C07","1C","ML")))
  aa <- make(a$tariff_id,a$source_id,"M4",s$url[match(a$source_id,s$source_id)],am,a$segment,
    ifelse(a$segment=="self_study","self_study","mentoring"),"RUB",a$upfront_rub,a$monthly_rub,
    ifelse(a$monthly_rub>0,NA,0),ifelse(a$total_salary_multiple==0,"none","offer_multiple"),
    a$salary_basis,a$total_salary_multiple,NA_character_,a$term_months_min,a$term_months_max,"unknown",a$status)
  map <- c(C09="ML",C11="QA",C12="AQA",C13="GO",C15="GO",C16="GO;SA",C17="REMOTE",
    C18="DEV",C19="DEV",C20="SA;BA",C21="1C",C22="SA;BA",C23="1C")
  wm <- unname(map[w$source_id])
  wm[w$source_id=="C11" & grepl("^aqa",w$segment)] <- "AQA"
  wm[w$source_id %in% c("C13","C15") & grepl("international",paste(w$product,w$segment))] <- "REMOTE"
  wm[w$tariff_id=="W2-A01"] <- "SA"; wm[w$tariff_id=="W2-A02"] <- "BA"
  wp <- ifelse(grepl("self-study",w$product),"self_study",ifelse(grepl("placement only",w$product),"placement_only","mentoring"))
  ww <- make(w$tariff_id,w$source_id,"M4.1",s$url[match(w$source_id,s$source_id)],wm,w$segment,wp,w$fee_currency,
    w$upfront,w$recurring_fee,w$recurring_months,w$postpay_kind,w$salary_basis,w$total_multiple,
    w$rate_schedule,w$parts_min,w$parts_max,w$job_loss,w$status,w$advertised_price_floor)
  pp <- make(p$tariff_id,p$source_id,"M5_PROFILE",p$source_url,p$market,p$segment,"mentoring","RUB",
    p$upfront,0,0,"offer_multiple","unspecified",p$multiple,NA_character_,NA_real_,NA_real_,"unknown","profile_advertised")
  reg <- rbind(bb,aa,ww,pp)
  reg$grade[reg$segment %in% c("manual_middle","manual_senior")] <- "all" # offer target, not entry criterion
  # Each original row retained once, including incomplete/mixed/cached and unavailable product scope.
  reg$admission <- ifelse(reg$status=="starting_price_only","floor_only",
    ifelse(reg$status=="mixed_currency_unresolved","mixed_no_total",
      ifelse(reg$product!="mentoring","different_product",
        ifelse(reg$markets=="REMOTE","remote_nominal_only",
          ifelse(reg$status %in% c("ambiguous_display","dated_promotion","cached_unconfirmed"),"stress_only","candidate")))))
  x <- list(register=reg,roster=m5_csv(root,"m5-roster.csv"),labour=m5_csv(root,"m5-labour.csv"),
    matches=m5_csv(root,"m5-roster-matches.csv"),demand=m5_csv(root,"m5-demand.csv"),observed=m5_csv(root,"m5-roster-observed.csv"),sources=rbind(data.frame(source_id="B",url=b$source_url[1]),s,data.frame(source_id="P01",url=p$source_url[p$source_id=="P01"][1])),input_counts=c(M3=nrow(b),M4=nrow(a),M4.1=nrow(w),M5_PROFILE=nrow(p)))
  m5_validate(x); x
}
m5_rates <- function(z, fragile=FALSE) {
  if(z$kind=="none") return(numeric())
  if(!is.na(z$rates)) return(as.numeric(strsplit(z$rates,";",fixed=TRUE)[[1]]))
  n <- if(is.na(z$parts_min)) if(fragile) 5 else 3 else if(fragile) z$parts_max else z$parts_min
  rep(z$multiple/n,n)
}
m5_validate <- function(x) {
  r <- x$register; f <- x$roster; l <- x$labour; m <- x$matches
  fail <- function(msg) stop("M5 evidence validation: ",msg,call.=FALSE)
  if(anyNA(r$tariff_id)||anyDuplicated(r$tariff_id)||nrow(r)!=sum(x$input_counts)||anyNA(r$url)||anyNA(r$markets)) fail("register coverage")
  if(anyDuplicated(f$market)||anyDuplicated(l$market)||anyDuplicated(paste(m$market,m$source_id))||
    !all(l$market %in% f$market)||!all(m$market %in% f$market)||
    any(!is.finite(l$reference_rub)|l$reference_rub<=0)||any(f$roster_count<f$visible_cards|f$visible_cards<0)) fail("roster/labour keys")
if(any(!unlist(strsplit(r$markets,";",fixed=TRUE)) %in% f$market)) fail("market mapping")
o <- x$observed; d <- x$demand
if(anyDuplicated(paste(o$market,o$visible_card_position))||!all(o$market %in% l$market)||
   !all(o$external_link_displayed %in% c("yes","no"))||
   !all(vapply(l$market,function(m)sum(o$market==m),integer(1))==f$visible_cards[match(l$market,f$market)])) fail("visible roster card census")
if(any(!is.na(o$collected_link_source_id)&o$external_link_displayed!="yes")||
   !all(na.omit(o$collected_link_source_id) %in% x$sources$source_id)) fail("roster link status")
if(anyDuplicated(x$sources$source_id)||!all(r$provider %in% x$sources$source_id)||!all(m$source_id %in% x$sources$source_id)) fail("source coverage")
if(!all(d$market %in% l$market)||any(d$no_experience_nov>d$vacancies_nov,na.rm=TRUE)||
   any(d$no_experience_oct>d$vacancies_oct,na.rm=TRUE)) fail("demand evidence")

  for(i in seq_len(nrow(r))) {
    z <- r[i,]
    if(z$admission=="floor_only") {
      if(!is.finite(z$floor)||!all(is.na(z[c("upfront","monthly","multiple")]))||z$kind!="unknown") fail("floor misclassified")
      next
    }
    if(!all(is.finite(c(z$upfront,z$monthly,z$multiple)))||any(c(z$upfront,z$monthly,z$multiple)<0)) fail("invalid complete formula")
    if(z$kind=="none" && z$multiple!=0) fail("flat contingent")
    if(abs(sum(m5_rates(z))-z$multiple)>1e-8||abs(sum(m5_rates(z,TRUE))-z$multiple)>1e-8) fail("schedule sum")
    if(z$currency!="RUB" && z$markets!="REMOTE") fail("currency contamination")
  }
  invisible(TRUE)
}
m5_expand <- function(x) {
  r <- x$register
  do.call(rbind,lapply(seq_len(nrow(r)),function(i) {
    z <- r[i,]; ms <- strsplit(z$markets,";",fixed=TRUE)[[1]]
    data.frame(z[rep(1,length(ms)),],market=ms,row.names=NULL)
  }))
}
m5_nominal <- function(x) {
  tt <- m5_expand(x)
  out <- lapply(seq_len(nrow(tt)),function(i) {
    z <- tt[i,]; anchor <- x$labour$reference_rub[match(z$market,x$labour$market)]
    # Remote USD uses hypothetical bases only. RUB remote flat/mixed never borrows RUB salary.
    bases <- if(z$market=="REMOTE") if(z$currency=="USD") c(4000,6000,8000) else NA_real_ else anchor*c(.65,1,1.25)
    g <- expand.grid(salary_base=bases,fee_months=if(is.na(z$months)&&!is.na(z$monthly)&&z$monthly>0)c(3,6) else z$months,
       prior_fraction=if(z$kind=="salary_delta_multiple") c(.5,.8,1) else NA_real_)
    non <- z$upfront+z$monthly*g$fee_months
    if(z$admission=="mixed_no_total"||z$admission=="floor_only") post <- rep(NA_real_,nrow(g))
    else if(z$kind=="none") post <- rep(0,nrow(g))
    else if(z$kind=="salary_delta_multiple") post <- z$multiple*pmax(0,g$salary_base*(1-g$prior_fraction))
    else post <- z$multiple*g$salary_base
    data.frame(tariff_id=z$tariff_id,market=z$market,currency=z$currency,status=z$status,admission=z$admission,g,
       upfront=z$upfront,price_floor=z$floor,noncontingent=non,contingent=post,total=non+post,interpretation=M5_MARK)
  })
  do.call(rbind,out)
}
m5_eligible <- function(x, wide=FALSE) {
  t <- m5_expand(x)
  ok <- t$admission=="candidate" | (wide & t$admission=="stress_only")
  matched <- paste(t$market,t$provider) %in% paste(x$matches$market,x$matches$source_id)
  t[ok & matched & t$market %in% x$labour$market & t$currency=="RUB",]
}
m5_coverage <- function(x, wide=FALSE) {
  t <- m5_eligible(x,wide)
  f <- x$roster[match(x$labour$market,x$roster$market),]
  n <- vapply(f$market,function(m)length(unique(t$provider[t$market==m])),integer(1))
  links <- vapply(f$market,function(m)sum(x$matches$market==m),integer(1))
  stopifnot(all(n<=links),all(links<=f$roster_count))
  data.frame(market=f$market,evidence=if(wide)"wide" else "strict",roster_count=f$roster_count,
    visible_cards=f$visible_cards,displayed_external_links=vapply(f$market,function(m)sum(x$observed$market==m&x$observed$external_link_displayed=="yes"),integer(1)),matched_collected_source_slots=links,known_menu_slots=n,
    missing_menu_slots=f$roster_count-n,missing_menu_fraction=1-n/f$roster_count,
    fallback=ifelse(n==0,"cross_specialty_donor_stress_only","specialty_donor"),
    interpretation="membership_slots_not_distinct_people")
}
m5_grid <- function() {
  g <- expand.grid(missing=c("cheap","exchangeable","expensive"),salary_scale=c(.65,1),
    demand=c(.15,.55),payment=c("fragile","resilient"),evidence=c("strict","wide"),
    activity=c(.55,1),stringsAsFactors=FALSE)
  g$cell <- seq_len(nrow(g)); g$training <- 4L; g$royalty <- .1; g$intake <- 12L; g$anchor_mode <- "reference"; g$queue_mode <- "neutral"
  g
}
m5_stress <- function() {
  # Paired one-factor changes from a preregistered reference (not a fitted baseline).
  ref <- data.frame(missing="exchangeable",salary_scale=1,demand=.55,payment="resilient",
    evidence="strict",activity=1,cell=0L,training=4L,royalty=.1,intake=12L,anchor_mode="reference",queue_mode="neutral")
  z <- ref[rep(1,10),]; z$stress <- c("reference","zero_royalty","high_royalty","short_training","long_training","shorter_intake","higher_salary","alternate_reference","vacancy_salary_proxy","vacancy_mix_proxy")
  z$royalty[2:3] <- c(0,.25); z$training[4:5] <- c(2L,6L); z$intake[6] <- 6L; z$salary_scale[7] <- 1.25
  z$anchor_mode[8:9] <- c("alternative","vacancy"); z$queue_mode[10] <- "vacancy_mix"
  z$cell <- 100L+seq_len(nrow(z)); z
}
m5_menu_pool <- function(t,market,anchor) {
  local <- t[t$market==market,]
  if(nrow(local)) donor <- local else donor <- t[!duplicated(t$tariff_id),]
  # Provider-weighted donor draw, not row-weighted. Prices rank by reference expected full charge.
  menus <- split(seq_len(nrow(donor)),donor$provider)
  nominal <- donor$upfront+donor$monthly*ifelse(is.na(donor$months),4,donor$months)+
    donor$multiple*anchor*ifelse(donor$kind=="salary_delta_multiple",.35,1)
  order_ids <- names(sort(vapply(menus,function(ii)median(nominal[ii]),numeric(1)),method="radix"))
  list(local=local,donor=donor,menus=menus,ordered=order_ids)
}
m5_pick_donor <- function(pool,u,mode) {
  k <- length(pool$ordered)
  ids <- if(mode=="cheap") pool$ordered[seq_len(ceiling(k/2))] else if(mode=="expensive") tail(pool$ordered,ceiling(k/2)) else pool$ordered
  ids[pmin(length(ids),floor(u*length(ids))+1L)]
}
m5_allowed <- function(segment,grade) segment=="all" | segment==grade | (segment=="beginner" & grade=="student")
m5_price_scale <- function(mode) c(cheap=.65,exchangeable=1,expensive=1.35)[[mode]]
m5_contracts <- function(allterms,choice,enroll,placement,salary,prior,scale,fragile,jobu,rehireu,cashu) {
  N <- length(choice); H <- ncol(jobu); tr <- allterms[ifelse(is.na(choice),1L,choice),]
  # Contract engine: equal guessed splits only for unknown rate schedules. Exact published rates preserved.
  rr <- lapply(seq_len(nrow(allterms)),function(i)m5_rates(allterms[i,],fragile))
  maxr <- max(lengths(rr),1L)
  rate_mat <- matrix(0,nrow(allterms),maxr); for(k in seq_along(rr)) if(length(rr[[k]])) rate_mat[k,seq_along(rr[[k]])] <- rr[[k]]
  ci <- ifelse(is.na(choice),1L,choice)
  nr <- lengths(rr)[ci]; nr[!enroll|placement==0L] <- 0L
  step <- rep(1L,N); employed <- placement>0L; canceled <- rep(FALSE,N); replacement <- rep(FALSE,N)
  start_pay <- placement+if(fragile)3L else 1L
  start_salary <- salary; current_salary <- salary
  base <- ifelse(tr$kind=="salary_delta_multiple",pmax(0,salary-prior),salary)
  paid <- assessed <- rep(0,N); rebased <- rep(FALSE,N); revised_due <- rep(0,N)
  job_loss_count <- 0L; monthly_assessed <- monthly_paid <- numeric(H)
  for(month in seq_len(H)) {
    pending <- which(step<=nr & !canceled & month>=start_pay)
    if(!length(pending)) next
    # First salary at pay-start. Subsequent interruptions are scenario-driven (not actual probation rates).
    lost <- pending[employed[pending] & month>start_pay[pending] & jobu[pending,month]<if(fragile).25 else .07]
    if(length(lost)) {
      job_loss_count <- job_loss_count+length(lost); employed[lost] <- FALSE
      cancel <- lost[tr$loss[lost]=="unknown" & fragile]; canceled[cancel] <- TRUE
    }
    # No instant rehire in the loss month; known pause rules always take precedence.
    re <- setdiff(pending[!employed[pending]&!canceled[pending]&rehireu[pending,month]<if(fragile).25 else .55],lost)
    if(length(re)) {
      employed[re] <- TRUE; replacement[re] <- TRUE
      current_salary[re] <- .85*start_salary[re]
      rec <- re[tr$loss[re]=="pause_recalculate_credit"]
      if(length(rec)) {
        rebased[rec] <- TRUE
        revised_due[rec] <- pmax(0,tr$multiple[rec]*scale[rec]*current_salary[rec]-paid[rec])/(nr[rec]-step[rec]+1)
      }
    }
    due_idx <- pending[employed[pending]&!canceled[pending]]
    if(!length(due_idx)) next
    r <- rate_mat[cbind(ci[due_idx],step[due_idx])]
    amount <- r*scale[due_idx]*ifelse(tr$kind[due_idx]=="earned_salary",current_salary[due_idx],base[due_idx])
    amount[rebased[due_idx]] <- revised_due[due_idx[rebased[due_idx]]]
    monthly_assessed[month] <- sum(amount)
    monthly_paid[month] <- sum(amount*(cashu[due_idx,month]<if(fragile).55 else .8))
    assessed[due_idx] <- assessed[due_idx]+amount
    paid[due_idx] <- paid[due_idx]+amount*(cashu[due_idx,month]<if(fragile).55 else .8)
    step[due_idx] <- step[due_idx]+1L
  }
  list(nr=nr,step=step,paid=paid,assessed=assessed,canceled=canceled,rebased=rebased,job_loss_count=job_loss_count,monthly_assessed=monthly_assessed,monthly_paid=monthly_paid)
}
# One synthetic membership exposure market. No mentors identified in output.
# All stochastic draws have fixed dimensions across scenario cells (common random numbers).
m5_sim <- function(x,t,market,g,seed,detail=FALSE) {
  row <- x$roster[x$roster$market==market,]; lr <- x$labour[x$labour$market==market,]
  K <- row$roster_count; anchor <- lr$reference_rub; H <- 24L; I <- 12L; L <- 2L
  dr <- x$demand[x$demand$market==market,]
  vacancy <- dr$vacancy_median_rub[!is.na(dr$vacancy_median_rub)]
  if(g$anchor_mode=="alternative" && !is.na(lr$alternative_rub)) anchor <- lr$alternative_rub
  if(g$anchor_mode=="vacancy" && length(vacancy)) anchor <- vacancy[1]
  share <- dr$no_experience_nov/dr$vacancies_nov; share <- share[is.finite(share)]
  queue_weight <- if(g$queue_mode=="vacancy_mix" && length(share)) min(1.25,max(.35,share[1]/.07)) else 1
  stopifnot(K>0,g$intake<=I,g$training>=1,g$activity>0,g$activity<=1)
  set.seed(seed + 1009L*match(market,x$labour$market))
  pool <- m5_menu_pool(t,market,anchor); known <- sort(unique(pool$local$provider),method="radix")
  nk <- length(known); miss <- K-nk; ids <- c(known,rep("imputed",miss))
  # Anonymous synthetic provider slots, known menus once each. Missing menu donor is latent.
  u_active <- runif(K); u_donor <- runif(K); active <- rank(u_active,ties.method="first")<=max(1,floor(K*g$activity))
  donor_id <- m5_pick_donor(pool,u_donor,g$missing)
  # Candidate exposure fixed by slot and month; no inference of platform traffic or market share.
  provider <- rep(seq_len(K),times=I*L); start <- rep(rep(seq_len(I),each=K),times=L); N <- length(provider)
  u <- matrix(runif(N*10L),N,10L); prio <- matrix(runif(N*H),N,H)
  jobu <- matrix(runif(N*H),N,H); rehireu <- matrix(runif(N*H),N,H)
  cashu <- matrix(runif(N*H),N,H); offeru <- matrix(runif(N*H),N,H)
  grade <- ifelse(u[,1]<.2,"student",ifelse(u[,1]<.55,"beginner",ifelse(u[,1]<.8,"switch","experienced")))
  budget <- ifelse(u[,2]<.25,50000,150000) # M3 reference liquidity; high budget can stretch for flat options
  budget[u[,2]>.9] <- 300000
  scale <- ifelse(provider<=nk,1,m5_price_scale(g$missing))
  salary <- round(anchor*g$salary_scale*ifelse(grade %in% c("experienced","switch"),1.15,.85)*(.8+.4*u[,3]),2)
  prior <- salary*(.4+.7*u[,4]) # permits no positive salary gain
  fragile <- g$payment=="fragile"
  choice <- rep(NA_integer_,N); allterms <- rbind(pool$local,pool$donor)
  for(j in seq_len(K)) {
    idx <- if(j<=nk) which(pool$local$provider==ids[j]) else nrow(pool$local)+pool$menus[[donor_id[j]]]
    for(gr in c("student","beginner","switch","experienced")) {
      ix <- which(provider==j & grade==gr)
      eligible <- idx[m5_allowed(allterms$grade[idx],gr)]
      if(!length(eligible)||!length(ix)) next
      # Search uniformly within the observed/synthetic eligible menu; apply upfront budget.
      # No observed menu share; no optimization of actual choice.
      for(budget_level in unique(budget[ix])) {
        kk <- ix[budget[ix]==budget_level]
        poss <- eligible[(allterms$upfront[eligible]+allterms$monthly[eligible])*scale[kk[1]]<=budget_level]
        if(length(poss)) choice[kk] <- poss[pmin(length(poss),floor(u[kk,5]*length(poss))+1L)]
      }
    }
  }
  enroll <- active[provider] & start<=g$intake & !is.na(choice)
  ix <- which(enroll)
  tr <- allterms[ifelse(is.na(choice),1L,choice),]
  complete <- enroll & u[,6]<.75
  finish <- start+g$training; end_learn <- ifelse(complete,finish-1,start+ceiling(g$training/2)-1)
  upfront <- ifelse(enroll,tr$upfront*scale,0)
  fm <- ifelse(is.na(tr$months),g$training,tr$months)
  # Fixed fees can continue after job search starts; dropouts terminate at end of learning.
  recur_months <- ifelse(enroll,ifelse(complete,pmin(fm,H-start+1),pmin(fm,end_learn-start+1)),0)
  tuition <- tr$monthly*scale*recur_months
  royalty <- g$royalty
  # Delivery cost assumption per month of actual learning, excluding fixed expenses and lead bids.
  delivery <- ifelse(enroll,15000*(end_learn-start+1),0)
  placement <- rep(0L,N); offers <- 0L; max_offers <- floor(sum(active)*g$demand)
  for(month in seq_len(H)) {
    candidates <- which(complete & placement==0 & month>=finish & month<finish+6L)
    if(length(candidates)&&max_offers>0) {
      qweight <- ifelse(grade[candidates] %in% c("beginner","student"),queue_weight,1)
      selected <- head(candidates[order(-log(pmax(prio[candidates,month],1e-12))/qweight)],max_offers); offers <- offers+length(selected)
      accepted <- selected[offeru[selected,month]<.85]; placement[accepted] <- month
    }
  }
  post <- m5_contracts(allterms,choice,enroll,placement,salary,prior,scale,fragile,jobu,rehireu,cashu)
  nr <- post$nr; step <- post$step; paid <- post$paid; assessed <- post$assessed
  canceled <- post$canceled; rebased <- post$rebased; job_loss_count <- post$job_loss_count
  gross <- upfront+tuition+paid; rem <- pmax(0,nr-step+1L)
  # Unattempted installments are counts, not asserted legal receivables.
  out <- data.frame(cell=g$cell,seed=seed,market=market,currency="RUB",roster_slots=K,known_slots=nk,active_slots=sum(active),
    imputed_active=sum(active & seq_len(K)>nk),leads=sum(active[provider]&start<=g$intake),
    enrolled=sum(enroll),enrolled_imputed=sum(enroll & provider>nk),completed=sum(complete),
    offers=offers,monthly_offer_cap=max_offers,placed=sum(placement>0),placed_imputed=sum(placement>0 & provider>nk),
    upfront=sum(upfront),recurring=sum(tuition),assessed_post=sum(assessed),collected_post=sum(paid),
    gross=sum(gross),post_collected_intake=sum(post$monthly_paid[seq_len(g$intake)]),post_collected_tail=sum(post$monthly_paid[(g$intake+1):H]),royalty_cash=sum(gross)*royalty,delivery=sum(delivery),
    contribution=sum(gross)*(1-royalty)-sum(delivery),interrupted=job_loss_count,
    cancelled_installments=sum(rem[canceled]),pending_installments=sum(rem[!canceled]),
    total_scheduled=sum(nr),attempted_installments=sum(pmin(nr,step-1L)),
    anchor=anchor,queue_weight=queue_weight,interpretation=M5_MARK)
  stopifnot(out$placed<=out$completed,out$completed<=out$enrolled,out$enrolled<=out$leads,
    out$offers<=max_offers*H,out$collected_post<=out$assessed_post+1e-7,
    out$total_scheduled==out$attempted_installments+out$cancelled_installments+out$pending_installments)
  if(detail) return(list(summary=out,ledger=data.frame(provider_slot=provider,imputed=provider>nk,grade,start,enrolled=enroll,
    tariff_id=ifelse(enroll,tr$tariff_id,NA),scale,placement,complete,upfront,tuition,salary,prior,assessed,paid,
    scheduled=nr,attempted=pmin(nr,step-1L),remaining=rem,canceled,rebased,delivery),active=active))
  out
}
m5_summarize <- function(raw,grid) {
  metrics <- c("enrolled","placed","placement_fraction","gross_per_enrolled","post_per_enrolled","contribution_per_active","pending_installments","cancelled_installments")
  raw$placement_fraction <- ifelse(raw$enrolled>0,raw$placed/raw$enrolled,NA_real_)
  raw$gross_per_enrolled <- ifelse(raw$enrolled>0,raw$gross/raw$enrolled,NA_real_)
  raw$post_per_enrolled <- ifelse(raw$enrolled>0,raw$collected_post/raw$enrolled,NA_real_)
  raw$contribution_per_active <- raw$contribution/raw$active_slots
  parts <- split(seq_len(nrow(raw)),list(raw$cell,raw$market),drop=TRUE)
  out <- do.call(rbind,lapply(parts,function(ii) {
    a <- raw[ii,]
    do.call(rbind,lapply(metrics,function(metric) {
      v <- a[[metric]]; v <- v[is.finite(v)]
      data.frame(cell=a$cell[1],market=a$market[1],metric=metric,n=length(v),
        mean=if(length(v))mean(v) else NA_real_,
        mcse=if(length(v)>1)sd(v)/sqrt(length(v)) else NA_real_)
    }))
  }))
  merge(out,grid,by="cell",sort=TRUE)
}
m5_envelope <- function(s) {
  do.call(rbind,lapply(split(s,list(s$market,s$metric),drop=TRUE),function(a) {
    a <- a[is.finite(a$mean),]
    if(!nrow(a)) return(NULL)
    data.frame(market=a$market[1],metric=a$metric[1],min=min(a$mean),max=max(a$mean),
      min_cell=a$cell[which.min(a$mean)],max_cell=a$cell[which.max(a$mean)],cells=nrow(a),
      max_mcse=if(all(is.na(a$mcse)))NA_real_ else max(a$mcse,na.rm=TRUE),interpretation="finite_grid_not_confidence_interval")
  }))
}
m5_contrasts <- function(raw,grid) {
  # Exact paired seed/cell contrast for extreme missing-menu hypotheses; not causal estimates.
  a <- merge(raw,grid,by="cell")
  keys <- c("market","seed","salary_scale","demand","payment","evidence","activity","training","royalty","intake","anchor_mode","queue_mode")
  p <- merge(a[a$missing=="cheap",],a[a$missing=="expensive",],by=keys,suffixes=c("_cheap","_expensive"))
  for(v in c("enrolled","placed","gross","contribution","collected_post")) p[[paste0("delta_",v)]] <- p[[paste0(v,"_expensive")]]-p[[paste0(v,"_cheap")]]
  p[c(keys,"cell_cheap","cell_expensive",grep("^delta_",names(p),value=TRUE))]
}
m5_sensitivity <- function(sm) {
  factors <- c("missing","salary_scale","demand","payment","evidence","activity")
  groups <- split(sm,list(sm$market,sm$metric),drop=TRUE)
  var_design <- function(v) mean((v-mean(v))^2)
  do.call(rbind,lapply(groups,function(a) {
    valid <- nrow(a)==96L && all(is.finite(a$mean))
    v <- if(valid)var_design(a$mean) else NA_real_
    do.call(rbind,lapply(factors,function(f) {
      main <- total <- NA_real_
      if(valid && v>0) {
        group_first <- interaction(a[f],drop=TRUE)
        group_rest <- do.call(interaction,c(a[setdiff(factors,f)],list(drop=TRUE)))
        main <- var_design(ave(a$mean,group_first,FUN=mean))/v
        total <- 1-var_design(ave(a$mean,group_rest,FUN=mean))/v
      }
      data.frame(market=a$market[1],metric=a$metric[1],factor=f,first_order=main,total_order=total,
        design_variance=v,status=if(!valid)"undefined_incomplete" else if(v==0)"undefined_constant" else "finite_design_not_probability")
    }))
  }))
}
m5_contrast_summary <- function(p) {
  keys <- c("market","salary_scale","demand","payment","evidence","activity","cell_cheap","cell_expensive")
  gs <- split(seq_len(nrow(p)),do.call(interaction,c(p[keys],list(drop=TRUE))))
  metrics <- grep("^delta_",names(p),value=TRUE)
  do.call(rbind,lapply(gs,function(ii) {
    a <- p[ii,]
    do.call(rbind,lapply(metrics,function(metric) {
      v <- a[[metric]]
      data.frame(a[1,keys],metric=metric,n=length(v),mean=mean(v),
        mcse=if(length(v)>1)sd(v)/sqrt(length(v)) else NA_real_,row.names=NULL)
    }))
  }))
}
m5_write <- function(root=".",out="results-m5",seeds=270501:270506) {
  if(file.exists(out)&&(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))))stop("output directory must be new or empty")
  if(length(seeds)<2||anyDuplicated(seeds))stop("at least two distinct seeds required")
  x <- m5_read(root); grid <- m5_grid(); stress <- m5_stress()
  eligible <- list(strict=m5_eligible(x),wide=m5_eligible(x,TRUE))
  compute <- function(g) {
    rows <- vector("list",nrow(g)*length(seeds)*nrow(x$labour)); j <- 0L
    for(i in seq_len(nrow(g))) for(seed in seeds) for(m in x$labour$market) {
      j<-j+1L; rows[[j]] <- m5_sim(x,eligible[[g$evidence[i]]],m,g[i,],seed)
    }
    do.call(rbind,rows)
  }
  raw <- compute(grid); sr <- compute(stress); sm <- m5_summarize(raw,grid); ss <- m5_summarize(sr,stress)
  if(!dir.exists(out)&&!dir.create(out,recursive=TRUE))stop("cannot create output")
  write <- function(z,name) write.csv(z,file.path(out,name),row.names=FALSE,na="")
  write(x$register,"tariff_register.csv"); write(m5_nominal(x),"nominal_all_tariffs.csv")
  src <- x$sources; src$tariff_rows <- vapply(src$source_id,function(id)sum(x$register$provider==id),integer(1)); src$strict_market_menu_slots <- vapply(src$source_id,function(id)length(unique(eligible$strict$market[eligible$strict$provider==id])),integer(1)); src$wide_market_menu_slots <- vapply(src$source_id,function(id)length(unique(eligible$wide$market[eligible$wide$provider==id])),integer(1)); write(src,"source_coverage.csv")
  write(rbind(m5_coverage(x),m5_coverage(x,TRUE)),"coverage.csv")
  write(grid,"factorial_grid.csv"); write(stress,"stress_grid.csv"); write(raw,"factorial_raw.csv")
  write(sm,"factorial_summary.csv"); write(m5_envelope(sm),"finite_grid_envelope.csv")
  write(m5_sensitivity(sm),"finite_design_sensitivity.csv")
  pairs <- m5_contrasts(raw,grid); write(pairs,"missingness_paired_contrasts.csv"); write(m5_contrast_summary(pairs),"missingness_contrast_summary.csv")
  write(sr,"stress_raw.csv"); write(ss,"stress_summary.csv")
  stopifnot(all(file.copy(file.path(root,"data",c("m5-roster.csv","m5-labour.csv","m5-roster-matches.csv","m5-profile-tariffs.csv","m5-demand.csv","m5-roster-observed.csv")),out)))
  writeLines(c(M5_MARK,paste(names(x$input_counts),x$input_counts,sep=": "),
    paste("factorial cells:",nrow(grid)),paste("replicates:",length(seeds)),paste("market cells:",nrow(raw)),
    "NO pooled platform totals. No provider-level conduct classification or fitted placement probabilities.",
    "All monetary model outputs conditional RUB quantities; no FX. USD nominal appendix separate.",
    "DE: cross-specialty donor extrapolation, no specialty tariff. Remote: nominal only; no assumed USD roster.",
    paste("R:",R.version.string)),file.path(out,"SUMMARY.txt"))
  invisible(list(raw=raw,stress=sr,summary=sm))
}
