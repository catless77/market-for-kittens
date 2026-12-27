args <- commandArgs(TRUE); pdftext <- if(length(args)) args[1] else NULL
tmp <- tempfile("review19-mutants");dir.create(tmp)
on.exit(unlink(tmp,recursive=TRUE))
files <- c("eligibility17.csv","category_rounding17.csv","claims17.csv","review17-values.tex",
"p05_display19.csv","p06_ties19.csv","finite_frame19.csv","claims19.csv","review19-values.tex")
check <- function(script,args,diag=NULL) {
 r <- suppressWarnings(system2("Rscript",c("--vanilla",script,shQuote(args)),stdout=TRUE,stderr=TRUE))
 status <- attr(r,"status")
 if(is.null(diag)) {
  if(!is.null(status)) stop(paste(r,collapse="\n"))
 } else if(is.null(status)||status==0||!any(grepl(diag,r,fixed=TRUE))) {
  stop(paste("Expected diagnostic",diag,"observed",paste(r,collapse="\n")))
 }
}
reset <- function(){stopifnot(all(file.copy(file.path("generated",files),tmp,overwrite=TRUE)));stopifnot(file.copy("paper.tex",tmp,overwrite=TRUE))}
reset(); check("verify-review17.R",tmp);check("verify-review19.R",tmp);check("verify-placement19.R",file.path(tmp,"paper.tex"))
if(!is.null(pdftext)) check("verify-placement19.R",c(file.path(tmp,"paper.tex"),pdftext))
csv <- function(id,file,fn,script,diag) {
 reset();p<-file.path(tmp,file); d<-read.csv(p,stringsAsFactors=FALSE);write.csv(fn(d),p,row.names=FALSE)
 check(script,tmp,diag);cat("REJECTED:",id,"[",diag,"]\n")
}
csv("Astra_duplicate_198","category_rounding17.csv",function(d){d[2,]<-d[1,];d},"verify-review17.R","M17_CATEGORY_KEYS")
csv("unknown_rounding_rule","category_rounding17.csv",function(d){d$rule[2]<-"bogus";d},"verify-review17.R","M17_CATEGORY_KEYS")
csv("independent_truncation_claimed","p05_display19.csv",function(d){d$denominator[nrow(d)]<-4260;d},"verify-review19.R","M19_DISPLAY_KEYS")
csv("missing_tie_case","p06_ties19.csv",function(d){d[2,]<-d[1,];d},"verify-review19.R","M19_TIE_KEYS")
csv("wrong_tie_solution_count","p06_ties19.csv",function(d){d$solutions[d$rule=="half_down" & d$n==200]<-0;d},"verify-review19.R","M19_TIE_VALUES")
csv("finite_majority_boundary","finite_frame19.csv",function(d){d$majority[d$frame==4792]<-TRUE;d},"verify-review19.R","M19_FRAME_MAJORITY")
csv("missing_frame","finite_frame19.csv",function(d)d[-1,],"verify-review19.R","M19_FRAME_KEYS")
csv("subgroup_cap_pooled","claims19.csv",function(d){d$value[d$id=="group_upper"]<-.04585;d},"verify-review19.R","M19_CAP_CLAIMS")
mutate_tex <- function(id,old,new,diag) {
 reset();p<-file.path(tmp,"paper.tex");s<-readLines(p,warn=FALSE); hits<-which(grepl(old,s,fixed=TRUE));stopifnot(length(hits)>=1)
 s[hits[1]]<-sub(old,new,s[hits[1]],fixed=TRUE);writeLines(s,p)
 check("verify-placement19.R",p,diag);cat("REJECTED:",id,"[",diag,"]\n")
}
mutate_tex("Astra_valid_macro_wrong_abstract_position","to \\EligibleResponseLo{}","to \\EligibleEqualLo{}","M19_ABSTRACT_RESPONSE_ROLE")
mutate_tex("valid_macro_wrong_ATT_cell","$\\AttIncompleteHi$","$\\AttBaselineSixtyHi$","M19_ATT_TABLE_ROLE")
if(!is.null(pdftext)) {
 reset()
 # Simulate final rendering drift while preserving clean TeX source.
 p<-file.path(tmp,"pdf.txt");s<-iconv(readLines(pdftext,warn=FALSE),from="UTF-8",to="UTF-8",sub="?")
 h<-which(grepl("52.92% to 49.91%",s,fixed=TRUE));stopifnot(length(h)>=1)
 s[h[1]]<-sub("52.92% to 49.91%","52.92% to 62.39%",s[h[1]],fixed=TRUE);writeLines(s,p)
 check("verify-placement19.R",c(file.path(tmp,"paper.tex"),p),"M19_PDF_RESPONSE_ROLE")
 cat("REJECTED: rendered_abstract_drift [ M19_PDF_RESPONSE_ROLE ]\n")
}
cat("PASS: M19 clean controls and diagnostic-specific mutants rejected\n")
unlink(tmp,recursive=TRUE)
