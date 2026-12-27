args<-commandArgs(TRUE);prior<-if(length(args))args[1]else"."
source("R/m12.R",encoding="UTF-8");source("R/m13.R",encoding="UTF-8")
n<-0L;ck<-function(x,label){if(!isTRUE(x))stop("FAIL M13 firewall: ",label);n<<-n+1L}
sentinel<-"UNREVIEWED_SENTINEL_NOT_CONFIDENTIAL_DATA"
# Red-team actual predecessor projection with a harmless in-memory marker, never modify baseline files.
old<-m12_config(".");disp<-m12_read(file.path(prior,"results-m12","publication_disposition.csv"));g0<-m12_release()
old$claims$safe_statement[old$claims$id=="D01"]<-sentinel
p<-tempfile();m12_render(p,old,disp,g0);ck(any(grepl(sentinel,readLines(p),fixed=TRUE)),"predecessor copies unreviewed wording");unlink(p)
a<-m13_admit(".",prior);s<-m13_survey(a$v);w<-m13_survey_worlds(a$v);f<-m13_firm(a$v);co<-m13_causal(a$v);g<-m13_release()
z<-m13_dispose(a$cfg$review,a$decisions);d<-m13_draft_sensitivity(a,z)
one<-tempfile();two<-tempfile();m13_render(one,a$cfg,d$profile,s,w,f,co,g)
# Private inputs are deliberately contaminated in memory. Public wording stays locked and independently authored.
a$cfg$review$challenge[]<-sentinel;a$cfg$review$revision[]<-sentinel;a$cfg$review$residual[]<-sentinel
a$claims$safe_statement<-sentinel;a$decisions$private_prose<-sentinel
z2<-m13_dispose(a$cfg$review,a$decisions);d2<-m13_draft_sensitivity(a,z2);m13_render(two,a$cfg,d2$profile,s,w,f,co,g)
ck(identical(z,z2),"irrelevant private text has no decision effect")
ck(identical(unname(tools::md5sum(one)),unname(tools::md5sum(two))),"public candidate invariant under private wording injection")
ck(!any(grepl(sentinel,readLines(two),fixed=TRUE)),"no sentinel escape")
unlink(c(one,two));cat("PASS:",n,"M13 actual predecessor red-team and disclosure noninterference checks\n")
