# Mutation qualification of the real implementation; temporary copies only.
original <- paste(readLines("R/m5.R",warn=FALSE),collapse="\n")
mutants <- list(
  delay=c("start_pay <- placement+if(fragile)3L else 1L","start_pay <- placement","first salary delay"),
  freeze_earned=c('ifelse(tr$kind[due_idx]=="earned_salary",current_salary[due_idx],base[due_idx])','ifelse(tr$kind[due_idx]=="earned_salary",start_salary[due_idx],base[due_idx])',"known pause and earned replacement salary"),
  cancel_pause=c('tr$loss[lost]=="unknown" & fragile','rep(TRUE,length(lost))',"known pause and earned replacement salary"),
  omit_credit=c('tr$multiple[rec]*scale[rec]*current_salary[rec]-paid[rec]','tr$multiple[rec]*scale[rec]*current_salary[rec]',"recalculation credits already paid"),
  delta_floor=c('pmax(0,salary-prior)','salary-prior',"delta cannot be negative"),
  trust_unmatched=c('matched <- paste(t$market,t$provider) %in% paste(x$matches$market,x$matches$source_id)','matched <- rep(TRUE,nrow(t))',"unlinked cross specialty not known"),
  admit_mixed=c('if(z$admission=="mixed_no_total"||z$admission=="floor_only") post <- rep(NA_real_,nrow(g))','if(z$admission=="mixed_no_total") post <- rep(0,nrow(g)) else if(z$admission=="floor_only") post <- rep(NA_real_,nrow(g))',"no mixed currency total"),
  no_mnar_shift=c('c(cheap=.65,exchangeable=1,expensive=1.35)','c(cheap=1,exchangeable=1,expensive=1)',"MNAR outside-support price shifts"),
  no_role_proxy=c('min(1.25,max(.35,share[1]/.07))','1',"no experience proxy executed"))
run <- function(path) {
  suppressWarnings(system2(file.path(R.home("bin"),"Rscript"),c("--vanilla","tests/test-m5.R"),
    env=paste0("M5_CODE=",shQuote(path)),stdout=TRUE,stderr=TRUE))
}
base <- run("R/m5.R"); stopifnot(is.null(attr(base,"status")),any(grepl("PASS:",base,fixed=TRUE)))
for(name in names(mutants)) {
  z <- mutants[[name]]; stopifnot(length(gregexpr(z[1],original,fixed=TRUE)[[1]])==1L,grepl(z[1],original,fixed=TRUE))
  path <- tempfile("m5-mutant-",fileext=".R"); writeLines(sub(z[1],z[2],original,fixed=TRUE),path)
  out <- run(path); unlink(path)
  if(is.null(attr(out,"status")) || !any(grepl(paste("FAIL M5:",z[3]),out,fixed=TRUE))) {
    cat(out,sep="\n"); stop("mutant was not killed by designated semantic witness: ",name)
  }
  cat("KILLED",name,"by",z[3],"\n")
}
cat("PASS:",length(mutants),"designated semantic mutants\n")
