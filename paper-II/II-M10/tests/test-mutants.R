options(warn=2)
Sys.setenv(M10_VERIFY_LIBRARY="1")
source("verify.R")
x<-make_ref(12,1);sc<-x$sc$scenario;w<-x$w$world
reference<-tag_ref(condition_ref(x,1,"all"),sc,w,1,"all")
original<-get_actual(sc,w,1,"all")
audit_ref(original,reference)
count<-0L
kill<-function(table,field,expected,change=function(v)v+.123,index=1L){
  y<-original
  if(is.null(field))y[[table]]<-y[[table]][-index,,drop=FALSE]else y[[table]][[field]][index]<-change(y[[table]][[field]][index])
  msg<-tryCatch({audit_ref(y,reference);""},error=conditionMessage)
  check(grepl(expected,msg,fixed=TRUE),paste("MUTANT_SURVIVED_OR_WRONG_GATE",table,field,msg))
  count<<-count+1L;cat("killed",table,if(is.null(field))"row"else field,"=>",msg,"\n")
}
for(k in c("lo","hi","inaccurate","evidence","participants","applications","intake","screen_slots","hires","retained","flags","false_flags","inaccurate_hires","applicant0","firm","welfare0","firm_regret"))kill("equilibria",k,paste("equilibria",k))
kill("equilibria","lo","equilibria boundary tick",function(v)v+1e-9)
kill("equilibria",NULL,"equilibria key coverage")
kill("planner",NULL,"planner key coverage")
kill("planner","welfare0","planner welfare0")
kill("planner","hi","planner hi")
for(k in c("pure","truthful","inaccurate","no_pure","truthful_only","inaccurate_only","coexist","planner","planner_truthful"))kill("segments",k,paste("segments",k))
kill("segments",NULL,"segments key coverage")
kill("samples","planner_welfare","samples planner_welfare")
kill("samples","pure","samples pure")
kill("samples","min_gap","samples min_gap",index=which(!is.na(original$samples$min_gap))[1])
# Derived evidence: robust event sweep, first failed boundary, matched contrast,
# and frozen M09 correspondence, each separately corrupted and rejected.
kill_external<-function(table,field,expected,ref,key){
  z<-T[[table]];ix<-which(!is.na(z[[field]]))[1];z[[field]][ix]<-z[[field]][ix]+.123
  msg<-tryCatch({compare(z,ref,key,table);""},error=conditionMessage)
  check(grepl(expected,msg,fixed=TRUE),paste("MUTANT_SURVIVED_OR_WRONG_GATE",table,msg))
  count<<-count+1L;cat("killed",table,field,"=>",msg,"\n")
}
rob<-bnd(lapply(SC$scenario,function(s)ref_robust(T$equilibria[T$equilibria$scenario==s&T$equilibria$scope=="all",],s,worlds,lambdas,domain)))
kill_external("robust","truthful_only_conditions","robust truthful_only_conditions",rob,c("scenario","segment"))
kill_external("frontiers","prefix_end","frontiers prefix_end",ref_frontiers(T$robust,domain),"scenario")
kill_external("contrasts","inaccurate_possible_removed","contrasts inaccurate_possible_removed",ref_contrasts(T$samples),c("world","lambda","scope","cost"))
z<-T;k<-which(z$equilibria$world=="baseline"&z$equilibria$lambda==1&z$equilibria$lo<=.22&z$equilibria$hi>=.22)[1];z$equilibria$retained[k]<-z$equilibria$retained[k]+.1
msg<-tryCatch({baseline_ref(z);""},error=conditionMessage)
check(grepl("M09 correspondence equilibria expected_retained",msg,fixed=TRUE),"BASELINE_MUTANT");count<-count+1L
cat("II-M10 mutants:",count,"diagnostic-specific mutations killed\n")
