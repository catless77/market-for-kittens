options(warn=2)
source("R/m4-wave2.R")
x<-w2_read("."); z<-w2_nominal(x); n<-0L
check<-function(ok){stopifnot(isTRUE(ok));n<<-n+1L}
reject<-function(mut){check(inherits(try(w2_validate(mut),silent=TRUE),"try-error"))}
val<-function(id,salary=NA_real_,prior=NA_real_,months=0){
  a<-z$scenarios
  eq<-function(x,y)if(is.na(y))is.na(x) else !is.na(x)&x==y
  a<-a[a$tariff_id==id & eq(a$salary_base,salary)&eq(a$prior_salary,prior)&a$fee_months==months,]
  stopifnot(nrow(a)==1);a$nominal_total
}
check(nrow(x$sources)==15L&&nrow(x$tariffs)==69L)
check(nrow(x$claims)==25L&&nrow(x$observations)==13L)
check(length(unique(z$scenarios$tariff_id))==61L&&nrow(z$excluded)==8L)
check(sum(x$tariffs$source_id=="C16")==21L)
check(val("W2-NO2",300000)==575000) # 80k plus 50%,50%,50%,15%
check(val("W2-NI02",300000)==580000)
check(val("W2-N00")==50000)
check(val("W2-D01",300000)==650000)
check(val("W2-U03",300000)==350000)
check(val("W2-S04",300000)==239977)
check(val("W2-V02",6000)==15800)
check(val("W2-V03",6000)==18800)
check(val("W2-V05",6000)==14800)
check(val("W2-F01",300000,months=3)==622500)
check(val("W2-F01",300000,months=6)==645000)
check(val("W2-F04",300000,200000)==340000)
check(val("W2-F04",200000,300000)==40000)
check(val("W2-F05",300000,200000)==310000)
check(val("W2-F06",months=4)==160000)
check(val("W2-AD01",300000)==385000)
check(!any(z$scenarios$tariff_id %in% c("W2-S05","W2-S06","W2-S07","W2-M05","W2-1C01","W2-A01","W2-A02","W2-A03")))
check(all(z$scenarios$salary_base[z$scenarios$fee_currency=="USD"&!is.na(z$scenarios$salary_base)] %in% c(4000,6000,8000)))
check(all(z$scenarios$nominal_contingent[z$scenarios$postpay_kind=="none"]==0))
check(all(z$scenarios$interpretation==W2_MARK))
# Mutations of semantic assumptions/materialized data must be rejected.
m<-x;m$tariffs$total_multiple[m$tariffs$tariff_id=="W2-NO2"]<-1.5;reject(m)
m<-x;m$tariffs$rate_schedule[m$tariffs$tariff_id=="W2-NO2"]<-NA;reject(m)
m<-x;m$tariffs$status[m$tariffs$tariff_id=="W2-S05"]<-"advertised";reject(m)
m<-x;m$tariffs$status[m$tariffs$tariff_id=="W2-1C01"]<-"advertised";reject(m)
m<-x;m$tariffs$upfront[m$tariffs$tariff_id=="W2-A01"]<-39900;reject(m)
m<-x;m$tariffs$source_id[1]<-"C10";reject(m)
m<-x;m$tariffs$salary_basis[m$tariffs$tariff_id=="W2-F04"]<-"net_offer";reject(m)
m<-x;m$tariffs$recurring_months[m$tariffs$tariff_id=="W2-F06"]<-0;reject(m)
m<-x;m$tariffs$tariff_id[2]<-m$tariffs$tariff_id[1];reject(m)
cat("PASS:",n,"wave2 evidence, arithmetic and semantic rejection assertions\n")
