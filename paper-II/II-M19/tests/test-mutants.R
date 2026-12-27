options(warn=2)
base<-"expected"
mutants<-list(
 coverage=list(file="coverage",col="trajectories",idx=function(d)1L,fun=function(x)x-1,scope="k001",why="REF19 coverage"),
 rectangle=list(file="oracle_groups",col="rectangular_upper",idx=function(d)which(d$context_id=="k002")[1],fun=function(x)x-.01,scope="k002",why="REF19_RECT_UPPER"),
 finite_oracle=list(file="initial_oracle",col="oracle",idx=function(d)which(d$context_id=="k001")[1],fun=function(x)x+.01,scope="k001",why="REF19 initial oracle"),
 stop_bound=list(file="refined",col="upper",idx=function(d)which(d$context_id=="k001")[1],fun=function(x)x+.1,scope="k001",why="REF19_STOP_BOUNDS"),
 full_oracle=list(file="oracle_groups",col="oracle_upper",idx=function(d)which(d$context_id=="k003")[1],fun=function(x)x+.01,scope="k003",why="REF19_ORACLE_EXTREMA"),
 dual=list(file="dual",col="multiplier",idx=function(d)which(d$context_id=="k003")[1],fun=function(x)x-.02,scope="k003",why="M15_REF_GLOBAL_PRICE"),
 regret=list(file="group_regret",col="regret_max",idx=function(d)which(d$context_id=="k003")[1],fun=function(x)x+.01,scope="k003",why="REF19 group regret"),
 adverse_path=list(file="separation",col="s4",idx=function(d)which(d$context_id=="k003")[1],fun=function(x)-1L,scope="k003",why="REF19_SEPARATION_MEMBERSHIP"),
 false_admission=list(file="separation",col="added",idx=function(d)which(d$context_id=="k003")[1],fun=function(x)!x,scope="k003",why="REF19_ROW_ADMISSION"),
 sign=list(file="full_frontiers",col="lower",idx=function(d)which(d$context_id=="k003"&d$objective=="regret")[1],fun=function(x)-x,scope=NULL,why="REF19_REPORT_SIGN")
)
for(n in names(mutants)){
 a<-mutants[[n]];tmp<-tempfile("m19-mutant-");dir.create(tmp)
 stopifnot(all(file.copy(list.files(base,full.names=TRUE),tmp)))
 p<-file.path(tmp,paste0(a$file,".csv"));d<-read.csv(p,stringsAsFactors=FALSE);i<-a$idx(d);stopifnot(length(i)==1&&!is.na(i));d[[a$col]][i]<-a$fun(d[[a$col]][i]);write.csv(d,p,row.names=FALSE,na="NA")
 log<-tempfile();cmd<-if(is.null(a$scope))c("verify-report.R",shQuote(tmp))else c("verify.R",shQuote(tmp),a$scope)
 status<-system2("Rscript",cmd,stdout=log,stderr=log);out<-paste(readLines(log),collapse="\n");unlink(c(tmp,log),recursive=TRUE)
 if(status==0||!grepl(a$why,out,fixed=TRUE))stop(sprintf("mutant %s escaped or wrong rejection: %s",n,out),call.=FALSE)
 cat("REJECTED",n,a$why,"\n");flush.console()
}
cat("II-M19 10 independent-verifier output mutations rejected\n")
