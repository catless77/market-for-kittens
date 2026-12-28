source("model.R")
dir.create("generated",showWarnings=FALSE)
# All illustrative cohorts are manufactured; no public-source counts used.
add <- function(name,ans,extra=list()) as.data.frame(c(list(scenario=name),extra,list(
    status=ans$status,lower=ans$lower,upper=ans$upper,classification=ans$classification)))
out <- function(x,name) write.csv(x,file.path("generated",name),row.names=FALSE,na="")
x <- rbind(c(40,20,0),c(10,30,0),c(0,0,0))
caps <- c(0,5,10,20,25,30,40,50,100,200,Inf)
coverage <- do.call(rbind,lapply(caps,function(u)add(paste0("omitted_cap_",u),
    coverage_gap(x,u),list(observed=sum(x),unseen_cap=u))))
out(coverage,"coverage-sensitivity.csv")
# First integer cap that no longer forces a material positive result.
k<-which(vapply(0:200,function(u)coverage_gap(x,u)$classification!="POSITIVE_MATERIAL",logical(1)))[1]-1
out(data.frame(last_material_cap=k-1,first_nonmaterial_cap=k,
               lower_before=coverage_gap(x,k-1)$lower,lower_at=coverage_gap(x,k)$lower),
    "constructed-cap-breakpoint.csv")
# All five scenarios share the same 100 verified subset, N=150.
# Changed ranges model additional independent aggregate evidence.
m <- function(name,gl,gh,rl,rh)add(name,margin_gap(x,150,gl,gh,rl,rh),
    list(N=150,g_lo=gl,g_hi=gh,r_lo=rl,r_hi=rh))
margins<-rbind(m("size_only",0,150,0,150),m("group_bound",85,95,0,150),
    m("public_bound",0,150,55,65),m("both_bounds",85,95,55,65),
    m("both_exact",90,90,60,60),m("inconsistent_total_public",0,150,0,49))
out(margins,"aggregate-margin-sensitivity.csv")
# Synthetic identical visibility rates, distinct unobserved mechanisms.
v<-do.call(rbind,lapply(list(c(60,20),c(100,100),c(100,20),c(60,100)),function(s)
  data.frame(n1=100,n0=100,v1=60,v0=20,s1=s[1],s0=s[2],
   group_visibility_gap=.4,submitter_visibility_gap=60/s[1]-20/s[2])))
out(v,"submission-mechanisms.csv")
out(rbind(add("unknown_submission_counts",submission_gap(100,100,60,20)),
          add("audited_submission_intervals",submission_gap(100,100,60,20,80,90,65,75)),
          add("all_submit",submission_gap(100,100,60,20,100,100,100,100))),
    "submission-sensitivity.csv")
# No observational M02 H1/H2 rows were admitted.
out(data.frame(question=c("H1","H2"),admitted_cohort_tables=0,
    status="EMPIRICAL_IDENTIFICATION_BLOCKED",lower=NA_real_,upper=NA_real_),
    "empirical-status.csv")
