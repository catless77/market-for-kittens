# Isolated temporary copies, all mutants must die by the designated semantic assertion.
original<-paste(readLines("R/m6.R",warn=FALSE),collapse="\n")
mutants<-list(
  ignore_order=c('if(L$ordered && j=="W") qhi<-rep(0,nrow(z))','if(FALSE && j=="W") qhi<-rep(0,nrow(z))',"ordered flex shared fraction upper"),
  deny_coupled_parity=c('if(L$coupled){klo<-rep(0,nrow(z));khi<-klo}','if(FALSE){klo<-rep(0,nrow(z));khi<-klo}',"ordered flex shared fraction upper"),
  add_loss=c('hi<-pre_hi-v*(L$ll[,i]-L$lh[,j])','hi<-pre_hi+v*(L$ll[,i]-L$lh[,j])',"incremental loss reduces contribution"),
  wrong_loss_base=c('v<-z$V','v<-z$C',"incremental loss reduces contribution"),
  zero_gross_floor=c('ifelse(impossible,Inf,','ifelse(impossible,0,',"positive saving at zero gross no finite fraction"),
  classify_weak_as_strict=c('ifelse(hi< -M6_TOL,"strict_negative"','ifelse(hi<=M6_TOL,"strict_negative"',"ties not strict"),
  reverse_hull=c('lower<-do.call(pmin,as.data.frame(lm0))','lower<-do.call(pmax,as.data.frame(lm0))',"finite hull attained witnesses"),
  ignore_missing_world=c('ifelse(n<expected,"incomplete"','ifelse(FALSE,"incomplete"',"undefined not promoted"),
  unconstrained_endpoint_witness=c('if(j=="W" && upper) q["W"]<-q[i]','if(FALSE && upper) q["W"]<-q[i]',"feasible endpoint witness"),
  invert_sensitivity=c('t<-1-component(y,keys[[j]]$rest)/v','t<-component(y,keys[[j]]$rest)/v',"finite design analytic main factor"))
run<-function(path)suppressWarnings(system2(file.path(R.home("bin"),"Rscript"),c("--vanilla","tests/test-m6.R"),env=paste0("M6_CODE=",shQuote(path)),stdout=TRUE,stderr=TRUE))
base<-run("R/m6.R");stopifnot(is.null(attr(base,"status")),any(grepl("PASS:",base,fixed=TRUE)))
for(name in names(mutants)) {
  z<-mutants[[name]];stopifnot(length(gregexpr(z[1],original,fixed=TRUE)[[1]])==1L,grepl(z[1],original,fixed=TRUE))
  path<-tempfile("m6-mutant-",fileext=".R");writeLines(sub(z[1],z[2],original,fixed=TRUE),path)
  out<-run(path);unlink(path)
  if(is.null(attr(out,"status"))||!any(grepl(paste("FAIL M6:",z[3]),out,fixed=TRUE))){cat(out,sep="\n");stop("mutant not killed by designated semantic witness: ",name)}
  cat("KILLED",name,"by",z[3],"\n")
}
cat("PASS:",length(mutants),"designated M6 semantic mutants\n")
