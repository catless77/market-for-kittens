options(warn=2)
args<-commandArgs(TRUE)
mutants<-list(
 design=list("design","outside_reward",function(d)1L,function(x)x+.01,"verify.R","s001","REF22_FIXED_COORDINATES"),
 coverage=list("coverage","trajectories",function(d)1L,function(x)x+1,"verify.R","s001","REF22 coverage"),
 support=list("support","lambda",function(d)1L,function(x)x*.9,"verify.R","s001","REF20_SUPPORT"),
 dual=list("dual","multiplier",function(d)1L,function(x)x-.02,"verify.R","s001","REF20_GLOBAL_PRICE"),
 bound=list("group_bounds","interval_U",function(d)1L,function(x)x+.01,"verify.R","s001","REF22_INTERVAL"),
 prune=list("group_bounds","method",function(d)1L,function(x)"EXACT_GROUP","verify.R","s001","REF22_PRUNING"),
 admission=list("separation","added",function(d)which(d$added)[1],function(x)!x,"verify.R","s007","REF22_ADMISSION"),
 anchor=list("queries","lambda",function(d)2L,function(x)x+.01,"verify.R","s001","REF22_ANCHORS"),
 advantage=list("advantages","advantage_lower",function(d)1L,function(x)x+.01,"verify-report.R",NULL,"REF22_ADVANTAGE"),
 threshold=list("preference_thresholds","lambda_upper",function(d)1L,function(x)x+.01,"verify-report.R",NULL,"REF22_THRESHOLD"),
 inherited=list("tightened_thresholds","inherited_queries",function(d)1L,function(x)x+1,"verify-report.R",NULL,"REF22_INHERITED_QUERY_SCOPE"),
 order=list("threshold_order","lower_context",function(d)1L,function(x)"s001","verify-report.R",NULL,"REF22 threshold edges"),
 outside=list("outside_thresholds","threshold_lower",function(d)1L,function(x)x+.01,"verify-report.R",NULL,"REF22_OUTSIDE_THRESHOLD"),
 contrast=list("contrasts","E_change_lower",function(d)1L,function(x)x+.01,"verify-report.R",NULL,"REF22_CONTRAST_INTERVAL"),
 interaction=list("interactions","interaction_upper",function(d)1L,function(x)x+.01,"verify-report.R",NULL,"REF22_INTERACTION_RESULT"),
 stability=list("stability","material",function(d)1L,function(x)x+1,"verify-report.R",NULL,"REF22_STABILITY")
)
nm<-if(length(args))args else names(mutants)
for(n in nm){
 a<-mutants[[n]];tmp<-tempfile("m22-mutant-");dir.create(tmp)
 # report verifiers need only report/anchor data; verify.R loads the
 # production certificates. Copy the full frozen evidence for both.
 stopifnot(all(file.copy(list.files("expected",full.names=TRUE),tmp)))
 p<-file.path(tmp,paste0(a[[1]],".csv"));d<-read.csv(p,stringsAsFactors=FALSE);i<-a[[3]](d);stopifnot(length(i)==1&&!is.na(i));d[[a[[2]]]][i]<-a[[4]](d[[a[[2]]]][i]);write.csv(d,p,row.names=FALSE,na="NA")
 log<-tempfile();cmd<-c(a[[5]],shQuote(tmp));if(!is.null(a[[6]]))cmd<-c(cmd,a[[6]])
 status<-system2("Rscript",cmd,stdout=log,stderr=log);out<-paste(readLines(log),collapse="\n");unlink(c(tmp,log),recursive=TRUE)
 if(status==0||!grepl(a[[7]],out,fixed=TRUE))stop(sprintf("mutant %s escaped or wrong rejection: %s",n,out),call.=FALSE)
 cat("REJECTED",n,a[[7]],"\n");flush.console()
}
cat("II-M22",length(nm),"independent verifier mutations rejected\n")
