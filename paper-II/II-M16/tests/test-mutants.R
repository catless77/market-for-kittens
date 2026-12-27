options(warn=2)
source("tests/reference16.R")
X<-ref_design16();ca<-X$D[1,];d<-read_ref11("baseline/m11/config");B<-ref_bank12(d);A<-ref_bank16(d,B,X$P,X$paths,ca$scenario)
dir<-"expected";killed<-0L
kill<-function(label,fn){
  result<-tryCatch({fn();NULL},error=function(e)conditionMessage(e))
  check(!is.null(result),paste("M16_SURVIVED",label));cat("KILLED",label,":",result,"\n");killed<<-killed+1L
}
get<-function(n){z<-readt(dir,n);z[z$scenario==ca$scenario,]}
tr<-get("trace");ker<-get("kernels");w<-get("worlds")
kt<-c("scenario","environment","t");kk<-c(kt,"skill","action");kw<-c("scenario","environment")
compare(tr,A$trace,kt,"trace");compare(ker,A$kernels,kk,"kernel");compare(w,A$worlds,kw,"world")
a<-which(tr$activated&tr$worker_from!="none")[1];b<-which(tr$activated&tr$regime!=tr$initial_regime)[1]
check(!anyNA(c(a,b)),"M16_MUTANT_FIXTURE")
tm<-function(col,idx,value,label){z<-tr;z[[col]][idx]<-value;kill(label,function()compare(z,A$trace,kt,"trace"))}
tm("worker_from",a,"none","remove selected worker deviation")
tm("worker_gain",a,tr$worker_gain[a]+.01,"forge gain")
tm("firm_gain",b,tr$firm_gain[b]+.01,"forge firm gain")
tm("regime",b,tr$initial_regime[b],"suppress firm update")
tm("worker_residual",a,tr$worker_residual[a]+.02,"forge residual")
tm("stationary",a,!tr$stationary[a],"forge stationarity")
tm("activated",1,TRUE,"premature adjustment")
tm("after_L_out",a,tr$after_L_out[a]+1,"violate conservation")
tm("before_L_basic",a,tr$before_L_basic[a]+1,"break state carry")
kill("drop trace row",function()compare(tr[-a,],A$trace,kt,"trace"))
z<-ker;idx<-which(z$hire>0&z$reject>0)[1];z$hire[idx]<-z$hire[idx]+.001;z$reject[idx]<-z$reject[idx]-.001
kill("mass-preserving hire perturbation",function()compare(z,A$kernels,kk,"kernel"))
z<-ker;z$t[1]<-2;kill("mis-key stage",function()compare(z,A$kernels,kk,"kernel"))
z<-w;z$feedback_id[1]<-"firm_first";kill("mislabel feedback",function()compare(z,A$worlds,kw,"world"))
g<-ref_graph15(d,ref_subset16(A,FB_REF),ca,PATHS15_REF,"hidden")
nms<-c("solutions","certificates","dual","support","path_metrics","first_actions","columns","rules")
sub<-setNames(lapply(nms,function(n){a<-readt(dir,n);a[a$context_id==ca$context_id&a$group=="joint",]}),nms)
o<-readt(dir,"oracle");o<-o[o$context_id==ca$context_id,];oracle<-o$known_world_optimum[match(g$env,o$environment)]
audit<-function(x)ref_audit_pool15(g,"flex",oracle,x)
audit(sub)
mut<-function(n,col,idx,v,label){z<-sub;z[[n]][[col]][idx]<-v;kill(label,function()audit(z))}
mut("support","lambda",1,sub$support$lambda[1]+.01,"nonunit mixture")
mut("dual","rhs",1,sub$dual$rhs[1]+.01,"dual rhs drift")
mut("dual","multiplier",2,-.01,"negative multiplier")
mut("certificates","price",1,sub$certificates$price[1]+.01,"forged global price")
mut("solutions","lower",1,sub$solutions$lower[1]+.01,"false optimum")
mut("columns","E",1,sub$columns$E[1]+.01,"forged policy metric")
mut("rules","action",1,"inaccurate","inadmissible focal action")
mut("first_actions","probability",1,sub$first_actions$probability[1]+.01,"forged root policy")
cat("II-M16",killed,"semantic mutation kills PASS\n")
