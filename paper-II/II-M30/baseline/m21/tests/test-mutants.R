options(warn=2)
args<-commandArgs(TRUE)
mutants<-list(
 coverage=list("expected","coverage","trajectories",function(x) x+1,"verify.R","REF21 coverage"),
 support=list("expected","support","lambda",function(x) x*.9,"verify.R","REF20_SUPPORT"),
 dual=list("expected","dual","multiplier",function(x) x-.02,"verify.R","REF20_GLOBAL_PRICE"),
 bound=list("expected","group_bounds","interval_U",function(x) x+.01,"verify.R","REF21_GROUP_INTERVAL"),
 prune=list("expected","group_bounds","method",function(x) "EXACT_GROUP","verify.R","REF21_PRUNING"),
 count=list("expected","rounds","pruned_trajectories",function(x) x-1,"verify.R","REF21_COVERAGE_TOTAL"),
 witness=list("expected","separation","environment",function(x) "absent","verify.R","REF21_WITNESS_WORLD"),
 admission=list("expected","separation","added",function(x)!x,"verify.R","REF21_ROW_ADMISSION"),
 regions=list("expected","regions","w_to",function(x)x-.01,"verify-report.R","REF20_REGION_PARTITION"),
 residual=list("refinement","residuals","new_upper",function(x)x+.01,"verify-residuals.R","REF21_RESIDUAL_BOUND"),
 floor_identity=list("refinement","residuals","floor",function(x)x+.01,"verify-residuals.R","REF21_ORIGINAL_FLOOR")
)
nm<-if(length(args))args else names(mutants)
for(n in nm){
 a<-mutants[[n]];tmp<-tempfile("m21-mutant-");dir.create(tmp)
 stopifnot(all(file.copy(list.files(a[[1]],full.names=TRUE),tmp)))
 p<-file.path(tmp,paste0(a[[2]],".csv"));d<-read.csv(p,stringsAsFactors=FALSE);d[[a[[3]]]][1]<-a[[4]](d[[a[[3]]]][1]);write.csv(d,p,row.names=FALSE,na="NA")
 log<-tempfile();cmd<-c(a[[5]],shQuote(tmp));if(a[[5]]=="verify.R")cmd<-c(cmd,"k002")
 status<-system2("Rscript",cmd,stdout=log,stderr=log);out<-paste(readLines(log),collapse="\n");unlink(c(tmp,log),recursive=TRUE)
 if(status==0||!grepl(a[[6]],out,fixed=TRUE))stop(sprintf("mutant %s escaped or wrong rejection: %s",n,out),call.=FALSE)
 cat("REJECTED",n,a[[6]],"\n");flush.console()
}
cat("II-M21",length(nm),"independent verifier mutations rejected\n")
