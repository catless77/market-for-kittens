options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("baseline/m16/tests/reference16.R")
G<-readt(dir,"stage_graphs");R<-readt(dir,"reach");T<-readt(dir,"closure_trace");W<-readt(dir,"worlds");LC<-readt(dir,"layers");S<-readt(dir,"solutions");P<-readt(dir,"transfers")
a<-readt(dir,"stage_summary");b<-readt(dir,"reach_summary");c<-readt(dir,"trajectory_summary");d<-readt(dir,"career_comparison")
check(nrow(a)==length(unique(keys(G,c("scenario","vacancies"))))&&!anyDuplicated(keys(a,c("scenario","vacancies"))),"M17_REPORT_STAGE_KEYS")
for(i in seq_len(nrow(a))){
 z<-G[G$scenario==a$scenario[i]&G$vacancies==a$vacancies[i],];x<-a[i,]
 expected<-c(nrow(z),sum(z$states),sum(z$edges),length(which(!z$pure)),length(which(z$cyclic_components>0)),length(which(z$cyclic_sinks>0)),range(z$pure),sum(z$pure),sum(z$cyclic_sinks))
 check(all(expected==as.numeric(x[3:ncol(x)])),"M17_REPORT_STAGE")
}
check(nrow(b)==length(unique(R$scenario))&&!anyDuplicated(b$scenario),"M17_REPORT_REACH_KEYS")
for(i in seq_len(nrow(b))){
 z<-R[R$scenario==b$scenario[i]&R$activated,];x<-b[i,]
 expected<-c(nrow(z),length(which(z$pure_reachable==0)),length(which(z$endpoints>1)),length(which(z$cycle_states>0)),length(which(z$cyclic_sink_states>0)),max(z$endpoints),max(z$reachable))
 check(all(expected==as.numeric(x[2:ncol(x)])),"M17_REPORT_REACH")
}
check(nrow(c)==length(unique(keys(W,c("scenario","path_id"))))&&!anyDuplicated(keys(c,c("scenario","path_id"))),"M17_REPORT_TRAJECTORY_KEYS")
for(i in seq_len(nrow(c))){
 x<-c[i,];z<-W[W$scenario==x$scenario&W$path_id==x$path_id,];r<-T[T$scenario==x$scenario&T$path_id==x$path_id&T$activated,];y<-r[r$size>1,]
 check(all(c(length(which(z$feedback_id=="frozen")),length(which(z$feedback_id=="closure")),sum(LC$prefixes[LC$scenario==x$scenario&LC$path_id==x$path_id&LC$t==4]),nrow(r),nrow(y),length(unique(y$environment)))==as.numeric(x[3:ncol(x)])),"M17_REPORT_TRAJECTORY")
}
eq<-function(a,b)isTRUE(all.equal(a,b,tolerance=1e-10,check.attributes=FALSE))
check(nrow(d)==nrow(S)/6&&!anyDuplicated(keys(d,c("context_id","objective"))),"M17_REPORT_CAREER_KEYS")
for(i in seq_len(nrow(d))){
 x<-d[i,];s<-S[S$context_id==x$context_id&S$objective==x$objective,];p<-P[P$context_id==x$context_id&P$objective==x$objective&P$source_group=="finite_joint",];j<-s[s$group=="joint",]
 check(nrow(s)==6&&nrow(p)==1&&nrow(j)==1,"M17_REPORT_CAREER_DOMAIN")
 for(k in s$group)check(eq(x[[k]],s$lower[s$group==k]),"M17_REPORT_CAREER_VALUE")
 check(eq(x$closure_minus_finite,x$closure-x$finite_joint)&&eq(x$joint_minus_finite,x$joint-x$finite_joint),"M17_REPORT_DELTA")
 check(x$closure_status==s$status[s$group=="closure"]&&x$joint_status==j$status&&x$transfer_status==p$status,"M17_REPORT_STATUS")
 if(j$status=="OPTIMAL_CERTIFIED")check(j$lower<=min(s$upper[s$group!="joint"])+1e-6,"M17_REPORT_NESTING")
 for(k in c("employment","distress","utility","regret"))check(eq(x[[paste0("transfer_",k)]],p[[k]]),"M17_REPORT_TRANSFER_VALUE")
 if(p$status=="REPLAYED")check(eq(x$transfer_cap_excess,max(0,p$distress-j$cap))&&eq(x$transfer_floor_shortfall,max(0,j$floor-p$employment)),"M17_REPORT_TRANSFER_CONSTRAINT")
}
cat("II-M17 independent derived reports: 4 tables PASS\n")
