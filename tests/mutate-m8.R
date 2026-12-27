original<-paste(readLines("R/m8.R",warn=FALSE),collapse="\n")
mutants<-list(
 halton_wrong=c('x<-0;f<-1/base','x<-0;f<-1','FAIL M8: radical inverse'),
 exact_midpoint_lost=c('v[u==.5]<-(lo[u==.5]+hi[u==.5])/2;v','v','FAIL M8: exact M7 joint point replay'),
 order_removed=c('q[ordered,2:3]<-U[ordered,5:6,drop=FALSE]*q[ordered,1]','q[ordered,2:3]<-q[ordered,2:3]','FAIL M8: exact M7 joint point replay'),
 cost_shared_removed=c('k[coupled,2:3]<-k[coupled,1]','k[coupled,2:3]<-k[coupled,2:3]','M8 infeasible joint point'),
 allow_invalid_coordinates=c('any(!is.finite(U)|U<0|U>1)','FALSE','FAIL M8: reject out of box'),
 no_share_guard=c(']&!is.na(v[i,"Wshare"])',' ]','FAIL M8: weak share guards'),
 regret_reversed=c('r<-best-v','r<-v-best','M8 regret domain'),
 pareto_tie_as_dominance=c('&&any(x[j,]<x[i,]-M8_EPS)','&&TRUE','FAIL M8: Pareto strict improvement with ties'),
 initial_absence_displaced=c('weak&init>=.1-M8_EPS&!empty','weak&!empty','FAIL M8: initially absent and collapse excluded from displacement'),
 paired_reversed=c('rep(TRUE,length(val)),other-val,val,other','rep(TRUE,length(val)),val-other,val,other','FAIL M8: matched paid direction'),
 local_favorable=c('take<-q[which(val<best[q]-M8_EPS)]','take<-q[which(val>best[q]+M8_EPS)]','FAIL M8: local strictly adverse witness'),
 boundary_contamination=c('d<-d[d$domain!="boundary",]','d<-d','FAIL M8: boundary excluded from preservation robustness'),
 total_order_reversed=c('total<-1-mean((colMeans(t)-mean(x))^2)/var','total<-mean((colMeans(t)-mean(x))^2)/var','FAIL M8: finite tensor main factor'),
 zero_class_injected=c('p$w_initial<-ctx$w_initial','p$w_initial<-max(.01,ctx$w_initial)','FAIL M8: zero initial class absorbing'))
run<-function(path)suppressWarnings(system2(file.path(R.home("bin"),"Rscript"),c("--vanilla","tests/test-m8.R"),env=paste0("M8_CODE=",shQuote(path)),stdout=TRUE,stderr=TRUE))
base<-run("R/m8.R");stopifnot(is.null(attr(base,"status")),any(grepl("PASS:",base,fixed=TRUE)))
for(name in names(mutants)){m<-mutants[[name]];stopifnot(grepl(m[1],original,fixed=TRUE),length(gregexpr(m[1],original,fixed=TRUE)[[1]])==1L);p<-tempfile("m8-mutant",fileext=".R");writeLines(sub(m[1],m[2],original,fixed=TRUE),p);o<-run(p);unlink(p);if(is.null(attr(o,"status"))||!any(grepl(m[3],o,fixed=TRUE))){cat(o,sep="\n");stop("mutant not killed by designated semantic witness: ",name)};cat("KILLED",name,"by",m[3],"\n")}
cat("PASS:",length(mutants),"designated M8 semantic mutants\n")
