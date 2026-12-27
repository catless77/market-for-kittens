options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference22.R")
X<-ref_design17();d<-read_ref11("baseline/m11/config");raw<-read_ref19()
names0<-c("design","coverage","contexts","rounds","support","rules","dual","first_actions","group_bounds","separation","queries")
T<-setNames(lapply(names0,function(n)readt(dir,n)),names0)
D<-T$design;C0<-T$contexts;Q<-T$queries;R<-T$rounds
sc<-c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26")
check(nrow(D)==35&&identical(D$context_id,sprintf("s%03d",1:35))&&all(D$scenario==sc[match(D$J,paste0("J",1:3))])&&all(D$H==4&D$cap==.1),"REF22_DESIGN")
# Independent Cartesian checks of every predeclared structural family.
b<-D[D$axis=="base",];check(nrow(b)==9&&setequal(keys(b,c("J","cash")),keys(expand.grid(J=paste0("J",1:3),cash=c(2,4,6)),c("J","cash"))),"REF22_BASE")
p<-D[D$axis=="path_support",];check(nrow(p)==12&&setequal(keys(p,c("J","cash","path_set")),keys(expand.grid(J=paste0("J",1:3),cash=c(2,6),path_set=c("mild","flat")),c("J","cash","path_set"))),"REF22_PATHS")
a<-D[D$axis=="outside",];check(nrow(a)==4&&all(a$J=="J3")&&setequal(keys(a,c("cash","outside_reward")),keys(expand.grid(cash=c(2,6),outside_reward=c(0,.36)),c("cash","outside_reward"))),"REF22_OUTSIDE")
t<-D[D$axis=="training",];check(nrow(t)==4&&all(t$J=="J3")&&setequal(keys(t,c("cash","train_tokens")),keys(expand.grid(cash=c(2,6),train_tokens=c(1,3)),c("cash","train_tokens"))),"REF22_TRAINING")
v<-D[D$axis=="bridge",];check(nrow(v)==2&&all(v$J=="J3")&&setequal(v$cash,c(2,6))&&all(v$bridge_net==0&v$bridge_reward==.03),"REF22_BRIDGE")
i<-D[D$axis=="outside_training",];check(nrow(i)==4&&all(i$J=="J3"&i$cash==2)&&setequal(keys(i,c("outside_reward","train_tokens")),keys(expand.grid(outside_reward=c(0,.36),train_tokens=c(1,3)),c("outside_reward","train_tokens"))),"REF22_INTERACTION")
check(all(D$outside_reward[!D$axis%in%c("outside","outside_training")]==.18)&&all(D$train_tokens[!D$axis%in%c("training","outside_training")]==2)&&all(D$bridge_net[D$axis!="bridge"]==1&D$bridge_reward[D$axis!="bridge"]==.12)&&all(D$path_set[D$axis!="path_support"]=="full"),"REF22_FIXED_COORDINATES")
check(setequal(C0$context_id,D$context_id)&&!anyDuplicated(C0$context_id)&&setequal(Q$context_id,D$context_id)&&!anyDuplicated(Q$query_id)&&!anyDuplicated(R$run_id)&&setequal(Q$query_id,R$query_id),"REF22_SCOPE")
for(n in c("support","rules","dual","first_actions","group_bounds","separation"))check(setequal(T[[n]]$run_id,R$run_id),"REF22_RUN_SCOPE")
check(setequal(keys(T$coverage,c("scenario","path_set")),keys(D,c("scenario","path_set"))),"REF22_COVERAGE_SCOPE")
cache<-new.env(parent=emptyenv())
for(di in seq_len(nrow(D))){
 ca<-D[di,];id<-ca$context_id
 if(length(args)>1&&id!=args[2])next
 key<-paste(ca$scenario,ca$path_set);x<-get0(key,cache,inherits=FALSE)
 if(is.null(x)){
  x<-ref_input22(raw,ca$scenario,ca$path_set);x$C<-ref_count19(x$A,x$B)
  compare(T$coverage[T$coverage$scenario==ca$scenario&T$coverage$path_set==ca$path_set,names(x$C)],x$C,c("base_environment","path_id"),"REF22 coverage")
  x$P<-ref_marginal22(x$A,x$B)
  x$panel<-ref_panel21(x$A,x$B)
  # Normalized direct forward replay on every J1/J3 trajectory; J2
  # verifies group bounds and exact per-group fallback if required.
  if(ca$J!="J2"){
   x$bank<-ref_bank20(x$A,x$B)
   x$env<-with(x$bank$seq,paste("closure",x$B$worlds$path_id[group],x$B$worlds$base_environment[group],paste(s1,s2,s3,s4,sep="."),sep=":"))
   check(!anyDuplicated(x$env),"REF22_FULL_ENV")
  }
  assign(key,x,cache)
 }
 A<-x$A;B<-x$B;C<-x$C
 master<-A[c("worlds","kernels","demand")]
 g<-ref_graph15(d,master,ca,x$ids,"hidden");outer<-ref_graph15(d,B,ca,x$ids,"hidden")
 S<-d$dyn$stop_reward+sum(ca$outside_reward*d$dyn$discount^(1:3))+d$dyn$terminal_outside*d$dyn$discount^4
 ct<-C0[C0$context_id==id,]
 check(near_ref(ct$stop_utility,S,1e-12)&&ct$initial_worlds==g$W&&ct$finite_worlds==sum(A$worlds$feedback_id!="closure")&&ct$panel_closure==sum(A$worlds$feedback_id=="closure")&&ct$full_closure==sum(C$trajectories)&&ct$groups==nrow(C),"REF22_CONTEXT")
 qs<-Q[Q$context_id==id,];check(nrow(qs)==6&&identical(qs$lambda,c(0,1,3,6,12,Inf))&&near_ref(qs$w,c(0,.5,.75,6/7,12/13,1),1e-12),"REF22_ANCHORS")
 for(qi in seq_len(nrow(qs))){
  q<-qs[qi,];rr<-R[R$query_id==q$query_id,];check(nrow(rr)==q$rounds&&identical(rr$round,seq_len(nrow(rr)))&&nrow(rr)<=12&&all(rr$w==q$w&rr$lambda==q$lambda&rr$cap==ca$cap),"REF22_ROUND_ORDER")
  low<--Inf;high<-Inf;best<-NULL;uid<-NA_character_
  for(ri in seq_len(nrow(rr))){
   s<-rr[ri,];get<-function(n)T[[n]][T[[n]]$run_id==s$run_id,]
   check(g$W==s$master_worlds,"REF22_MASTER_COUNT")
   sup<-get("support");rule<-get("rules")
   m<-ref_master22(g,s,sup,rule,get("dual"),get("first_actions"))
   poly<-ref_poly21(outer,rule,sup,S);bounds<-ref_intervals22(poly,x$P,S)
   b<-get("group_bounds");compare(b[names(C)],C,c("base_environment","path_id"),"REF22 group coverage")
   b<-b[match(keys(C,c("base_environment","path_id")),keys(b,c("base_environment","path_id"))),]
   check(near_ref(as.vector(bounds),as.vector(as.matrix(b[c("interval_E","interval_D","interval_U")])),1e-9),"REF22_INTERVAL")
   att<-c(E=min(m[,"E"]),D=max(m[,"D"]),U=min(m[,"U"]));bound<-att
   if(ca$J!="J2"){
    v<-ref_full18(outer,x$bank,rule,sup);mc<-which(master$worlds$feedback_id=="closure");ix<-match(master$worlds$environment[mc],x$env)
    check(!anyNA(ix)&&near_ref(as.vector(v[ix,c("E","D","U")]),as.vector(m[mc,c("E","D","U")]),1e-9),"REF22_MASTER_REPLAY")
    ext<-t(vapply(x$bank$groups,function(j)c(E=min(v[j,"E"]),D=max(v[j,"D"]),U=min(v[j,"U"])),numeric(3)))
    check(all(bounds[,"E"]<=ext[,"E"]+1e-9&bounds[,"D"]>=ext[,"D"]-1e-9&bounds[,"U"]<=ext[,"U"]+1e-9),"REF22_BOUND_SOUNDNESS")
   }else{
    pv<-ref_full18(outer,x$panel,rule,sup);mc<-which(master$worlds$feedback_id=="closure")[seq_len(nrow(x$panel$seq))]
    check(near_ref(as.vector(pv[,c("E","D","U")]),as.vector(m[mc,c("E","D","U")]),1e-9),"REF22_PANEL_REPLAY")
   }
   for(i in seq_len(nrow(C))){
    z<-bounds[i,];exact<-z["E"]<att["E"]-1e-10||z["D"]>att["D"]+1e-10||z["U"]<att["U"]-1e-10
    if(exact){
     check(b$method[i]=="EXACT_GROUP","REF22_PRUNING")
     if(ca$J=="J2"){
      sq<-ref_seq21(A,B,i);check(nrow(sq)==C$trajectories[i],"REF22_EXACT_COUNT")
      v0<-ref_full18(outer,ref_b21(A,B,sq),rule,sup);z<-c(E=min(v0[,"E"]),D=max(v0[,"D"]),U=min(v0[,"U"]))
     }else z<-ext[i,]
     check(is.finite(b$mass_error[i])&&b$mass_error[i]<1e-10,"REF22_EXACT_MASS")
     for(k in 1:3)if(if(k==2)z[k]>att[k]+1e-12 else z[k]<att[k]-1e-12)att[k]<-z[k]
    }else check(b$method[i]=="GROUP_INTERVAL"&&is.na(b$mass_error[i]),"REF22_PRUNING")
    check(near_ref(z,as.numeric(b[i,c("cert_E","cert_D","cert_U")]),1e-9),"REF22_CERTIFICATE")
    bound<-c(E=min(bound["E"],z["E"]),D=max(bound["D"],z["D"]),U=min(bound["U"],z["U"]))
   }
   ex<-c(E=max(0,min(bound["E"],att["E"])),D=min(1,max(bound["D"],att["D"])),U=min(bound["U"],att["U"]))
   check(max(abs(ex-att))<=1.1e-10&&near_ref(ex,as.numeric(s[c("full_E","full_D","full_U")]),1e-9),"REF22_FULL_BOUND")
   if(ca$J!="J2"){
    f<-m[-mc,,drop=FALSE];true<-c(E=min(v[,"E"],f[,"E"]),D=max(v[,"D"],f[,"D"]),U=min(v[,"U"],f[,"U"]))
    check(near_ref(ex,true,1e-9),"REF22_FULL_EXACT_CORRESPONDENCE")
   }
   nx<-sum(b$trajectories[b$method=="EXACT_GROUP"]);check(s$expanded_trajectories==nx&&s$pruned_trajectories==sum(C$trajectories)-nx,"REF22_COVERAGE_TOTAL")
   feasible<-ex["D"]<=ca$cap+1e-8;val<-s$w*ex["E"]+(1-s$w)*ex["U"]
   check(s$feasible==feasible&&near_ref(s$candidate_score,val,1e-9),"REF22_SCORE")
   if(feasible&&val>low){low<-val;best<-s};if(s$restricted_upper<high){high<-s$restricted_upper;uid<-s$run_id}
   check(near_ref(c(s$incumbent_lower,s$incumbent_upper,s$gap),c(low,high,high-low),1e-9),"REF22_NESTING")
   status<-if(high-low<=2e-7)"CLOSED_NUMERIC"else if(ri==12)"ROUND_LIMIT_BOUNDED"else"CONTINUE"
   check(s$status==status&&(status=="CONTINUE")==(ri<nrow(rr)),"REF22_TERMINATION")
   sep<-get("separation");check(identical(sep$metric,c("E","D","U"))&&near_ref(sep$bound,ex,1e-9)&&near_ref(sep$attained,att,1e-9),"REF22_SEPARATOR")
   viol<-c(if(s$w>0)s$restricted_E-ex["E"]else NA_real_,ex["D"]-s$cap,if(s$w<1)s$restricted_U-ex["U"]else NA_real_)
   check(identical(is.na(sep$violation),unname(is.na(viol)))&&near_ref(sep$violation[!is.na(viol)],viol[!is.na(viol)],1e-9),"REF22_VIOLATION")
   added<-character()
   for(j in 1:3){
    z<-sep[j,];met<-z$metric;k<-match(z$environment,g$env)
    if(!is.na(k))value<-m[k,met]else{
     i<-match(paste(z$base_environment,z$path_id),paste(B$worlds$base_environment,B$worlds$path_id))
     sq<-as.integer(z[paste0("s",1:4)])
     check(!is.na(i)&&!anyNA(sq)&&z$environment==paste("closure",z$path_id,z$base_environment,paste(sq,collapse="."),sep=":"),"REF22_WITNESS_WORLD")
     if(ca$J!="J2"){
      k<-match(z$environment,x$env);check(!is.na(k)&&x$bank$seq$group[k]==i,"REF22_WITNESS_WORLD");value<-v[k,met]
     }else{
      seq<-ref_seq21(A,B,i);ix<-which(rowSums(as.matrix(seq[paste0("s",1:4)])==matrix(sq,nrow(seq),4,byrow=TRUE))==4)
      check(length(ix)==1,"REF22_WITNESS_WORLD");value<-ref_full18(outer,ref_b21(A,B,seq[ix,,drop=FALSE]),rule,sup)[1,met]
     }
    }
    check(near_ref(value,att[j],1e-9),"REF22_WITNESS_ATTAINMENT")
    new<-status=="CONTINUE"&&!is.na(viol[j])&&viol[j]>1e-8&&!z$environment%in%c(g$env,added)
    check(z$added==new,"REF22_ADMISSION")
    if(new){a<-ref_add18(A,B,z);master$worlds<-rbind(master$worlds,a$worlds);master$kernels<-rbind(master$kernels,a$kernels);added<-c(added,z$environment)}
   }
   if(length(added))g<-ref_graph15(d,master,ca,x$ids,"hidden")
   check(status!="CONTINUE"||length(added)>0,"REF22_PROGRESS")
   cat("independent",s$run_id,ca$J,"full bounds/pricing",nx,"expanded",length(added),"admitted\n");flush.console()
  }
  check(!is.null(best)&&q$status==status&&near_ref(as.numeric(q[c("E","D","U","lower","upper","gap")]),c(as.numeric(best[c("full_E","full_D","full_U")]),low,high,high-low),1e-9)&&q$witness_run==best$run_id&&q$upper_run==uid,"REF22_QUERY_RESULT")
 }
 rm(g,outer);invisible(gc())
}
cat("II-M22 independent",if(length(args)>1)args[2]else"all 35 cases","full support, global dual pricing, group separation and fixed-world replay PASS\n")
