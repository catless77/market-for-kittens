options(warn=2)
base<-"expected"
mutants<-list(
 support=list(file="support",col="lambda",idx=function(d)1L,fun=function(x)x*.9,scope="k001",why="REF20_SUPPORT"),
 dual=list(file="dual",col="multiplier",idx=function(d)1L,fun=function(x)x-.02,scope="k001",why="REF20_GLOBAL_PRICE"),
 extrema=list(file="group_extrema",col="E",idx=function(d)1L,fun=function(x)x+.01,scope="k001",why="REF20 group extrema"),
 path=list(file="separation",col="s4",idx=function(d)1L,fun=function(x)-1L,scope="k001",why="REF20_SEPARATION_MEMBERSHIP"),
 interval=list(file="intervals",col="max_score_gap",idx=function(d)1L,fun=function(x)x+.01,scope="k001",why="REF20_INTERVAL_BOUND"),
 weight=list(file="queries",col="w",idx=function(d)3L,fun=function(x)x-.01,scope="k001",why="REF20_ADAPTIVE_WEIGHT"),
 regret_cap=list(file="design",col="regret_cap",idx=function(d)which(is.finite(d$regret_cap))[1],fun=function(x)x+.01,scope="k001",why="REF20_REGRET_CAP"),
 admission=list(file="separation",col="added",idx=function(d)which(d$added)[1],fun=function(x)!x,scope="k003",why="REF20_ROW_ADMISSION"),
 regions=list(file="regions",col="w_to",idx=function(d)1L,fun=function(x)x-.01,scope=NULL,why="REF20_REGION_PARTITION"),
 floor=list(file="floor_frontiers",col="utility_lower",idx=function(d)1L,fun=function(x)x+.01,scope=NULL,why="REF20_FLOOR_BOUND")
)
for(n in names(mutants)){
 a<-mutants[[n]];tmp<-tempfile("m20-mutant-");dir.create(tmp)
 stopifnot(all(file.copy(list.files(base,full.names=TRUE),tmp)))
 p<-file.path(tmp,paste0(a$file,".csv"));d<-read.csv(p,stringsAsFactors=FALSE);i<-a$idx(d);stopifnot(length(i)==1&&!is.na(i));d[[a$col]][i]<-a$fun(d[[a$col]][i]);write.csv(d,p,row.names=FALSE,na="NA")
 log<-tempfile();cmd<-if(is.null(a$scope))c("verify-report.R",shQuote(tmp))else c("verify.R",shQuote(tmp),a$scope)
 status<-system2("Rscript",cmd,stdout=log,stderr=log);out<-paste(readLines(log),collapse="\n");unlink(c(tmp,log),recursive=TRUE)
 if(status==0||!grepl(a$why,out,fixed=TRUE))stop(sprintf("mutant %s escaped or wrong rejection: %s",n,out),call.=FALSE)
 cat("REJECTED",n,a$why,"\n");flush.console()
}
cat("II-M20 10 independent-verifier output mutations rejected\n")
