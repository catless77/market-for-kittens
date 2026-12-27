#!/usr/bin/env Rscript
source("R/model.R",encoding="UTF-8")
source("R/pipeline.R",encoding="UTF-8")
count <- 0L
check <- function(x, label) {
  if (!isTRUE(x)) stop("FAIL: ",label,call.=FALSE)
  count <<- count+1L
}
near <- function(x,y,label,tol=1e-8) check(isTRUE(all.equal(x,y,tolerance=tol,
                                                  check.attributes=FALSE)),label)
must_error <- function(expr,label) {
  failed <- tryCatch({force(expr); FALSE},error=function(e) TRUE)
  check(failed,label)
}
# Independent exact arithmetic and semantic counterexamples.
en <- implied_enrollment(2550,.2,.7,1,1)
near(en$implied_enrollment,2550/.14,"conditional enrollment")
near(en$implied_placements,2550/.7,"conditional placements")
near(implied_enrollment(100,.5,1,1,2)$implied_enrollment,100,"multiplicity changes count")
check(implied_enrollment(100,.2,.5)$implied_enrollment >
      implied_enrollment(100,.4,.5)$implied_enrollment,"placement monotonicity")
must_error(implied_enrollment(100,0,.5),"zero placement invalid")
must_error(implied_enrollment(100,.5,0),"zero coverage invalid")
must_error(implied_enrollment(100,.5,.5,1.1),"bad authenticity invalid")
must_error(implied_enrollment(100,.5,.5,1,.5),"bad multiplicity invalid")
q <- negative_q(.3,.95,1)
near(q,.015,"settled complaints excluded")
near(published_negative_share(.2,q,.7),.003/.563,"forward negative share")
d <- implied_dissatisfaction(.0052,q,.7)
near(published_negative_share(d,q,.7),.0052,"inverse forward closure")
check(implied_dissatisfaction(.0052,.015,.7) >
      implied_dissatisfaction(.0052,.3,.7),"same review share different dissatisfaction")
must_error(implied_dissatisfaction(.0052,0,.7),"zero q-negative inverse not identified")
must_error(published_negative_share(.5,0,0),"empty published denominator invalid")
must_error(negative_q(.3,1.1),"bad settlement invalid")
near(tariff_break_even(230000,860000,1,1),230/860,"tariff break-even no losses")
check(tariff_break_even(230000,860000,.5,.7)>tariff_break_even(230000,860000,1,1),
      "collection and time make break-even harder")
must_error(tariff_break_even(1,0,1,1),"zero conditional fee invalid")
near(acquisition_cost(300000,30,1,.3)$acquisition_cost_rub,300000/9,"CAC")
near(acquisition_cost(300000,30,.5,.3)$acquisition_cost_rub,300000/4.5,"CAC selective")
near(acquisition_cost(300000,30,1/3,.3)$acquisition_cost_rub,100000,"CAC two-thirds rejected")
must_error(acquisition_cost(0,30,0,.3),"undefined cost per zero customer")
near(incremental_quality_margin(200000,.4,.8,1,80000),-16000,"quality cost premium")
near(incremental_quality_margin(200000,.4,.8,1,80000,20000),4000,"reputation flips sign")
must_error(incremental_quality_margin(200000,1.1,.8,1,80000),"invalid delta-p")
m1 <- unit_economics(70000,200000,.5,.8,1,0,1,100000)
m2 <- unit_economics(70000,200000,.1,.8,1,0,1,20000)
near(m1$unit_contribution_rub,50000,"intensive illustrative margin")
near(m2$unit_contribution_rub,66000,"light illustrative margin")
m3 <- unit_economics(100,200,.5,1,1,.1,1,20,0,.1,.2)
near(m3$unit_contribution_rub + m3$transaction_fee_pv_rub + 20,190,"PV accounting conservation")
must_error(unit_economics(c(1,2),c(1,2,3),.5,1,1,0,1,0),"reject incompatible recycling")
input <- load_inputs(".")
check(nrow(input$claims)==9,"exact H01-H09 register")
near(sum(input$observations$value[match(c("STATS_NO_EXP","STATS_WITH_EXP","STATS_SWITCH"),
       input$observations$obs_id)]),1,"displayed selected case fractions consistent")
pol <- input$policies[1,,drop=FALSE]
r <- market_policy(input$providers,pol)
near(sum(r$visibility_share),1,"visibility conservation")
near(sum(r$expected_leads),pol$lead_pool,"lead conservation")
check(all(r$expected_customers <= r$potential_customers),"capacity applies")
check(all(r$expected_eventual_placements <= r$expected_customers),"placements <= customers")
near(r$visibility_share,c(2/3,1/3),"organic share independent of bids")
p2 <- input$policies[which(input$policies$policy_id=="auction_only"),,drop=FALSE]
rr <- market_policy(input$providers,p2)
near(rr$visibility_share,c(1/3,2/3),"pure bid share reverses visibility")
check(rr$visibility_share[2]>r$visibility_share[2],"paid weighting can favor light provider")
p_bad <- p2; p_bad$bid_scale <- 0
must_error(market_policy(input$providers,p_bad),"infeasible auction")
low_cap <- input$providers; low_cap$capacity <- 1
rz <- market_policy(low_cap,pol)
check(all(rz$expected_customers<=1) && sum(rz$capacity_unserved)>0,"capacity losses recorded")
# Full replay and schema invariants.
o1 <- tempfile("model-run-"); o2 <- tempfile("model-run-")
ans <- write_analysis(".",o1)
write_analysis(".",o2)
for (nm in names(ans)) {
  f <- paste0(nm,".csv")
  check(identical(readLines(file.path(o1,f),warn=FALSE),
                  readLines(file.path(o2,f),warn=FALSE)),paste("deterministic replay",nm))
  if (startsWith(nm,"m1_"))
    check(all(ans[[nm]]$interpretation==MARK),paste("scenario labels",nm))
}
check(nrow(ans$m1_offer_coverage)==2*7*4*3*3,"offer grid size")
check(nrow(ans$m1_review_selection)==4*4*4*2,"review grid size")
near(ans$m1_review_selection$reconstructed_negative_share,
     ans$m1_review_selection$reported_negative_share,"all inverse scenarios close")
check(setequal(unique(ans$m1_offer_coverage$anchor_id),c("ANTON_OFFER_2026","STATS_CASES")),
      "counts remain separate anchors")
must_error(write_analysis(".",o1),"nonempty outputs not overwritten")
unlink(c(o1,o2),recursive=TRUE)
cat("PASS:",count,"assertions; M0/M1 source-level/runtime checks complete.\n")
