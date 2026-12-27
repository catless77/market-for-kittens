# Private admission and public export; the public package imports no private code.
m14_assert<-function(x,msg)if(!isTRUE(x))stop("M14 invariant: ",msg,call.=FALSE)
m14_read<-function(p)read.csv(p,stringsAsFactors=FALSE,check.names=FALSE,na.strings=c("","NA"))
m14_key<-function(d,k)do.call(paste,c(unname(d[k]),sep="|"))
M14_STATIC<-c("README.md","REUSE.md","REPORT-template.md","anchors.csv","sources.csv","model.R","run.R","verify.R","compare.R","verify-package.R")
M14_LOCK<-c("4587d216847bebbbe324e6750d1fdda8","3dfaa4bae3d14589e2cf2c6a4555067f","926c0b5de9dfc55178215016fd0349a8","b2a4ab8cf22def8e534ec8f6f474f819","3cd5ec3620535ba0bfd3208f0b9f9d5a","df71b77c1e70b323208f27059354c262","01188a3fdfe9e920ad40d964a6a15375","43d5abb3a0fa8423c3acf25043f1c817","4cf3b6f43009515ea438b79d4a83b310","9e795afe4bfb3ff1f4e6a9bc8edd02e1")
M14_OUTPUT<-c("survey.csv","survey_worlds.csv","firm_equal.csv","firm_heterogeneous.csv","causal.csv","incentives.csv","incentive_hulls.csv","source_loss.csv","report_values.csv","REPORT.md")
M14_M13<-c("PUBLIC-REPORT.md","SUMMARY.txt","causal_equivalence.csv","claim_sensitivity.csv","draft_sensitivity.csv","estimands.csv","firm_dependence.csv","firm_hulls.csv","hypotheses.csv","input_receipt.csv","policy_pairs.csv","profile.csv","public_claims.csv","public_sources.csv","release_gates.csv","review.csv","survey_coverage.csv","survey_equivalence.csv","survey_hulls.csv")
m14_exec<-function(script,args=character(),wd=".",label=script){
 old<-getwd();on.exit(setwd(old),add=TRUE);setwd(wd)
 z<-suppressWarnings(system2("Rscript",c("--vanilla",shQuote(script),shQuote(args)),stdout=TRUE,stderr=TRUE))
 m14_assert(is.null(attr(z,"status")),paste(label,paste(z,collapse="\n")))
 z
}
m14_static<-function(root){
 p<-file.path(root,"public/m14",M14_STATIC)
 m14_assert(all(file.exists(p))&&!any(dir.exists(p))&&all(Sys.readlink(p)%in%c("",NA_character_)),"static files regular")
 m14_assert(identical(unname(tools::md5sum(p)),M14_LOCK),"public static byte lock")
 p
}
m14_admit<-function(root,prior){
 root<-normalizePath(root);prior<-normalizePath(prior)
 p<-file.path(prior,"results-m13");f<-file.path(p,M14_M13)
 m14_assert(all(file.exists(f))&&!any(dir.exists(f)),"actual M13 output set")
 m14_assert(readLines(file.path(p,"SUMMARY.txt"),n=1)=="INTERNAL_RED_TEAM_REPORT_CANDIDATE_PUBLICATION_HELD","M13 held marker")
 e<-new.env(parent=globalenv());sys.source(file.path(root,"R/m13.R"),envir=e)
 a<-e$m13_admit(root,prior)
 rec<-m14_read(file.path(p,"input_receipt.csv"))
 m14_assert(nrow(rec)==143&&identical(rec$file,a$receipt$file)&&identical(rec$base,a$receipt$base)&&identical(rec$md5,a$receipt$md5)&&all(rec$bytes==a$receipt$bytes),"M13 inherited receipt correspondence")
 P<-m14_read(file.path(p,"profile.csv"));E<-m14_read(file.path(p,"estimands.csv"));G<-m14_read(file.path(p,"release_gates.csv"))
 m14_assert(nrow(P)==50&&all(!P$publication_authorized&!P$actual_target_identified)&&nrow(E)==15&&identical(E,a$estimands)&&all(E$status=="NOT_IDENTIFIED")&&sum(G$blocking)==8&&all(G$status[G$blocking]!="PASS"),"M13 no empirical promotion or release")
 # Independent actual output qualification (not a synthetic baseline).
 verification<-m14_exec("tests/verify-m13-output.R",c(p,prior),root,"actual M13 independent verifier")
 m14_assert(any(grepl("PASS: 159557 independent M13",verification,fixed=TRUE)),"prior independent check receipt")
 data.frame(file=paste0("results-m13/",M14_M13),bytes=file.info(f)$size,md5=unname(tools::md5sum(f)),interpretation="private_byte_identity_not_authentication")
}
m14_compare_prior<-function(pub,prior){
 # Numeric/logic correspondence for every public reconstruction of actual predecessor grids.
 map<-list(survey=list("survey_coverage",c("denominator","gamma","se_min","sp_min","coverage")),
 survey_worlds=list("survey_equivalence",c("denominator","frame_prevalence")),
 firm_equal=list("firm_dependence",c("firms_positive","reviews_per_firm","sensitivity","fp","dependence")),
 causal=list("causal_equivalence",c("enrollment","capture_min","endpoint","untreated_y")))
 out<-list()
 for(n in names(map)){
  d<-m14_read(file.path(pub,paste0(n,".csv")));p<-m14_read(file.path(prior,"results-m13",paste0(map[[n]][[1]],".csv")));k<-map[[n]][[2]]
  j<-match(m14_key(d,k),m14_key(p,k));m14_assert(nrow(d)==nrow(p)&&!anyNA(j)&&!anyDuplicated(j),"complete predecessor key match")
  fields<-setdiff(names(p),"interpretation")
  m14_assert(setequal(names(d),fields),"complete predecessor fields")
  for(f in fields){
   x<-d[[f]];y<-p[[f]][j];ok<-if(is.numeric(x)&&is.numeric(y)) identical(is.na(x),is.na(y))&&all(abs(x-y)<=1e-10*pmax(1,abs(x),abs(y)),na.rm=TRUE) else identical(x,y)
   m14_assert(ok,paste("public predecessor correspondence",n,f))
  }
  out[[n]]<-data.frame(table=n,rows=nrow(d),fields=length(fields),matched_cells=nrow(d)*length(fields))
 }
 do.call(rbind,out)
}
m14_manifest<-function(pkg){
 files<-sort(c(M14_STATIC,paste0("expected/",M14_OUTPUT)),method="radix")
 paths<-file.path(pkg,files)
 data.frame(file=files,bytes=file.info(paths)$size,md5=unname(tools::md5sum(paths)))
}
m14_screen<-function(pkg){
 # Allowlisted immutable source and independently verified derived data only.
 paths<-file.path(pkg,c(M14_STATIC,paste0("expected/",M14_OUTPUT),"MANIFEST.csv"))
 forbidden<-"libfile_|T_ANTON|T_CRIT|gomafia[.]co|belman-otvet|/Volumes/|@go_president|t[.]me/|results-m[0-9]|input_receipt[.]csv|m13-review[.]csv"
 m14_assert(all(vapply(paths,function(p)!any(grepl(forbidden,readLines(p,warn=FALSE),perl=TRUE)),logical(1))),"public disclosure firewall")
 invisible(TRUE)
}
m14_export<-function(root=".",prior=".",out="results-m14"){
 root<-normalizePath(root);prior<-normalizePath(prior)
 m14_assert(!file.exists(out)&&!dir.exists(out)&&Sys.readlink(out)%in%c("",NA_character_),"new output path required")
 src<-m14_static(root);rec<-m14_admit(root,prior)
 stage<-tempfile("m14-stage-",tmpdir=dirname(out));dir.create(stage);on.exit(unlink(stage,recursive=TRUE),add=TRUE)
 pkg<-file.path(stage,"public-package");dir.create(pkg)
 m14_assert(all(file.copy(src,pkg)),"copy exact public allowlist")
 result<-m14_exec("run.R","expected",pkg,"public model")
 v<-m14_exec("verify.R","expected",pkg,"public independent checker")
 c<-m14_compare_prior(file.path(pkg,"expected"),prior)
 manifest<-m14_manifest(pkg);write.csv(manifest,file.path(pkg,"MANIFEST.csv"),row.names=FALSE,na="")
 m14_screen(pkg);m<-m14_exec("verify-package.R",wd=pkg,label="public manifest")
 write.csv(rec,file.path(stage,"private_m13_receipt.csv"),row.names=FALSE,na="")
 write.csv(c,file.path(stage,"private_numeric_correspondence.csv"),row.names=FALSE,na="")
 writeLines(c("PUBLIC_PACKAGE_TECHNICALLY_READY_RELEASE_HELD","Independent human review, source archive, conflicts/funding, factual responses, disclosure review, rights and release authority outstanding.",
  paste("Prior M13 outputs",nrow(rec)),paste("Inherited files verified through M13",143),paste("Public predecessor matched cells",sum(c$matched_cells)),
  "All fifteen actual estimands remain unidentified.",result,v,m),file.path(stage,"SUMMARY.txt"))
 m14_assert(file.rename(stage,out),"atomic staged output installation")
 cat("Completed M14 public-only reproducibility package; disclosure-review candidate, not authorized release\n")
}
