args<-commandArgs(TRUE);prior<-if(length(args))args[1]else"."
source("R/m13.R",encoding="UTF-8")
n<-0L;ck<-function(x,m){if(!isTRUE(x))stop("FAIL M13 admission: ",m);n<<-n+1L}
a<-m13_admit(".",prior);ck(nrow(a$receipt)==143,"actual receipt")
root<-tempfile();pr<-tempfile();dir.create(root);dir.create(pr)
on.exit(unlink(c(root,pr),recursive=TRUE))
# Link each individual file, never write through a link to the original.
for(i in seq_len(nrow(a$receipt))){
 r<-a$receipt[i,];dst<-file.path(if(r$base=="prior")pr else root,r$file)
 dir.create(dirname(dst),recursive=TRUE,showWarnings=FALSE)
 stopifnot(file.symlink(normalizePath(file.path(if(r$base=="prior")prior else ".",r$file)),dst))
}
ck(identical(m13_admit(root,pr)$receipt,a$receipt),"mirror byte receipt")
reject<-function(base,rel,modify,label){
 dst<-file.path(if(base=="prior")pr else root,rel);src<-Sys.readlink(dst);stopifnot(nzchar(src))
 unlink(dst);modify(src,dst)
 err<-tryCatch({m13_admit(root,pr);""},error=conditionMessage)
 unlink(dst);stopifnot(file.symlink(src,dst))
 ck(grepl(paste0("M13 invariant: ",label),err,fixed=TRUE),paste(rel,label,err))
}
altercsv<-function(f)function(src,dst){x<-m13_read(src);write.csv(f(x),dst,row.names=FALSE,na="")}
appendbyte<-function(src,dst){file.copy(src,dst);cat("\n",file=dst,append=TRUE)}
reject("prior","results-m12/strict.csv",function(src,dst)NULL,"required input exists")
reject("prior",a$receipt$file[which(a$receipt$base=="prior"&grepl("^results-m11/",a$receipt$file))[1]],appendbyte,"M12 inherited byte correspondence")
reject("prior","results-m12/input_receipt.csv",altercsv(function(x){x$file[1]<-"../private.csv";x}),"M12 receipt schema")
reject("prior","results-m12/input_receipt.csv",altercsv(function(x){x$md5[1]<-strrep("0",32);x}),"M12 inherited byte correspondence")
reject("prior","results-m12/estimands.csv",altercsv(function(x){x$status[1]<-"IDENTIFIED";x}),"no inherited empirical promotion")
reject("prior","results-m12/adjudication.csv",altercsv(function(x){x$actual_target_identified[1]<-TRUE;x}),"M12 full design and target guard")
reject("prior","results-m12/publication_disposition.csv",altercsv(function(x){x$publication_authorized[1]<-TRUE;x}),"inherited claim identities and no release")
reject("prior","results-m12/publication_disposition.csv",altercsv(function(x){x$strict[1]<-"UNKNOWN";x}),"prior strict and baseline correspondence")
reject("source","data/m13-public-claims.csv",appendbyte,"reviewed public wording byte lock")
reject("source","data/m13-public-sources.csv",appendbyte,"reviewed public wording byte lock")
reject("source","data/m13-review.csv",altercsv(function(x){x$action[1]<-"main";x}),"exact review disposition scope")
reject("source","data/m12-claims.csv",appendbyte,"M12 inherited byte correspondence")
ck(identical(m13_admit(root,pr)$receipt,a$receipt),"exact restoration")
out<-tempfile();dir.create(out);writeLines("sentinel",file.path(out,"sentinel"))
err<-tryCatch({m13_run(root,pr,out);""},error=conditionMessage)
ck(grepl("output destination must be empty",err,fixed=TRUE)&&identical(readLines(file.path(out,"sentinel")),"sentinel"),"no output overwrite")
unlink(c(root,pr,out),recursive=TRUE)
cat("PASS:",n,"M13 actual-input admission, tamper and restoration checks\n")
