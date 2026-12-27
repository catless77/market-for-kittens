# Public semantic negative controls for the additional M15 generator.
# Require each faulty calculator to run successfully and the independent checker to reject its output.
root <- normalizePath(".")
src <- paste(readLines(file.path(root,"frontier.R")),collapse="\n")
mutants <- list(
  selection_reversed=c("coverage*z_lower/(z_lower+gamma*(1-z_lower))","coverage*z_lower/(z_lower+(1-z_lower)/gamma)"),
  exposure_off_by_one=c("ceiling(min(k)/(Nf*targets))-1L","ceiling(min(k)/(Nf*targets))"),
  capture_ceil=c("integer_floor(K/cases$lambda)","ceiling(K/cases$lambda)"),
  screening_rejection_swapped=c("ifelse(y==1,qE,fE)","ifelse(y==1,fE,qE)"),
  false_positive_cost_erased=c("+ (1-pi)*f*J","+ 0*(1-pi)*f*J"),
  joint_visibility_erased=c("dual$A <- c(1,1,1,1.5)","dual$A <- c(1,1,1,1)")
)
# Whitespace is exact; use the repository's literal formula.
mutants$false_positive_cost_erased <- c("+(1-pi)*f*J","+0*(1-pi)*f*J")
rs <- file.path(R.home("bin"),"Rscript")
for(n in names(mutants)){
 p <- mutants[[n]]; at <- gregexpr(p[1],src,fixed=TRUE)[[1]]
 stopifnot(length(at)==1L,at[1]>0)
 temp <- tempfile(paste0("m15-",n,"-"));dir.create(temp)
 script <- file.path(temp,"mutant.R")
 output <- file.path(temp,"output")
 writeLines(sub(p[1],p[2],src,fixed=TRUE),script)
 gen <- system2(rs,c("--vanilla",shQuote(script),shQuote(file.path(root,"public-package/anchors.csv")),shQuote(output)),stdout=TRUE,stderr=TRUE)
 stopifnot(is.null(attr(gen,"status")))
 check <- suppressWarnings(system2(rs,c("--vanilla",shQuote(file.path(root,"verify-frontier.R")),shQuote(file.path(root,"public-package/anchors.csv")),shQuote(output)),stdout=TRUE,stderr=TRUE))
 stopifnot(!is.null(attr(check,"status")),attr(check,"status")!=0)
 cat("REJECTED:",n,"\n");unlink(temp,recursive=TRUE)
}
cat("PASS:",length(mutants),"executable semantic mutants rejected\n")
