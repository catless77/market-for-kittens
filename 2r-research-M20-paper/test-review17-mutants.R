# Mutation of semantic outputs, not the checker; verify each is rejected.
tmp <- tempfile("review17-mutants-"); dir.create(tmp); on.exit(unlink(tmp,recursive=TRUE))
files <- c("eligibility17.csv","category_rounding17.csv","claims17.csv","review17-values.tex")
mut <- list(
  ignored_eligibility=list(file=files[1],fn=function(d) {d$lower[3]<-d$lower[1]; d}),
  contamination_upper=list(file=files[1],fn=function(d) {d$upper[2]<-.662; d}),
  false_category_consistency=list(file=files[2],fn=function(d) {d$feasible[2]<-TRUE; d}),
  common_gamma_no_sqrt=list(file=files[3],fn=function(d) {i<-d$id=="common_gamma"; d$value[i]<-d$value[i]^2; d}),
  subgroup_wrong_upper=list(file=files[3],fn=function(d) {d$value[d$id=="subgroup_5_upper"]<-1; d}),
  audited_failures_ignored=list(file=files[3],fn=function(d) {d$value[d$id=="audited_start_upper"]<-1; d}),
  regularity_wrong_upper=list(file=files[3],fn=function(d) {d$value[d$id=="regularity_upper"]<-.64; d})
)
for(n in names(mut)) {
  stopifnot(all(file.copy(file.path("generated",files),tmp,overwrite=TRUE)))
  f <- file.path(tmp,mut[[n]]$file)
  d <- read.csv(f); write.csv(mut[[n]]$fn(d),f,row.names=FALSE)
  result <- suppressWarnings(system2("Rscript",c("--vanilla","verify-review17.R",shQuote(tmp)),stdout=TRUE,stderr=TRUE))
  stopifnot(!is.null(attr(result,"status")),attr(result,"status")!=0)
  cat("REJECTED:",n,"\n")
}
unlink(tmp,recursive=TRUE)
cat("PASS: seven M17 semantic output mutants rejected\n")
