root<-normalizePath("."); src<-paste(readLines("review16.R"),collapse="\n")
mutants<-list(
 truncation_as_nearest=c("1000*num >= d*m & 1000*num < (d+1)*m","2000*num >= (2*d-1)*m & 2000*num < (2*d+1)*m"),
 response_floor_ignored=c("response_floor*z_lo","0*response_floor*z_lo"),
 upper_missingness_erased=c("1-response_floor*(1-z_hi)","1-response_floor*z_hi"),
 training_gain_erased=c("ifelse(skills$trained,.6,.3)","ifelse(skills$trained,.3,.3)"),
 capacity_ignored=c("pmin(1,capacity/(qualified_m+qualified_o))","1"),
 outside_retention_erased=c("skills$ret_o <- .8","skills$ret_o <- 0"))
rs<-file.path(R.home("bin"),"Rscript")
for(n in names(mutants)){
 p<-mutants[[n]]; at<-gregexpr(p[1],src,fixed=TRUE)[[1]]
 stopifnot(length(at)==1L,at[1]>0)
 tmp<-tempfile("m16-");dir.create(tmp)
 script<-file.path(tmp,"mutant.R");out<-file.path(tmp,"out")
 writeLines(sub(p[1],p[2],src,fixed=TRUE),script)
 gen<-system2(rs,c("--vanilla",shQuote(script),shQuote(file.path(root,"public-package/anchors.csv")),shQuote(out)),stdout=TRUE,stderr=TRUE)
 stopifnot(is.null(attr(gen,"status")))
 ver<-suppressWarnings(system2(rs,c("--vanilla",shQuote(file.path(root,"verify-review16.R")),shQuote(file.path(root,"public-package/anchors.csv")),shQuote(out)),stdout=TRUE,stderr=TRUE))
 stopifnot(!is.null(attr(ver,"status")),attr(ver,"status")!=0)
 cat("REJECTED:",n,"\n");unlink(tmp,recursive=TRUE)
}
cat("PASS:",length(mutants),"executable M16 semantic mutants rejected\n")
