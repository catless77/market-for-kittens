args<-commandArgs(FALSE);wd<-dirname(normalizePath(sub("^--file=","",args[grepl("^--file=",args)][1])))
tmp<-tempfile("m36-mutants-");dir.create(tmp)
stopifnot(file.copy(file.path(wd,"evidence"),tmp,recursive=TRUE),file.copy(file.path(wd,"reviewer-input","astra-plan.csv"),tmp))
root<-file.path(tmp,"evidence");plan<-file.path(tmp,"astra-plan.csv");dest<-file.path(tmp,"generated")
run<-function(path,label,f){
 raw<-readBin(path,"raw",n=file.info(path)$size);on.exit(writeBin(raw,path))
 z<-read.csv(path,stringsAsFactors=FALSE);write.csv(f(z),path,row.names=FALSE)
 o<-suppressWarnings(system2(file.path(R.home("bin"),"Rscript"),shQuote(c(file.path(wd,"astra-analysis.R"),root,dest,plan)),stdout=TRUE,stderr=TRUE))
 if(is.null(attr(o,"status"))||attr(o,"status")==0||!any(grepl(paste0("Error: ",label),o,fixed=TRUE))){
  cat(o,sep="\n");stop(paste0("MUTANT_NOT_REJECTED:",label))
 }
 cat("PASS rejected ",label,"\n",sep="")
}
path<-function(m,name)file.path(root,sprintf("II-M%02d",m),"expected",paste0(name,".csv"))
run(path(27,"rules"),"ASTRA_DEADLINE_RULE",function(z){i<-which(z$query_id=="d02:o01"&z$t==1);z$action[i]<-"basic";z})
run(path(27,"outcomes"),"ASTRA_THRESH_UNITS",function(z){i<-which(z$query_id=="d14:o01");z$advantage_upper[i]<-.0011;z})
run(path(28,"outcomes"),"ASTRA_HULL",function(z){z$best_finite_upper[1]<-z$best_finite_upper[1]+.01;z})
run(path(28,"dual"),"ASTRA_ROOT_DUAL",function(z){i<-which(z$run_id=="d01:p01:01"&z$row=="pref:o01");z$multiplier[i]<-0;z})
run(plan,"ASTRA_PLAN_MASS",function(z){z$mass_units[1]<-z$mass_units[1]+1;z})
run(plan,"ASTRA_PLAN_TREE",function(z){z$tree[z$context=="d10"]<-222;z})
run(path(33,"anchors"),"ASTRA_VERTEX_COMPLETENESS",function(z){i<-which(z$context_id=="d10"&z$source=="INHERITED")[1];z$weight_E[i]<-z$weight_E[i]+1/28;z})
run(path(30,"posteriors"),"ASTRA_LEAF_RISK",function(z){i<-which(z$context_id=="d10"&z$preference_id=="p02"&z$question_id=="q02"&z$answer=="Y");z$D[i]<-.02;z})
unlink(tmp,recursive=TRUE)
cat("PASS eight M36 semantic mutants.\n")
