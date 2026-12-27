# Designated semantic mutations on temporary source copies, never the tracked source.
original<-paste(readLines("R/m7.R",warn=FALSE),collapse="\n")
mutants<-list(
  no_redistribution=c('for(i in 1:3) {\n    left<-','for(i in 1:1) {\n    left<-','M7 allocation conservation'),
  premature_settlement=c('qpost[[t+lag]]<-pay$post*en;qloss[[t+lag]]<-pay$loss*en\n      book_post<-book_post+qpost[[t+lag]];book_loss<-book_loss+qloss[[t+lag]]','qpost[[t+lag-1]]<-pay$post*en;qloss[[t+lag-1]]<-pay$loss*en\n      book_post<-book_post+qpost[[t+lag-1]];book_loss<-book_loss+qloss[[t+lag-1]]','FAIL M7: no premature contingent cash'),
  no_drain=c('for(t in seq_len(end)) {','for(t in seq_len(horizon)) {','M7 invariant: complete settlement drain'),
  closed_entry_ignored=c('if(p$entry=="responsive"&&t>=c$entry_start) {','if(t>=c$entry_start) {','FAIL M7: closed entry no capital expansion'),
  cap_ignored=c('room<-pmin(c$entry_step,pmax(c$capacity_limit-rowSums(K),0))','room<-rep(c$entry_step,n)','M7 invariant: capacity ceiling'),
  cash_constraint_ignored=c('cap<-pmin(K,ifelse(margin< -M7_EPS,pmax(cash,0)/pmax(-margin,M7_EPS),K));dim(cap)<-dim(K)','cap<-K;dim(cap)<-dim(K)','M7 invariant: financed intake cash'),
  loss_added=c('op<-due_post-due_loss-sub-bid+fixed-delivery','op<-due_post+due_loss-sub-bid+fixed-delivery','M7 invariant: cash ledger'),
  empty_as_zero=c('share<-K/ifelse(total>M7_EPS,total,NA_real_)','share<-K/ifelse(total>M7_EPS,total,1)','FAIL M7: empty market share undefined'),
  shared_cost_ignored=c('if(L$coupled)k[,]<-(L$kl[,"W"]+L$kh[,"W"])/2','if(FALSE)k[,]<-(L$kl[,"W"]+L$kh[,"W"])/2','M7 infeasible simultaneous witness'),
  order_ignored=c('if(L$ordered) {\n    if(mode=="center")','if(FALSE) {\n    if(mode=="center")','M7 infeasible simultaneous witness'),
  incomplete_promoted=c('W_displacement_all=if(valid&&nonempty)','W_displacement_all=if(TRUE)','FAIL M7: incomplete not promoted'),
  no_adaptive_bids=c('if(t>1)request<-','if(FALSE)request<-','FAIL M7: adaptive request correspondence'))
run<-function(path)suppressWarnings(system2(file.path(R.home("bin"),"Rscript"),c("--vanilla","tests/test-m7.R"),env=paste0("M7_CODE=",shQuote(path)),stdout=TRUE,stderr=TRUE))
base<-run("R/m7.R");stopifnot(is.null(attr(base,"status")),any(grepl("PASS:",base,fixed=TRUE)))
for(name in names(mutants)) {
  m<-mutants[[name]];stopifnot(grepl(m[1],original,fixed=TRUE),length(gregexpr(m[1],original,fixed=TRUE)[[1]])==1L)
  path<-tempfile("m7-mutant",fileext=".R");writeLines(sub(m[1],m[2],original,fixed=TRUE),path);out<-run(path);unlink(path)
  if(is.null(attr(out,"status"))||!any(grepl(m[3],out,fixed=TRUE))){cat(out,sep="\n");stop("mutant not killed by designated semantic witness: ",name)}
  cat("KILLED",name,"by",m[3],"\n")
}
cat("PASS:",length(mutants),"designated M7 semantic mutants\n")
