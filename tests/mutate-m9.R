original<-paste(readLines("R/m9.R",warn=FALSE),collapse="\n")
mutants<-list(
 support_class_wrong=c('W=(1-p$fac)*p$c0','W=(1-p$fac)*(1-p$c0)','class shares and completion'),
 knowledge_G_removed=c('G=share[,"G"],X=','G=rep(0,n),X=','FAIL M9: conditional integrity and knowledge'),
 late_awareness_removed=c('p$kB+(1-p$kB)*c$late_adoption','p$kB+(1-p$kB)','FAIL M9: adoption conditional on support and prior knowledge'),
 quality_assumed_by_label=c('X=p$qC0,B=p$qC0','X=p$qC1,B=p$qC1','FAIL M9: competence not equated with integrity'),
 truth_not_suppressed=c('if(truth)rep(FALSE,ns)else s$Fstar==1','s$Fstar==1','paired latent cohort and truth intervention'),
 signal_priority_removed=c('wh<-h*(1+weight*trust)','wh<-h','FAIL M9: observable-only weighted allocation'),
 oracle_skill_priority=c('pass<-interview*(skillmat*p$pass_hi+(1-skillmat)*p$pass_lo)','interview<-interview*(.5+.5*skillmat);pass<-interview*(skillmat*p$pass_hi+(1-skillmat)*p$pass_lo)','FAIL M9: interview information seam'),
 flag_learning_removed=c('target<-1-high_flags/ifelse(high_audited>0,high_audited,1)','target<-rep(1,length(trust))','FAIL M9: observed-flag learning'),
 false_positive_removed=c('(1-truthmat)*p$verify_fp','(1-truthmat)*0','FAIL M9: verification false-positive accounting'),
 hire_cap_removed=c('hire<-pass*pmin(1,vac/ifelse(pass_total>0,pass_total,1))','hire<-pass','capacity, separation, trust conservation'),
 double_separation=c('sep<-hire*r*truthmat*p$post_detect*c$post_sep_given_detect','sep<-hire*truthmat*p$post_detect*c$post_sep_given_detect','FAIL M9: separation conditional on performance survival'),
 hidden_fee_wrong=c('hidden<-fixed*m9_mat(n,c(0,0,1,1))*p$hidden','hidden<-fixed*m9_mat(n,c(1,1,0,0))*p$hidden','FAIL M9: commercial hidden fee not employer support'),
 refund_hidden_removed=c('+hidden*p$recover','+hidden*0','FAIL M9: hidden fee recovery'),
 post_unconditional=c('(cr+(ch-cr)*p$post_fail)*due*w$q','ch*due*w$q','FAIL M9: retention-linked collection'),
 transfer_double_count=c('contrib<-net+post-roya-delivery','contrib<-net+post-delivery','transfer cancellation'),
 zero_capacity_screen=c('screened<-m*as.numeric(vac>0)','screened<-m','capacity, separation, trust conservation'),
 replacement_ignored=c('nextvac<-vac0+p$reopen*rowSums(fail+sep)','nextvac<-vac0','FAIL M9: replacement vacancy recursion'),
 effect_reversed=c('outside_hire_loss=loss("outside_hires")','outside_hire_loss=d("outside_hires")','FAIL M9: signed outside displacement hand witness'),
 sensitivity_reversed=c('t<-1-between(m6_key(levels,setdiff(names(levels),k)))/var','t<-between(m6_key(levels,setdiff(names(levels),k)))/var','FAIL M9: finite factorial sensitivity fixture'))
run<-function(p)suppressWarnings(system2(file.path(R.home("bin"),"Rscript"),c("--vanilla","tests/test-m9.R"),env=paste0("M9_CODE=",shQuote(p)),stdout=TRUE,stderr=TRUE))
o<-run("R/m9.R");stopifnot(is.null(attr(o,"status")),any(grepl("PASS:",o,fixed=TRUE)))
for(k in names(mutants)){m<-mutants[[k]];stopifnot(grepl(m[1],original,fixed=TRUE),length(gregexpr(m[1],original,fixed=TRUE)[[1]])==1L);p<-tempfile("m9-mutant",fileext=".R");writeLines(sub(m[1],m[2],original,fixed=TRUE),p);o<-run(p);unlink(p);if(is.null(attr(o,"status"))||!any(grepl(m[3],o,fixed=TRUE))){cat(o,sep="\n");stop("mutant not killed by designated semantic witness: ",k)};cat("KILLED",k,"by",m[3],"\n")}
cat("PASS:",length(mutants),"designated M9 semantic mutants\n")
