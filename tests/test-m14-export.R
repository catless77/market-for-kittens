# Actual-input and isolated public-package tests; no edits to predecessor or user repo.
args<-commandArgs(TRUE);stopifnot(length(args)==2);prior<-normalizePath(args[1]);out<-normalizePath(args[2])
source("R/m14.R",encoding="UTF-8")
n<-0L;ck<-function(x,msg){if(!isTRUE(x))stop("FAIL M14 export: ",msg,call.=FALSE);n<<-n+1L}
expect<-function(expr,pattern){msg<-tryCatch({force(expr);""},error=conditionMessage);ck(grepl(pattern,msg,fixed=TRUE),paste(pattern,msg))}
rec<-m14_admit(".",prior);stored<-m14_read(file.path(out,"private_m13_receipt.csv"))
ck(nrow(rec)==19&&identical(rec$file,stored$file)&&identical(rec$md5,stored$md5)&&all(rec$bytes==stored$bytes),"actual prior receipt")
p<-file.path(out,"public-package");c<-m14_compare_prior(file.path(p,"expected"),prior);stored<-m14_read(file.path(out,"private_numeric_correspondence.csv"))
ck(sum(c$matched_cells)==45870&&identical(c$table,stored$table)&&all(c$matched_cells==stored$matched_cells),"private numeric correspondence")
# Mirror actual predecessor paths; break only in the temporary mirror.
pr<-tempfile("prior14-");dir.create(pr)
roots<-list.files(prior,pattern="^results($|-)",full.names=TRUE);for(r in roots[basename(roots)!="results-m13"])if(dir.exists(r))stopifnot(file.symlink(normalizePath(r),file.path(pr,basename(r))))
dir.create(file.path(pr,"results-m13"));for(f in M14_M13)stopifnot(file.symlink(file.path(prior,"results-m13",f),file.path(pr,"results-m13",f)))
shadow<-function(f,change,pattern){
 dst<-file.path(pr,"results-m13",f);src<-Sys.readlink(dst);unlink(dst);change(src,dst)
 expect(m14_admit(".",pr),pattern);unlink(dst);stopifnot(file.symlink(src,dst))
}
change<-function(fun)function(src,dst){x<-m14_read(src);write.csv(fun(x),dst,row.names=FALSE,na="")}
shadow("survey_coverage.csv",change(function(x){x$lower[1]<-.1;x}),"actual M13 independent verifier")
shadow("profile.csv",change(function(x){x$publication_authorized[1]<-TRUE;x}),"M13 no empirical promotion or release")
shadow("input_receipt.csv",change(function(x){x$md5[1]<-strrep("0",32);x}),"M13 inherited receipt correspondence")
ck(identical(m14_admit(".",pr)$md5,rec$md5),"restored prior byte identity")
unlink(pr,recursive=TRUE)
# Exact source locks and allowlist even if an extra unreviewed private file exists.
root<-tempfile("static14-");dir.create(file.path(root,"public/m14"),recursive=TRUE)
stopifnot(all(file.copy(file.path("public/m14",M14_STATIC),file.path(root,"public/m14"))))
writeLines("private sentinel not real confidential data",file.path(root,"public/m14","unreviewed.txt"))
ck(length(m14_static(root))==10&&!any(grepl("unreviewed",m14_static(root))),"extra source cannot export")
cat("\n",file=file.path(root,"public/m14","REPORT-template.md"),append=TRUE)
expect(m14_static(root),"public static byte lock");unlink(root,recursive=TRUE)
# Isolated export: only allowlisted public package bytes delivered to empty temp root.
temp<-tempfile("public14-");dir.create(temp)
ac<-c(M14_STATIC,"MANIFEST.csv","expected");stopifnot(all(file.copy(file.path(p,ac),temp,recursive=TRUE)))
ck(any(grepl("PASS: 20",m14_exec("verify-package.R",wd=temp),fixed=TRUE)),"isolated manifest")
fresh<-tempfile("recompute14-")
ck(any(grepl("PUBLIC_CANDIDATE_HELD",m14_exec("run.R",fresh,temp),fixed=TRUE)),"isolated public run")
ck(any(grepl("PASS: 59901",m14_exec("verify.R",fresh,temp),fixed=TRUE)),"isolated public independent verification")
ck(any(grepl("PASS: 10",m14_exec("compare.R",c("expected",fresh),temp),fixed=TRUE)),"isolated exact reproduction")
expect(m14_exec("run.R",fresh,temp),"empty output required")
# Negative manifest and disclosure tests (all restored).
f<-file.path(temp,"expected","report_values.csv");raw<-readBin(f,"raw",file.info(f)$size)
cat("\n",file=f,append=TRUE);expect(m14_exec("verify-package.R",wd=temp),"exact manifest bytes")
writeBin(raw,f)
extra<-file.path(temp,".unreviewed");writeLines("SENTINEL",extra);expect(m14_exec("verify-package.R",wd=temp),"exact top-level inventory");unlink(extra)
backup<-tempfile();stopifnot(file.copy(f,backup));unlink(f);stopifnot(file.symlink(backup,f));expect(m14_exec("verify-package.R",wd=temp),"no symbolic links");unlink(f);stopifnot(file.copy(backup,f));unlink(backup)
f<-file.path(temp,"expected","REPORT.md");raw<-readBin(f,"raw",file.info(f)$size)
cat("\nT_ANTON\n",file=f,append=TRUE);expect(m14_screen(temp),"public disclosure firewall");writeBin(raw,f)
ck(any(grepl("PASS: 20",m14_exec("verify-package.R",wd=temp),fixed=TRUE)),"restored exact public package")
expect(m14_export(".",prior,out),"new output path required")
unlink(c(temp,fresh),recursive=TRUE)
cat("PASS:",n,"M14 actual-input, disclosure, package and isolated reproduction checks\n")
