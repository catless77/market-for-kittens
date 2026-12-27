args<-commandArgs(TRUE);prior<-if(length(args))args[1]else"."
source("R/m12.R",encoding="UTF-8")
n<-0L;ck<-function(x,label){if(!isTRUE(x))stop("FAIL admission: ",label);n<<-n+1L}
a<-m12_admit(".",prior);ck(nrow(a$receipt)==120,"actual M11 inputs admitted")
tmp<-tempfile("m12-admit-");dir.create(tmp);on.exit(unlink(tmp,recursive=TRUE))
root<-file.path(tmp,"source");dir.create(root);dir.create(file.path(root,"data"));file.copy(list.files("data",full.names=TRUE),file.path(root,"data"))->copied
stopifnot(all(copied))
p<-file.path(tmp,"prior");dir.create(p)
paths<-unique(a$receipt$file[a$receipt$base=="prior"])
for(rel in paths){dst<-file.path(p,rel);dir.create(dirname(dst),recursive=TRUE,showWarnings=FALSE);stopifnot(file.symlink(normalizePath(file.path(prior,rel)),dst))}
reject<-function(label,dir,rel,mut){
 f<-file.path(dir,rel);orig<-if(dir==p)file.path(prior,rel)else rel
 # All prior symlinks are detached before any writes; source fixture is a copy.
 if(dir==p)unlink(f)
 if(!is.null(mut)){if(dir==p)stopifnot(file.copy(orig,f));x<-m12_read(f);x<-mut(x);write.csv(x,f,row.names=FALSE,na="")}else if(dir!=p)unlink(f)
 r<-tryCatch({m12_admit(root,p);""},error=function(e)conditionMessage(e))
 ck(grepl(label,r,fixed=TRUE),paste(label,r));cat("REJECTED",label,"\n");unlink(f)
 if(dir==p)stopifnot(file.symlink(normalizePath(orig),f))else stopifnot(file.copy(orig,f))
}
reject("required input exists",p,"results-m11/survey_selection.csv",NULL)
reject("M11 upstream byte correspondence",p,"results/m0_observations.csv",function(x){x$value[1]<-x$value[1]+1;x})
reject("M11 estimands snapshot",p,"results-m11/estimands.csv",function(x){x$status[1]<-"IDENTIFIED";x})
reject("witness value correspondence",p,"results-m11/model_hulls.csv",function(x){i<-which(x$model=="M3"&x$domain=="paid_cell_means"&x$metric=="light_enrolled");x$positive[i]<-0;x})
reject("M8 search disposition",p,"results-m11/adversarial_status.csv",function(x){i<-which(x$domain=="adaptive"&x$target=="F1");x$status[i]<-"NOT_FALSIFIED_IN_FINITE_SEARCH";x})
reject("fixed source arithmetic anchors",root,"data/m3-stakeholder-evidence.csv",function(x){x$value[x$claim_id=="B_OFFER"]<-301;x})
reject("rebuttal context continuity",root,"data/m3-stakeholder-context.csv",function(x){x$statement[1]<-"changed";x})
reject("historical access guard",root,"data/m12-evidence.csv",function(x){x$access[x$id=="B_COUNT"]<-"inspected";x})
reject("frozen source producer identity",root,"data/m12-evidence.csv",function(x){i<-x$id=="PUB_ADV";x$family[i]<-"mentor";x$producer[i]<-"mentor";x})
reject("role and scope firewall",root,"data/m12-links.csv",function(x){x$role[x$claim_id=="H01"&x$evidence_id=="CR1"]<-"content";x})
reject("exact scoped claim source correspondence",root,"data/m12-links.csv",function(x){x$evidence_id[x$claim_id=="D05"]<-"PUB_CODE";x})
b<-m12_admit(root,p);ck(identical(a$receipt,b$receipt),"restoration exact input hashes")
out<-file.path(tmp,"nonempty");dir.create(out);writeLines("guard",file.path(out,"sentinel"))
r<-tryCatch({m12_run(root,p,out);""},error=function(e)conditionMessage(e));ck(grepl("output destination must be empty",r,fixed=TRUE)&&identical(readLines(file.path(out,"sentinel")),"guard"),"output overwrite prevented")
unlink(tmp,recursive=TRUE);cat("PASS:",n,"M12 admission/restoration and overwrite checks\n")
