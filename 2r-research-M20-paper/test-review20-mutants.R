args <- commandArgs(TRUE); pdftext <- if(length(args)) args[1] else NULL
tmp <- tempfile("review20-mutants");dir.create(tmp)
files <- c("reverse_display20.csv","wide_frame20.csv","specificity20.csv","p06_any20.csv","claims20.csv","review20-values.tex")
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
reset(); check("verify-review20.R",tmp); check("verify-placement19.R",file.path(tmp,"paper.tex"))
if(!is.null(pdftext)) check("verify-placement19.R",c(file.path(tmp,"paper.tex"),pdftext))
csv <- function(id,file,fn,diag) {
 reset();p<-file.path(tmp,file); d<-read.csv(p,stringsAsFactors=FALSE);write.csv(fn(d),p,row.names=FALSE)
 check("verify-review20.R",tmp,diag);cat("REJECTED:",id,"[",diag,"]\n")
}
csv("duplicate_reverse_denominator","reverse_display20.csv",function(d){d[2,]<-d[1,];d},"M20_REVERSE_KEYS")
csv("main_frame_mistaken_for_expanded","wide_frame20.csv",function(d){d$majority[d$frame==4813]<-TRUE;d},"M20_WIDE_MAJORITY")
csv("specificity_errors_ignored","specificity20.csv",function(d){d$min_yes[3]<-2556;d},"M20_SPEC_LOW")
csv("54_pooled_without_separate_display","p06_any20.csv",function(d){d$solutions[d$rule=="half_down" & d$n==200]<-6;d},"M20_AGG_VALUES")
csv("rounded_benchmark_exact_center","claims20.csv",function(d){d$value[d$id=="rounded_partial_pp"]<-.0796*100;d},"M20_CLAIM_VALUES")
csv("opportunity_additive_threshold_erased","claims20.csv",function(d){d$value[d$id=="opportunity_interaction_pp"]<-0;d},"M20_CLAIM_VALUES")
reset(); p<-file.path(tmp,"paper.tex"); s<-readLines(p,warn=FALSE)
h<-which(grepl("at least 80\\% eligible item response",s,fixed=TRUE));stopifnot(length(h)==1)
s[h]<-sub("at least 80\\% eligible item response","at least 60\\% eligible item response",s[h],fixed=TRUE);writeLines(s,p)
check("verify-placement19.R",p,"M20_ABSTRACT_PREMISE_ROLE");cat("REJECTED: source_response_floor_drift [ M20_ABSTRACT_PREMISE_ROLE ]\n")
if(!is.null(pdftext)) {
 reset();p<-file.path(tmp,"pdf.txt");s<-iconv(readLines(pdftext,warn=FALSE),from="UTF-8",to="UTF-8",sub="?")
 # Restrict the simulated extraction mutation to the abstract; preserve every endpoint.
 st<-which(grepl("Results.",s,fixed=TRUE))[1]; en<-which(grepl("Conclusion.",s,fixed=TRUE))[1];stopifnot(is.finite(st),is.finite(en),st<en)
 h<-which(seq_along(s)>=st & seq_along(s)<en & grepl("80%",s,fixed=TRUE));stopifnot(length(h)==1)
 s[h]<-sub("80%","60%",s[h],fixed=TRUE);writeLines(s,p)
 check("verify-placement19.R",c(file.path(tmp,"paper.tex"),p),"M20_PDF_PREMISE_ROLE")
 cat("REJECTED: Astra_rendered_response_floor_drift [ M20_PDF_PREMISE_ROLE ]\n")
}
cat("PASS: M20 clean controls and diagnostic-specific mutants rejected\n")
unlink(tmp,recursive=TRUE)
