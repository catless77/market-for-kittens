# M4 adaptive synthetic market with individual salary-contingent cash schedules.
M4_MARK <- "SYNTHETIC_ADAPTIVE_SIMULATION_NOT_ESTIMATE"
M4_FACTORS <- c("world_id","policy_id","paid_weight","adaptive","capital","start_lag","collection","entry_open")
M4_METRICS <- c("enrolled","offers","starts","dropouts","mentor_net","light_minus_intensive_net","platform_receipts","postpay_collected","postpay_unpaid","postpay_cancelled","late_postpay","entries","exits","active_at_intake_end","funding_gap","enrollment_hhi","cash_denied","capacity_denied")
M4_KEYS <- c("ability","budget","experience","belief","salary","choice","admission","purchase","seat","drop","conduct","audit","match","priority","refund","start","satisfaction","publish",paste0("survive",1:4),paste0("collect",1:4))
load_m4 <- function(root=".") {
  m3 <- load_m3(root); tbl <- function(f) read_table(file.path(root,f))
  d <- tbl("config/m4-design.csv"); a <- tbl("config/m4-axes.csv"); w <- tbl("config/m4-tariff-policies.csv"); stress <- tbl("config/m4-stress.csv"); tr <- tbl("data/m3-advertised-tariffs.csv")
  require_cols(d,c("key","value","origin","description"),"M4 design"); require_cols(a,c("key","value","origin","description"),"M4 axes")
  require_cols(w,c("policy_id","intensive_policy","light_policy","origin","description"),"tariff policies")
  require_cols(stress,c("stress_id","key","value","origin","description"),"stress")
  require_cols(tr,c("tariff_id","source_url","retrieved","locator","target","upfront_rub","rate_each_salary","number_salaries","advertised_salary_low_rub","advertised_salary_high_rub","evidence_class","qualification"),"advertised tariffs")
  unique_col(d,"key"); unique_col(w,"policy_id"); unique_col(stress,"stress_id"); unique_col(tr,"tariff_id")
  if(anyDuplicated(a[c("key","value")])||!all(c(d$origin,a$origin,stress$origin)=="SCENARIO")||!all(w$origin=="SYNTHETIC")||!all(tr$evidence_class=="ADVERTISED_TERMS")) stop("invalid provenance")
  numeric_finite(d$value,"design"); numeric_finite(a$value,"axes"); numeric_finite(stress$value,"stress")
  if(!all(stress$key %in% d$key)||!all(c(w$intensive_policy,w$light_policy) %in% c("menu","contingent","upfront"))) stop("unknown policy or stress")
  if(!identical(tr$tariff_id,c("B_GO_EXP_1","B_GO_EXP_2","B_GO_EXP_3","B_GO_NEW_1","B_GO_NEW_2"))||!identical(tr$target,c(rep("prior experience",3),rep("no experience",2)))) stop("tariff register changed")
  nonneg(tr$upfront_rub,"upfront"); prob(tr$rate_each_salary,"contingent rate"); positive(tr$number_salaries,"salary count"); positive(tr$advertised_salary_low_rub,"salary low"); positive(tr$advertised_salary_high_rub,"salary high")
  if(any(tr$number_salaries%%1!=0 | tr$number_salaries>4 | tr$advertised_salary_low_rub>tr$advertised_salary_high_rub)) stop("invalid tariff")
  p <- as.list(setNames(d$value,d$key)); validate_m4_params(p)
  ax <- function(k) {v<-a$value[a$key==k]; if(!length(v)) stop("missing axis ",k);v}
  if(!all(ax("paid_weight") %in% m2_axis(m3$m2,"paid_weight"))||!p$royalty %in% m2_axis(m3$m2,"royalty")) stop("not in M2 policy design")
  cells <- grid(world_id=m3$m2$worlds$world_id,policy_id=w$policy_id,paid_weight=ax("paid_weight"),adaptive=ax("adaptive"),capital=ax("capital"),start_lag=ax("start_lag"),collection=ax("collection"),entry_open=ax("entry_open")); cells$cell_id<-seq_len(nrow(cells))
  for(k in c("paid_weight","collection")) prob(cells[[k]],k)
  for(k in c("adaptive","entry_open")) if(!all(cells[[k]] %in% 0:1)) stop("binary axis")
  positive(cells$capital,"capital"); positive(cells$start_lag,"lag"); if(any(cells$start_lag%%1!=0)) stop("fractional lag")
  list(m3=m3,params=p,axes=a,policies=w,tariffs=tr,stress=stress,design=cells)
}
validate_m4_params <- function(p) {
  ints<-c("intake_months","leads","training_months","job_slots","suspension_months","max_providers","entry_start","entry_window","exit_loss_streak","enrollment_target","replicates","seed_start")
  for(k in ints) {scalar(p[[k]],k); nonneg(p[[k]],k); if(p[[k]]%%1!=0) stop("noninteger ",k)}
  if(p$intake_months<1||p$training_months<1||p$max_providers<2||p$entry_start<2||p$entry_window<1||p$exit_loss_streak<1||p$replicates<2) stop("invalid schedule")
  for(k in c("experience_share","low_budget_share","ability_spread","dropout_hazard","start_probability","salary_survival","royalty","rep_feedback","risk","audit","complaint","settlement","verification","positive_publish","satisfaction_success","satisfaction_failure","satisfaction_dropout","exit_runway_fraction","bid_budget_fraction")) {scalar(p[[k]],k);prob(p[[k]],k)}
  for(k in c("low_budget","high_budget","salary_scale","reputation_prior","bid_cap","bid_floor","bid_increase","bid_decrease")) {scalar(p[[k]],k);nonneg(p[[k]],k)}
  scalar(p$entry_threshold,"entry threshold")
  if(p$dropout_hazard>=1||p$reputation_prior<=0||p$salary_scale<=0||p$low_budget>p$high_budget||p$bid_cap<p$bid_floor||p$bid_increase<1||p$bid_decrease>1) stop("invalid parameter domain")
  invisible(TRUE)
}
m4_tape <- function(p,seed) {
  had<-exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE); if(had) old<-get(".Random.seed",envir=.GlobalEnv)
  kinds<-RNGkind();on.exit({do.call(RNGkind,as.list(kinds));if(had) assign(".Random.seed",old,envir=.GlobalEnv) else if(exists(".Random.seed",envir=.GlobalEnv,inherits=FALSE)) rm(".Random.seed",envir=.GlobalEnv)},add=TRUE)
  RNGkind("Mersenne-Twister","Inversion","Rejection");set.seed(seed)
  matrix(runif(p$intake_months*p$leads*length(M4_KEYS)),ncol=length(M4_KEYS),dimnames=list(NULL,M4_KEYS))
}
# Select only target-segment advertised tariffs. Menu minimizes hypothetical perceived
# upfront + belief * nominal midpoint contingent payment, among affordable prices.
m4_tariff_choice <- function(tr,experienced,budget,belief,policy) {
  if(!policy %in% c("menu","contingent","upfront")) stop("unknown tariff policy")
  out<-integer(length(budget)); if(!length(out)) return(out)
  for(ex in c(FALSE,TRUE)) {
    ii<-which(experienced==ex); if(!length(ii)) next
    tt<-which(tr$target==if(ex) "prior experience" else "no experience")
    if(policy!="menu") {j<-tt[if(policy=="contingent") which.min(tr$upfront_rub[tt]) else which.max(tr$upfront_rub[tt])]; out[ii[budget[ii]>=tr$upfront_rub[j]]]<-j;next}
    cost<-outer(belief[ii],tr$rate_each_salary[tt]*tr$number_salaries[tt]*(tr$advertised_salary_low_rub[tt]+tr$advertised_salary_high_rub[tt])/2)+matrix(tr$upfront_rub[tt],nrow=length(ii),ncol=length(tt),byrow=TRUE)
    afford<-outer(budget[ii],tr$upfront_rub[tt],function(b,u) b>=u);cost[!afford]<-Inf
    j<-max.col(-cost,ties.method="first");ok<-rowSums(afford)>0;out[ii[ok]]<-tt[j[ok]]
  }
  out
}
# Paid allocation falls back to organic if no eligible positive bids.
m4_visibility <- function(organic,bid,eligible,w) {
  if(!any(eligible)) return(rep(0,length(eligible)))
  o<-organic*eligible;b<-bid*eligible;if(sum(o)<=0) stop("invalid organic score")
  if(sum(b)<=0||w==0) return(o/sum(o))
  (1-w)*o/sum(o)+w*b/sum(b)
}
m4_bid <- function(base,previous,prev_net,prev_enrolled,was_operating,adaptive,eligible,cash,subscription,weight,p) {
  requested<-base
  if(adaptive==1) requested[was_operating]<-previous[was_operating]*ifelse(prev_net[was_operating]>=0 & prev_enrolled[was_operating]<p$enrollment_target,p$bid_increase,p$bid_decrease)
  requested<-pmax(p$bid_floor,pmin(p$bid_cap,requested))
  actual<-if(weight==0) rep(0,length(base)) else pmin(requested,pmax(0,cash-subscription)*p$bid_budget_fraction)*eligible
  list(requested=requested,actual=actual)
}
# Independent amount/category ledger for current installment events; salary interruption
# cancels current and remaining potential installments; missed collection is never retried.
m4_salary_event <- function(amount,remaining,k,survive,collect,survival,collection) {
  keep<-k==1 | survive<survival
  data.frame(cancelled=ifelse(keep,0,amount*remaining),due=ifelse(keep,amount,0),collected=ifelse(keep & collect<collection,amount,0),cancelled_n=ifelse(keep,0,remaining),due_n=as.integer(keep),next_remaining=ifelse(keep,remaining-1,0),starts=as.integer(k==1 & keep))
}
m4_simulate <- function(input,cell,p=input$params,seed=p$seed_start,tape=NULL,keep_trace=FALSE) {
  validate_m4_params(p); if(!is.data.frame(cell)||nrow(cell)!=1L) stop("one cell required")
  for(k in c("paid_weight","collection")) {scalar(cell[[k]],k);prob(cell[[k]],k)}
  for(k in c("adaptive","entry_open")) if(length(cell[[k]])!=1||!cell[[k]] %in% 0:1) stop("binary policy")
  scalar(cell$capital,"capital");positive(cell$capital,"capital");scalar(cell$start_lag,"lag");positive(cell$start_lag,"lag");if(cell$start_lag%%1!=0) stop("fractional lag")
  w<-input$m3$m2$worlds[input$m3$m2$worlds$world_id==cell$world_id,,drop=FALSE]; policy<-input$policies[input$policies$policy_id==cell$policy_id,,drop=FALSE]
  if(nrow(w)!=1L||nrow(policy)!=1L) stop("unknown world or tariff policy")
  b<-input$m3$m2$base$providers; b$placement<-c(w$intensive_placement,w$light_placement);b$delivery_cost_rub<-c(w$intensive_delivery_cost,w$light_delivery_cost)
  trf<-input$tariffs; P<-p$max_providers; N<-p$intake_months*p$leads; T<-p$intake_months+p$training_months+cell$start_lag+max(trf$number_salaries)-1
  if(is.null(tape)) tape<-m4_tape(p,seed)
  if(!is.matrix(tape)||nrow(tape)!=N||!identical(colnames(tape),M4_KEYS)||any(!is.finite(tape)|tape<0|tape>=1)) stop("invalid tape")
  # Identities allocated once; type 1 intensive, type 2 light. Unused slots have type 0.
  typ<-integer(P);typ[1:2]<-1:2;used<-2L; operating<-rep(FALSE,P);cash<-peak_gap<-pos<-neg<-suspended_until<-loss_streak<-requested<-prev_net<-prev_enroll<-numeric(P);was_operating<-rep(FALSE,P)
  hist_net<-matrix(0,T,P);hist_operating<-matrix(FALSE,T,P)
  assigned_provider<-tariff_id<-training_due<-pay_due<-pay_k<-remaining<-integer(N); isdrop<-studying<-rep(FALSE,N);amount<-numeric(N)
  experienced<-tape[,"experience"]<p$experience_share; budgets<-ifelse(tape[,"budget"]<p$low_budget_share,p$low_budget,p$high_budget); belief<-c(.1,.25,.5)[pmin(3,1+floor(3*tape[,"belief"]))]
  tab<-function(i) tabulate(i,nbins=P)
  agg<-function(i,v) {out<-numeric(P);if(length(i)){z<-rowsum(v,i,reorder=FALSE);out[as.integer(rownames(z))]<-z[,1]};out}
  rows<-vector("list",T); all_tariffs<-integer(nrow(trf))
  for(t in seq_len(T)) {
    # Resolve salary obligations independently of provider exit, then training outcomes.
    salary<-which(remaining>0 & pay_due==t); sp<-assigned_provider[salary]; k<-pay_k[salary]
    sv<-if(length(salary)) tape[cbind(salary,match(paste0("survive",k),M4_KEYS))] else numeric(0); co<-if(length(salary)) tape[cbind(salary,match(paste0("collect",k),M4_KEYS))] else numeric(0)
    se<-m4_salary_event(amount[salary],remaining[salary],k,sv,co,p$salary_survival,cell$collection)
    paid<-agg(sp,se$collected); due<-agg(sp,se$due); cancelled<-agg(sp,se$cancelled); starts<-agg(sp,se$starts);due_n<-agg(sp,se$due_n);cancel_n<-agg(sp,se$cancelled_n)
    remaining[salary]<-se$next_remaining;pay_k[salary]<-k+1;pay_due[salary]<-t+1
    old<-which(studying & training_due==t); op<-assigned_provider[old]; ot<-typ[op];tar<-tariff_id[old];drop<-isdrop[old]
    conduct<-!drop & tape[old,"conduct"]<p$risk;detected<-conduct & tape[old,"audit"]<p$audit
    qual<-!drop & !detected & tape[old,"match"]<pmin(1,b$placement[ot]*(1+ifelse(tape[old,"ability"]<.5,-p$ability_spread,p$ability_spread)))
    cc<-which(qual); chosen<-head(cc[order(tape[old[cc],"priority"],old[cc])],p$job_slots); matched<-rep(FALSE,length(old));matched[chosen]<-TRUE
    will_start<-matched & tape[old,"start"]<p$start_probability; jj<-old[will_start];jt<-tariff_id[jj]; jp<-assigned_provider[jj]
    salary_level<-p$salary_scale*(trf$advertised_salary_low_rub[jt]+tape[jj,"salary"]*(trf$advertised_salary_high_rub[jt]-trf$advertised_salary_low_rub[jt]))
    amount[jj]<-salary_level*trf$rate_each_salary[jt];remaining[jj]<-trf$number_salaries[jt];pay_k[jj]<-1L;pay_due[jj]<-t+cell$start_lag
    booked<-agg(jp,amount[jj]*remaining[jj]);booked_n<-agg(jp,remaining[jj])
    refund<-tape[old,"refund"]<b$refund_probability[ot]; refunds<-agg(op[refund],trf$upfront_rub[tar[refund]]*b$refund_fraction[ot[refund]])
    sat<-tape[old,"satisfaction"]<ifelse(drop,p$satisfaction_dropout,ifelse(matched,p$satisfaction_success,p$satisfaction_failure))
    pn<-tab(op[sat & tape[old,"publish"]<p$positive_publish]);nn<-tab(op[!sat & tape[old,"publish"]<negative_q(p$complaint,p$settlement,p$verification)]);pos<-pos+pn;neg<-neg+nn
    dn<-tab(op[detected]);suspended_until[dn>0]<-pmax(suspended_until[dn>0],t+p$suspension_months-1);studying[old]<-FALSE
    # Unavoidable settlement cash survives exit. Negative cash is funding gap,
    # not a loan injection: no future intake until provider exits permanently.
    cash<-cash+(paid-refunds)*(1-p$royalty);peak_gap<-pmax(peak_gap,-cash)
    entry<-exit<-integer(P); capital_in<-numeric(P)
    if(t==1) {entry[1:2]<-1L;operating[1:2]<-TRUE;capital_in[1:2]<-cell$capital;cash<-cash+capital_in}
    if(t<=p$intake_months) {
      idx<-which(operating);do_exit<-idx[cash[idx]<b$subscription_rub[typ[idx]] | (loss_streak[idx]>=p$exit_loss_streak & cash[idx]<cell$capital*p$exit_runway_fraction)]
      operating[do_exit]<-FALSE;exit[do_exit]<-1L
      if(cell$entry_open==1 && t>=p$entry_start && used<P) {
        recent<-seq.int(max(1,t-p$entry_window),t-1);signal<-vapply(1:2,function(j){i<-which(typ==j);m<-hist_operating[recent,i,drop=FALSE];v<-hist_net[recent,i,drop=FALSE];if(any(m)) mean(v[m]) else -Inf},numeric(1))
        if(any(signal>p$entry_threshold)) {best<-which(signal==max(signal)); j<-best[1+(length(best)>1 && t%%2==0)];used<-used+1L;typ[used]<-j;operating[used]<-TRUE;entry[used]<-1L;capital_in[used]<-cell$capital;cash[used]<-cash[used]+cell$capital}
      }
    }
    active_idx<-which(typ>0);map<-pmax(typ,1);eligible<-operating & t>suspended_until & t<=p$intake_months
    sub<-if(t<=p$intake_months) b$subscription_rub[map]*operating else numeric(P)
    bid<-m4_bid(b$bid_rub[map],requested,prev_net,prev_enroll,was_operating,cell$adaptive,eligible,cash,sub,cell$paid_weight,p);requested<-bid$requested;actual_bid<-bid$actual
    cash<-cash-sub-actual_bid;peak_gap<-pmax(peak_gap,-cash)
    rep_score<-(pos+p$reputation_prior/2)/(pos+neg+p$reputation_prior);vis<-m4_visibility(b$organic_score[map]*(1+p$rep_feedback*(rep_score-.5)),actual_bid,eligible,cell$paid_weight)
    new<-integer(0);assigned<-pre_cap<-cash_denied<-capacity_denied<-integer(P);upfront<-delivery<-numeric(P);tariff_counts<-integer(nrow(trf))
    if(t<=p$intake_months && p$leads>0 && any(eligible)) {
      ids<-(t-1)*p$leads+seq_len(p$leads); ends<-pmin(1,cumsum(vis)); ends[length(ends)]<-1;offer<-findInterval(tape[ids,"choice"],c(0,ends),rightmost.closed=FALSE,all.inside=TRUE);assigned<-tab(offer)
      for(j in which(eligible)) {
        z<-ids[offer==j];if(!length(z)) next
        pol<-if(typ[j]==1) policy$intensive_policy else policy$light_policy
        tc<-m4_tariff_choice(trf,experienced[z],budgets[z],belief[z],pol)
        pass<-tc>0 & tape[z,"admission"]<b$admission[typ[j]] & tape[z,"purchase"]<b$purchase[typ[j]]
        z<-z[pass];tc<-tc[pass];pre_cap[j]<-length(z);if(!length(z)) next
        ord<-order(tape[z,"seat"],z);z<-z[ord];tc<-tc[ord];free<-max(0,min(b$capacity[typ[j]],b$capacity[typ[j]]*p$training_months-sum(studying & assigned_provider==j)))
        if(free<=0) {capacity_denied[j]<-length(z);next}
        cost<-b$delivery_cost_rub[typ[j]]+b$other_variable_rub[typ[j]];admitted<-0L
        for(i in seq_along(z)) {if(admitted>=free) {capacity_denied[j]<-length(z)-i+1L;break}; delta<-trf$upfront_rub[tc[i]]*(1-p$royalty)-cost
          if(cash[j]+delta < -1e-7) {cash_denied[j]<-cash_denied[j]+1L;next}
          cash[j]<-cash[j]+delta;upfront[j]<-upfront[j]+trf$upfront_rub[tc[i]];delivery[j]<-delivery[j]+cost;assigned_provider[z[i]]<-j;tariff_id[z[i]]<-tc[i];tariff_counts[tc[i]]<-tariff_counts[tc[i]]+1L;new<-c(new,z[i]);admitted<-admitted+1L
        }
      }
      delay<-if(p$dropout_hazard==0) rep(Inf,length(new)) else floor(log1p(-tape[new,"drop"])/log1p(-p$dropout_hazard))+1
      isdrop[new]<-delay<=p$training_months;training_due[new]<-t+pmin(delay,p$training_months);studying[new]<-TRUE
    }
    all_tariffs<-all_tariffs+tariff_counts;enrolled<-tab(assigned_provider[new]);royalty<-p$royalty*(upfront-refunds+paid);receipts<-royalty+sub+actual_bid;net<-upfront-refunds+paid-delivery-receipts
    hist_net[t,]<-net;hist_operating[t,]<-operating & t<=p$intake_months;loss_streak<-ifelse(hist_operating[t,] & net<0,loss_streak+1,0);prev_net<-net;prev_enroll<-enrolled;was_operating<-hist_operating[t,]
    peak_gap<-pmax(peak_gap,-cash)
    rows[[t]]<-data.frame(month=t,provider=seq_len(P),type=typ,entry=entry,exit=exit,operating=as.integer(operating),eligible=as.integer(eligible),assigned=assigned,pre_capacity=pre_cap,enrolled=enrolled,cash_denied=cash_denied,capacity_denied=capacity_denied,dropped=tab(op[drop]),completed=tab(op[!drop]),qualified=tab(op[qual]),offers=tab(op[matched]),scheduled_starts=tab(jp),starts=starts,active_students=tab(assigned_provider[studying]),conduct=tab(op[conduct]),detected=dn,positive_reviews=pn,negative_reviews=nn,visibility=vis,capital_in=capital_in,upfront=upfront,refund=refunds,delivery=delivery,potential_booked=booked,cancelled=cancelled,due=due,collected=paid,unpaid=due-paid,outstanding=agg(assigned_provider[remaining>0],amount[remaining>0]*remaining[remaining>0]),booked_n=booked_n,cancelled_n=cancel_n,due_n=due_n,outstanding_n=agg(assigned_provider[remaining>0],remaining[remaining>0]),royalty=royalty,subscription=sub,requested_bid=requested,actual_bid=actual_bid,platform_receipts=receipts,mentor_net=net,cash=cash,funding_gap=pmax(0,-cash))
  }
  trace<-do.call(rbind,rows);m4_invariants(trace,p,cell,b)
  sums<-function(k) sum(trace[[k]]); enroll_by<-tapply(trace$enrolled,trace$provider,sum); total<-sum(enroll_by)
  light<-trace$type==2;intensive<-trace$type==1
  z<-data.frame(enrolled=total,offers=sums("offers"),starts=sums("starts"),dropouts=sums("dropped"),completed=sums("completed"),mentor_net=sums("mentor_net"),light_minus_intensive_net=sum(trace$mentor_net[light])-sum(trace$mentor_net[intensive]),platform_receipts=sums("platform_receipts"),postpay_collected=sums("collected"),postpay_unpaid=sums("unpaid"),postpay_cancelled=sums("cancelled"),postpay_booked=sums("potential_booked"),late_postpay=sum(trace$collected[trace$month>p$intake_months]),retained_upfront=sums("upfront")-sums("refund"),entries=sums("entry")-2,exits=sums("exit"),active_at_intake_end=sum(trace$operating[trace$month==p$intake_months]),ongoing_at_intake_end=sum(trace$active_students[trace$month==p$intake_months]),outstanding_at_intake_end=sum(trace$outstanding[trace$month==p$intake_months]),funding_gap=sum(peak_gap),capital_in=sums("capital_in"),terminal_cash=sum(cash),enrollment_hhi=if(total>0) sum((enroll_by/total)^2) else 0,total_bids=sums("actual_bid"),cash_denied=sums("cash_denied"),capacity_denied=sums("capacity_denied"),total_leads=N,interpretation=M4_MARK)
  for(j in seq_len(nrow(trf))) z[[paste0("enroll_",trf$tariff_id[j])]]<-all_tariffs[j]
  if(sum(all_tariffs)!=total) stop("tariff enrollment conservation")
  list(result=z,trace=if(keep_trace) trace else NULL)
}
# Every simulated provider-month must satisfy these independently recomputed ledgers.
m4_invariants <- function(z,p,cell,b) {
  fail<-function(s) stop("M4 invariant: ",s,call.=FALSE);tol<-1e-5
  if(any(!is.finite(as.matrix(z)))) fail("nonfinite")
  counts<-c("entry","exit","operating","eligible","assigned","pre_capacity","enrolled","cash_denied","capacity_denied","dropped","completed","qualified","offers","scheduled_starts","starts","active_students","conduct","detected","positive_reviews","negative_reviews","booked_n","cancelled_n","due_n","outstanding_n")
  if(any(as.matrix(z[counts])<0)||any(as.matrix(z[counts])%%1!=0)) fail("count domain")
  if(any(z$enrolled>z$pre_capacity|z$pre_capacity>z$assigned|z$offers>z$qualified|z$qualified>z$completed|z$scheduled_starts>z$offers|z$detected>z$conduct|z$conduct>z$completed)) fail("event subset")
  if(any(z$pre_capacity!=z$enrolled+z$cash_denied+z$capacity_denied)) fail("admission rationing")
  if(any(z$positive_reviews+z$negative_reviews>z$completed+z$dropped)) fail("review subset")
  if(any(z$eligible>z$operating)||any(z$enrolled[z$eligible==0]>0)||any(z$actual_bid[z$eligible==0]>tol)||any(z$visibility[z$eligible==0]>tol)) fail("eligibility")
  if(any(z$enrolled[z$month>p$intake_months]>0)||any(z$entry[z$month>p$intake_months]>0)||any(z$exit[z$month>p$intake_months]>0)||any(z$subscription[z$month>p$intake_months]>tol)||any(z$actual_bid[z$month>p$intake_months]>tol)) fail("drain intake or charges")
  if(any(tapply(z$assigned,z$month,sum)>p$leads)||any(tapply(z$offers,z$month,sum)>p$job_slots)||any(tapply(z$entry,z$month,sum)[-1]>1)) fail("market capacity")
  if(any(abs(tapply(z$visibility,z$month,sum)-as.numeric(tapply(z$eligible,z$month,sum)>0))>tol)) fail("visibility conservation")
  if(any(z$collected < -tol|z$due < -tol|z$cancelled < -tol|z$unpaid < -tol|z$potential_booked < -tol|z$outstanding < -tol)||any(abs(z$due-z$collected-z$unpaid)>tol)) fail("installment amount domain")
  if(any(z$actual_bid< -tol|z$actual_bid>p$bid_cap+tol)|| (cell$paid_weight==0 && any(z$actual_bid>tol))) fail("bid bounds")
  if(any(abs(z$mentor_net+z$platform_receipts+z$delivery-z$upfront+z$refund-z$collected)>tol)||any(abs(z$platform_receipts-z$royalty-z$subscription-z$actual_bid)>tol)||any(abs(z$royalty-p$royalty*(z$upfront-z$refund+z$collected))>tol)) fail("cash flow identities")
  if(any(abs(z$capital_in-cell$capital*z$entry)>tol)||any(abs(z$funding_gap-pmax(0,-z$cash))>tol)) fail("capital or gap")
  for(j in seq_len(p$max_providers)) {
    a<-z[z$provider==j,];ty<-unique(a$type[a$type>0]);if(length(ty)>1||sum(a$entry)>1||sum(a$exit)>1||any(cumsum(a$entry-a$exit)!=a$operating)) fail("entry exit lifecycle")
    if(any(cumsum(a$enrolled-a$dropped-a$completed)!=a$active_students)||tail(a$active_students,1)!=0) fail("student inventory")
    if(length(ty)&&(any(a$enrolled>b$capacity[ty])||any(a$active_students>b$capacity[ty]*p$training_months))) fail("mentor capacity")
    if(any(cumsum(a$scheduled_starts-a$starts)<0)||sum(a$scheduled_starts)!=sum(a$starts)) fail("start schedule")
    if(any(abs(cumsum(a$potential_booked-a$cancelled-a$due)-a$outstanding)>tol)||abs(tail(a$outstanding,1))>tol||any(cumsum(a$booked_n-a$cancelled_n-a$due_n)!=a$outstanding_n)||tail(a$outstanding_n,1)!=0) fail("salary obligation conservation")
    if(any(abs(cumsum(a$capital_in+a$mentor_net)-a$cash)>tol)) fail("cash balance conservation")
    if(sum(a$entry)==0&&any(a$enrolled+a$completed+a$dropped+a$starts+a$due_n>0)) fail("unused identity")
  }
  if(cell$entry_open==0&&sum(z$entry)!=2) fail("closed entry")
  invisible(TRUE)
}
m4_summary <- function(r,keys,metrics=M4_METRICS) {o<-m3_summary(r,keys,metrics);o$interpretation<-M4_MARK;o}
m4_paired <- function(r,factor,lo,hi) {
  keys<-setdiff(M4_FACTORS,factor);joint<-c(keys,"seed");a<-r[r[[factor]]==lo,c(joint,M4_METRICS),drop=FALSE];b<-r[r[[factor]]==hi,c(joint,M4_METRICS),drop=FALSE]
  if(!nrow(a)||anyDuplicated(a[joint])||anyDuplicated(b[joint])) stop("invalid pairs")
  z<-merge(a,b,by=joint,suffixes=c("_lo","_hi"));if(nrow(z)!=nrow(a)||nrow(z)!=nrow(b)) stop("unmatched seed panel")
  for(k in M4_METRICS) z[[k]]<-z[[paste0(k,"_hi")]]-z[[paste0(k,"_lo")]]
  o<-m4_summary(z,keys);o$contrast<-factor;o$low<-lo;o$high<-hi;o
}
m4_sensitivity <- function(r) {
  c<-aggregate(r[M4_METRICS],r[M4_FACTORS],mean)
  if(nrow(c)!=prod(vapply(c[M4_FACTORS],function(x)length(unique(x)),integer(1)))) stop("incomplete factorial")
  do.call(rbind,lapply(M4_METRICS,function(k){
    if(all(c[[k]]==c[[k]][1])) return(data.frame(model_id="M4",outcome=k,factor=M4_FACTORS,first_order=NA_real_,total_order=NA_real_,design_rows=nrow(c),weighting=M2_DESIGN,interpretation=M4_MARK,status="CONSTANT_OUTCOME_UNDEFINED"))
    z<-design_sensitivity(c,M4_FACTORS,k,"M4");z$interpretation<-M4_MARK;z$status<-"FINITE_DESIGN_CELL_MEAN";z
  }))
}
run_m4_design <- function(input,progress=FALSE) {
  p<-input$params; seeds<-p$seed_start+seq_len(p$replicates)-1L;tapes<-lapply(seeds,function(s)m4_tape(p,s));d<-input$design
  rows<-vector("list",nrow(d)*length(seeds)); traces<-list();n<-0L
  for(i in seq_len(nrow(d))) {
    for(j in seq_along(seeds)) {
      keep<-j==1&&i %in% c(1,nrow(d));z<-m4_simulate(input,d[i,,drop=FALSE],p,seeds[j],tapes[[j]],keep)
      n<-n+1L;rows[[n]]<-cbind(d[i,,drop=FALSE],seed=seeds[j],z$result)
      if(keep) traces[[length(traces)+1L]]<-cbind(cell_id=d$cell_id[i],seed=seeds[j],z$trace,interpretation=M4_MARK)
    }
    if(progress&&i%%32==0) cat("M4 cells complete:",i,"/",nrow(d),"\n")
  }
  r<-do.call(rbind,rows);summ<-m4_summary(r,c("cell_id",M4_FACTORS));sens<-m4_sensitivity(r)
  list(runs=r,summary=summ,sensitivity=sens,paid=m4_paired(r,"paid_weight",0,1),adaptive=m4_paired(r,"adaptive",0,1),entry=m4_paired(r,"entry_open",0,1),delay=m4_paired(r,"start_lag",1,3),trace=do.call(rbind,traces))
}
run_m4_stress <- function(input) {
  d<-input$design;ix<-which(with(d,world_id=="strong_training_return"&policy_id=="both_menu"&paid_weight==1&adaptive==1&capital==300000&start_lag==3&collection==.8&entry_open==1));if(length(ix)!=1) stop("missing stress reference")
  rows<-list();seeds<-input$params$seed_start+seq_len(input$params$replicates)-1L
  for(i in seq_len(nrow(input$stress))) for(seed in seeds) {s<-input$stress[i,];p<-input$params;p[[s$key]]<-s$value;z<-m4_simulate(input,d[ix,,drop=FALSE],p,seed);rows[[length(rows)+1L]]<-cbind(stress_id=s$stress_id,key=s$key,value=s$value,seed=seed,z$result)}
  r<-do.call(rbind,rows);list(runs=r,summary=m4_summary(r,c("stress_id","key","value")))
}
write_m4 <- function(root=".",out="results-m4",progress=TRUE) {
  if(file.exists(out)) {if(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))) stop("output directory must be new or empty")} else if(!dir.create(out,recursive=TRUE,showWarnings=FALSE)) stop("cannot create output")
  x<-load_m4(root);z<-run_m4_design(x,progress);s<-run_m4_stress(x)
  tr<-x$tariffs;tr$nominal_contingent_low<-tr$rate_each_salary*tr$number_salaries*tr$advertised_salary_low_rub;tr$nominal_contingent_high<-tr$rate_each_salary*tr$number_salaries*tr$advertised_salary_high_rub;tr$interpretation<-"ADVERTISED_ARITHMETIC_NOT_COLLECTED_REVENUE"
  tables<-list(m4_runs=z$runs,m4_cell_summary=z$summary,m4_sensitivity=z$sensitivity,m4_paired_paid=z$paid,m4_paired_adaptive=z$adaptive,m4_paired_entry=z$entry,m4_paired_delay=z$delay,m4_trace_examples=z$trace,m4_stress_runs=s$runs,m4_stress_summary=s$summary,m4_tariff_reference=tr)
  for(k in names(tables)) write.csv(tables[[k]],file.path(out,paste0(k,".csv")),row.names=FALSE,fileEncoding="UTF-8")
  rel<-c("data/sources.csv","data/observations.csv","data/claims.csv","config/axes.csv","config/providers.csv","config/policies.csv","data/industry-benchmarks.csv","data/industry-context.csv","config/m2-axes.csv","config/parameter-provenance.csv","config/m2-provider-worlds.csv","config/m3-design.csv","config/m3-axes.csv","config/m3-conduct-worlds.csv","config/m3-stress.csv","data/m3-stakeholder-evidence.csv","data/m3-stakeholder-context.csv","data/m3-advertised-tariffs.csv","config/m4-design.csv","config/m4-axes.csv","config/m4-tariff-policies.csv","config/m4-stress.csv")
  dir.create(file.path(out,"inputs"));for(f in rel) if(!file.copy(file.path(root,f),file.path(out,"inputs",basename(f)))) stop("snapshot copy failed")
  writeLines(c("# M4 adaptive synthetic market", "NO empirical calibration, causal or prevalence estimate.",paste("Design cells:",nrow(x$design)),paste("Replicates per cell:",x$params$replicates),paste("Main simulations:",nrow(z$runs)),paste("OAT stress runs:",nrow(s$runs)),"Published Go tariffs are exact advertised structures; salary and all behavior are hypothetical. MCSE is simulation noise only. Negative cash is unresolved funding gap, not external funding. All training and salary schedules drained."),file.path(out,"SUMMARY.md"));writeLines(capture.output(sessionInfo()),file.path(out,"session-info.txt"));invisible(tables)
}
