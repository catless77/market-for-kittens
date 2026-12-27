#!/usr/bin/env Rscript
# Conditional nominal arithmetic only; no common salary basis or equal quality implied.
args <- commandArgs(trailingOnly=TRUE)
if(length(args)>1) stop("Usage: Rscript --vanilla run-m4-comparators.R [new-output-dir]")
out <- if(length(args)) args[1] else "results-m4-comparators"
s <- read.csv("data/m4-comparator-sources.csv",fileEncoding="UTF-8")
t <- read.csv("data/m4-comparator-tariffs.csv",fileEncoding="UTF-8")
stopifnot(!anyDuplicated(s$source_id),!anyDuplicated(t$tariff_id),
          all(t$source_id %in% s$source_id[s$access=="accessible"]),
          all(is.finite(t$upfront_rub)),all(is.finite(t$monthly_rub)),
          all(is.finite(t$total_salary_multiple)),
          all(t$upfront_rub>=0 & t$monthly_rub>=0 & t$total_salary_multiple>=0),
          all(t$salary_basis %in% c("net","net_base","none","unspecified")),
          all(t$status %in% c("advertised","ambiguous_display","dated_promotion")),
          all((t$salary_basis=="none") == (t$total_salary_multiple==0)))
x <- merge(t,expand.grid(salary_base_rub=c(200000,300000,400000),fee_months=c(3,6)),by=NULL)
x$nominal_total_rub <- x$upfront_rub+x$monthly_rub*x$fee_months+x$total_salary_multiple*x$salary_base_rub
x$interpretation <- "HYPOTHETICAL_FULL_NOMINAL_CHARGE_NOT_ACTUAL_PAYMENT_OR_COMPARABLE_QUALITY"
x <- x[order(x$tariff_id,x$salary_base_rub,x$fee_months),]
stopifnot(nrow(x)==6*nrow(t),
          all(x$nominal_total_rub[x$tariff_id=="A03"]==230000),
          x$nominal_total_rub[x$tariff_id=="L01"&x$salary_base_rub==300000&x$fee_months==6]==761400,
          all(x$nominal_total_rub[x$tariff_id=="S03"&x$salary_base_rub==300000]==550000))
if(file.exists(out)&&(!dir.exists(out)||length(list.files(out,all.files=TRUE,no..=TRUE))))stop("output directory must be new or empty")
dir.create(out,recursive=TRUE,showWarnings=FALSE)
write.csv(x,file.path(out,"nominal_scenarios.csv"),row.names=FALSE)
stopifnot(all(file.copy(c("data/m4-comparator-sources.csv","data/m4-comparator-tariffs.csv"),out)))
cat("Completed",nrow(x),"nominal comparator scenarios\n")
