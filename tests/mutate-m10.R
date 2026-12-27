original<-paste(readLines("R/m10.R",warn=FALSE),collapse="\n")
mutants<-list(
 high_experience_false=c('if(s$experience[j]==0){','if(TRUE){','FAIL M10: binary experience restriction'),
 truth_disabled=c('x[,"a"]*as.numeric(!truth)','x[,"a"]','M10 invariant: truth and zero capacity'),
 participation_ignored=c('m[,z$novice,drop=FALSE]*x[,"o"]','m[,z$novice,drop=FALSE]','FAIL M10: outside participation'),
 invalid_denominator=c('access<-m10_ratio(nr,z$novice_potential)','access<-m10_ratio(nr,np)','FAIL M10: fixed potential denominator'),
 privileged_signal=c('m10_ratio(high,pool)-.5','m10_ratio(false,pool)-.5','FAIL M10: public candidate feedback'),
 pressure_reversed=c('c$opp_ref-rate','rate-c$opp_ref','FAIL M10: public candidate feedback'),
 deterrence_removed=c('-c$deterrence*fshare','-0*fshare','FAIL M10: public candidate feedback'),
 entry_reversed=c('c$entry_beta*(rate-c$opp_ref)','c$entry_beta*(c$opp_ref-rate)','FAIL M10: truthful participation feedback'),
 oracle_trust=c('m9_trust(x[,"trust"],vf,hf,rep(c$trust_rate,n))','m9_trust(x[,"trust"],pool,false,rep(c$trust_rate,n))','FAIL M10: observed trust update'),
 static_audit=c('pp$audit_floor+(pp$audit_cap-pp$audit_floor)*response','pp$audit_floor','FAIL M10: adaptive employer audit'),
 static_test=c('pp$test_floor+(pp$test_cap-pp$test_floor)*response','pp$test_floor','FAIL M10: adaptive employer assessment'),
 test_cost_ignored=c('(1+c$test_multiplier*x[,"test"])','(1+0*x[,"test"])','FAIL M10: assessment intensity cost'),
 reopening_removed=c('vacancy=z$basevac+pp$reopen*bad','vacancy=z$basevac','FAIL M10: replacement recursion'),
 fee_without_retention=c('(mr+(mh-mr)*pp$post_fail)*z$due*z$q','mh*z$due*z$q','FAIL M10: post collection'),
 transfer_double=c('contrib<-z$net+post-royalty-z$delivery','contrib<-z$net+post-z$delivery','M10 invariant: transfer cancellation'),
 zero_capacity_screen=c('screened<-m*active','screened<-m','M10 invariant: truth and zero capacity'),
 pulse_permanent=c('t>=c$pulse_first&t<=c$pulse_last','t>=c$pulse_first','FAIL M10: pulse window restoration'),
 wrong_drift=c('drift<-pmax(drift,apply(d,1,max))','drift<-pmax(drift,apply(d,1,min))','FAIL M10: late drift max'),
 inactive_equilibrium=c('distinct=active&endogenous&stable','distinct=endogenous&stable','FAIL M10: inactive worlds not distinct market endpoints'),
 frozen_equilibrium=c('distinct=active&endogenous&stable','distinct=active&stable','FAIL M10: frozen propensity not endogenous multiplicity'),
 unstable_equilibrium=c('stable[,1]&stable[,2]&abs(e','stable[,1]&abs(e','FAIL M10: nonstationary not equilibrium'),
 loss_reversed=c('novice_loss=th("novice_retained")-hi("novice_retained")','novice_loss=hi("novice_retained")-th("novice_retained")','FAIL M10: signed paired effects'))
run<-function(p)suppressWarnings(system2(file.path(R.home("bin"),"Rscript"),c("--vanilla","tests/test-m10.R"),env=paste0("M10_CODE=",shQuote(p)),stdout=TRUE,stderr=TRUE))
o<-run("R/m10.R");stopifnot(is.null(attr(o,"status")),any(grepl("PASS:",o,fixed=TRUE)))
for(k in names(mutants)){m<-mutants[[k]];stopifnot(grepl(m[1],original,fixed=TRUE),length(gregexpr(m[1],original,fixed=TRUE)[[1]])==1L);p<-tempfile("m10-mutant",fileext=".R");writeLines(sub(m[1],m[2],original,fixed=TRUE),p);o<-run(p);unlink(p);if(is.null(attr(o,"status"))||!any(grepl(m[3],o,fixed=TRUE))){cat(o,sep="\n");stop("mutant not killed by designated semantic witness: ",k)};cat("KILLED",k,"by",m[3],"\n")}
cat("PASS:",length(mutants),"designated M10 semantic mutants\n")
