# Purposeful semantic faults must be rejected by the new report-layer verifier.
options(warn=1);root<-normalizePath("evidence");script<-normalizePath("scope37.R")
run<-function(label,mut){
 d<-tempfile("m37-mut-");dir.create(d);on.exit(unlink(d,recursive=TRUE))
 stopifnot(file.copy("generated",d,recursive=TRUE),file.copy("m37-results",d,recursive=TRUE),file.copy("new-results",d,recursive=TRUE),file.copy(script,d))
 g<-file.path(d,"generated");n<-file.path(d,"m37-results");s<-file.path(d,"scope37.R")
 change<-function(f,fn){x<-read.csv(f);write.csv(fn(x),f,row.names=FALSE)}
 mut(g,n,s,change)
 z<-suppressWarnings(system2("Rscript",c(shQuote(s),shQuote(root),shQuote(g),shQuote(n)),stdout=TRUE,stderr=TRUE))
 stopifnot(!is.null(attr(z,"status")),attr(z,"status")!=0,any(grepl(label,z,fixed=TRUE)))
 cat("PASS rejected ",label,"\n",sep="")
}
run("M37_RETENTION_SCOPE",function(g,n,s,c)c(file.path(n,"retention-witnesses.csv"),function(x){x$K[1]<-.01;x}))
run("M37_RETENTION_CORRESPONDENCE",function(g,n,s,c)c(file.path(n,"retention-regimes.csv"),function(x){i<-which(x$query_id=="d02:o02"&x$K==min(x$K[x$query_id=="d02:o02"]));x$K[i]<-0;x}))
run("M37_LEDGER_DELTAS",function(g,n,s,c)c(file.path(n,"hold","ledger-graph-audit.csv"),function(x){i<-which(x$case=="half_wait_apply_bridge"&x$action=="basic")[1];x$delta[i]<- -2;x}))
run("M37_LEDGER_FRACTIONAL",function(g,n,s,c)c(file.path(n,"ledger-graph-audit.csv"),function(x){x$half_token_nodes[x$case=="half_wait_apply_bridge"]<-0;x}))
run("M37_LEDGER_REPLAY",function(g,n,s,c)c(file.path(n,"hold","rescaled-extrema.csv"),function(x){i<-which(x$metric=="E");x$value[i]<-0;x}))
run("M37_HALF_COUNTS",function(g,n,s,c)c(file.path(g,"astra-corruption-classification.csv"),function(x){i<-which(x$cost==0&x$lower>1e-6)[1];x$lower[i]<-0;x}))
run("M37_DET_REF_COUNTS",function(g,n,s,c)c(file.path(g,"deterministic-reference.csv"),function(x){i<-which(x$preference_id=="p01"&x$lower>1e-6)[1];x$lower[i]<-0;x}))
run("M37_JOINT_ALGEBRA",function(g,n,s,c){x<-readLines(s);i<-grep("toy\\$joint<-pmin",x);stopifnot(length(i)==1);x[i]<-sub("pmin\\(toy\\$w1,toy\\$w2\\)","pmax(toy$w1,toy$w2)",x[i]);writeLines(x,s)})
run("M37_RECT_REGRET_EXAMPLE",function(g,n,s,c){x<-readLines(s);i<-grep("rect\\$ideal<-pmax",x);stopifnot(length(i)==1);x[i]<-sub("pmax\\(rect\\$a,1-rect\\$a\\)","pmin(rect$a,1-rect$a)",x[i]);writeLines(x,s)})
cat("PASS nine M37 semantic mutants.\n")
