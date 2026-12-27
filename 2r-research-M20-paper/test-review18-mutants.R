stopifnot(system2("Rscript",c("--vanilla","verify-review18.R","generated"))==0L)
tmp <- tempfile("review18-mutants-");dir.create(tmp)
files <- c("fixed_promotion18.csv","benchmark18.csv","skills_bridge18.csv","review18-values.tex")
mut <- list(
  promotion_confounded=list(file=files[1],fn=function(d) {d$visibility[4]<-1.5;d$promotion[4]<-.02;d}),
  joint_complementarity_erased=list(file=files[1],fn=function(d) {d$payoff[4]<-d$payoff[1];d$delta[4]<-0;d}),
  baseline_transported_without_allowance=list(file=files[2],fn=function(d) {d$base_min<-3650;d$base_max<-3650;d}),
  capture_inverted=list(file=files[2],fn=function(d) {d$upper[4]<-(2602-d$base_min[4])/5000;d}),
  allocation_capacity_erased=list(file=files[3],fn=function(d) {d$opp_m<-d$skill;d$opp_o<-d$outside_skill;d})
)
for(n in names(mut)){
 stopifnot(all(file.copy(file.path("generated",files),tmp,overwrite=TRUE)))
 f<-file.path(tmp,mut[[n]]$file);write.csv(mut[[n]]$fn(read.csv(f)),f,row.names=FALSE)
 r<-suppressWarnings(system2("Rscript",c("--vanilla","verify-review18.R",shQuote(tmp)),stdout=TRUE,stderr=TRUE))
 stopifnot(!is.null(attr(r,"status")),attr(r,"status")!=0);cat("REJECTED:",n,"\n")
}
unlink(tmp,recursive=TRUE);cat("PASS: five M18 semantic output mutants rejected\n")
