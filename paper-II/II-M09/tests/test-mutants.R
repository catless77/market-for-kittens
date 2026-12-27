options(warn=2)
Sys.setenv(M09_VERIFY_LIBRARY="1")
source("verify.R")
x<-make_case(1)
base<-do.call(audit_case,x)
stopifnot(base[1]==4480,base[2]>0)
# Change one canonical value or remove a required record, while keeping the
# independent computation fixed. Require the precise gate to reject it.
count<-0L
mut<-function(table,field,expected,change=function(v)v+0.123,index=1L){
  y<-x
  if(is.null(field))y$sub[[table]]<-y$sub[[table]][-index,,drop=FALSE] else
    y$sub[[table]][[field]][index]<-change(y$sub[[table]][[field]][index])
  msg<-tryCatch({do.call(audit_case,y);""},error=conditionMessage)
  check(grepl(expected,msg,fixed=TRUE),paste("MUTANT_SURVIVED_OR_WRONG_GATE",table,field,msg))
  count<<-count+1L;cat("killed",table,if(is.null(field))"row"else field,"=>",msg,"\n");flush.console()
}
for(f in c("screen_slots","expected_screened","expected_hires","expected_retained","expected_flags","expected_false_flags","expected_inaccurate_hires","expected_high_hires","expected_screen_tokens","intake_cost","screen_cost","applicant_payoff","firm_payoff","welfare","inaccurate_count","enhanced_accuracy","enhanced_high_skill","screen_L_inaccurate","hire_H_inaccurate","pay_L_inaccurate")){
  j<-which(!is.na(x$sub$outcomes[[f]]))[1];mut("outcomes",f,paste("outcomes",f),index=j)
}
mut("outcomes",NULL,"outcomes key coverage")
mut("strategic","applicant_regret","strategic applicant_regret")
mut("strategic","firm_regret","strategic firm_regret")
mut("strategic","pure_nash","strategic pure_nash",function(v)!v)
mut("strategic","best_profile","applicant witness",function(v)"nonexistent",which(x$sub$strategic$applicant_regret>tol)[1])
mut("equilibria",NULL,"equilibria key coverage")
mut("planner","welfare","planner welfare")
mut("summary","status","summary status",function(v)"NO_MIXED_NASH")
mut("summary","min_max_regret","summary min_max_regret")
mut("fixed_screen","candidate_nash_count","fixed_screen candidate_nash_count")
mut("externalities","profitable_to_inaccurate","externalities profitable_to_inaccurate")
mut("witnesses","welfare_gain","witnesses welfare_gain")
mut("equilibrium_deviations",NULL,"equilibrium_deviations key coverage")
mut("paths","firm_best","paths firm_best",function(v)!v)
cat("II-M09 mutants:",count,"diagnostic-specific mutations killed\n")
