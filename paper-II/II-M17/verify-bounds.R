# Independent replay through the normalized reference graph, then independently
# reduce each candidate mixture's full-closure interval. No M17 production imports.
options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference17.R")
X<-ref_design17();d<-read_ref11("baseline/m11/config")
W<-readt(dir,"worlds");M<-readt(dir,"marginal");K<-readt(dir,"kernels");V<-readt(dir,"columns");S<-readt(dir,"solutions");O<-readt(dir,"oracle");L<-readt(dir,"support");rules<-readt(dir,"rules")
couple<-readt(dir,"coupling");witness<-readt(dir,"envelope_witnesses");bound<-readt(dir,"candidate_bounds");final<-readt(dir,"full_bounds")
key<-c("scenario","base_environment","path_id","t","skill","action");parts<-split(seq_len(nrow(M)),keys(M,key))
bank<-list();low<-high<-avg<-list();numeric_cols<-c("hire","flag","reject","retain","screen","slots","applications","intake")
# Rebuild support bank using per-key column means only for determining reachability.
for(i in seq_along(parts)){
 z<-M[parts[[i]],];r<-z[1,key];a<-as.matrix(z[numeric_cols]);p<-as.matrix(z[c("hire","flag","reject")])
 avg[[i]]<-cbind(r,as.data.frame(as.list(colMeans(a))))
 low[[i]]<-cbind(r,as.data.frame(as.list(apply(p,2,min))));high[[i]]<-cbind(r,as.data.frame(as.list(apply(p,2,max))))
}
q<-bnd(avg);q$environment<-paste("outer",q$path_id,q$base_environment,sep=":");w<-W[W$feedback_id=="frozen",];w$environment<-paste("outer",w$path_id,w$base_environment,sep=":")
bank<-list(worlds=w,kernels=q,demand=readt(dir,"demand"));lo<-bnd(low);hi<-bnd(high)
# Direct coupling check: for each panel reference and period, maximize TV
# over every marginal endpoint at every truthful application category.
out<-list();cw<-W[W$feedback_id=="closure",];kk<-split(K[startsWith(K$environment,"closure:"),],keys(K[startsWith(K$environment,"closure:"),],c("scenario","environment")))
for(i in seq_len(nrow(cw))){
 w<-cw[i,];z<-kk[[paste(w$scenario,w$environment,sep="|")]]
 # keys() separator is inherited; fall back to matching the same generated key.
 if(is.null(z))z<-kk[[keys(w,c("scenario","environment"))]]
 eta<-0
 for(t in 1:4){
  v<-z[z$t==t,];mx<-0
  for(j in seq_len(nrow(v))){
   k<-data.frame(scenario=w$scenario,base_environment=w$base_environment,path_id=w$path_id,t=t,skill=v$skill[j],action=v$action[j])
   a<-M[parts[[keys(k,key)]],c("hire","flag","reject")];check(nrow(a)>0,"M17_REF_COUPLE_KEY")
   b<-as.numeric(v[j,c("hire","flag","reject")]);mx<-max(mx,.5*max(rowSums(abs(sweep(as.matrix(a),2,b,"-")))))
  }
  eta<-eta+(1-eta)*mx;out[[length(out)+1]]<-data.frame(scenario=w$scenario,environment=w$environment,t=t,tv=mx,eta=eta)
 }
}
compare(couple,bnd(out),c("scenario","environment","t"),"M17 coupling exact marginal maxima")
# Reference reward range includes every inherited flow and terminal feature.
ref_range<-function(ca){
 a<-d$dyn;delta<-a$discount;pr<-d$payoff;eff<-c(d$actions$effort[d$actions$action=="basic"],d$slices$cost[1])
 flow<-c(a$wait_reward,a$train_reward,a$build_reward,a$wait_reward-eff,a$wait_reward-eff-pr$worker_flag,a$stop_reward,ca$bridge_reward,-a$default_loss,pr$wage,pr$wage-pr$worker_separation,ca$outside_reward,-a$distress_loss,-a$recovery_loss)
 feat<-as.matrix(expand.grid(0:1,0:1,0:1));terminal<-c(a$terminal_distress,a$terminal_outside,as.vector(feat%*%c(a$terminal_job,a$terminal_skill,a$terminal_evidence)))
 list(flow=diff(range(flow))*delta^(0:3),term=diff(range(terminal))*delta^4,min=sum(min(flow)*delta^(0:3))+min(terminal)*delta^4,stop=a$stop_reward+sum(ca$outside_reward*delta^(1:3))+a$terminal_outside*delta^4)
}
ref_envelope<-function(g,r,rg,sc){
 # Independent conditional probabilities are explicit in reference edges.
 # per-application lower/upper probabilities are looked up by world keys.
 look<-list()
 for(t in 1:4)for(skill in c("L","H"))for(ac in c("basic","evidence")){
  get<-function(A){z<-A[A$scenario==sc&A$t==t&A$skill==skill&A$action==ac,];idx<-match(keys(g$worlds,c("base_environment","path_id")),keys(z,c("base_environment","path_id")));check(!anyNA(idx),"M17_REF_ENVELOPE_LOOKUP");as.matrix(z[idx,c("hire","flag","reject")])}
  look[[paste(t,skill,ac)]]<-list(l=get(lo),h=get(hi))
 }
 a<-1L;masslo<-masshi<-g$root;flows<-0;completed<-0L
 for(t in 1:4){
  z<-g$G[[t]];r0<-r[r$t==t,];j<-match(g$paths[[t]][a],r0$path);act<-r0$action[j];absent<-which(is.na(j))
  for(i in absent){avail<-ACTIONS[z$lookup[a[i],]>0];act[i]<-intersect(c("stop","work","outside","distress","default","wait"),avail)[1]}
  completed<-completed+length(absent);ac<-z$lookup[cbind(a,match(act,ACTIONS))];check(all(ac>0),"M17_REF_ENVELOPE_ACTION")
  ix<-which(z$aidx%in%ac);par<-match(z$origin[ix],a);pl<-ph<-z$P[ix,,drop=FALSE]
  for(i in seq_along(ix)){
   k<-ix[i];action<-z$action[z$aidx[k]]
   if(action%in%c("basic","evidence")){
    sk<-skill_ref[g$S[[t]][z$origin[k],2]];label<-tail(strsplit(g$paths[[t+1]][k],"/",fixed=TRUE)[[1]],1);event<-strsplit(label,":",fixed=TRUE)[[1]][2]
    p<-look[[paste(t,sk,action)]];pl[i,]<-p$l[,event];ph[i,]<-p$h[,event]
   }
  }
  masslo<-masslo[par,,drop=FALSE]*pl;masshi<-masshi[par,,drop=FALSE]*ph;flows<-flows[par]+z$rew[ix];a<-ix
 }
 f<-g$F[a,,drop=FALSE];pay<-flows+f[,1];check(min(pay)>=rg$min-1e-10,"M17_REF_PAY_RANGE")
 E<-pmax(0,colSums(masslo*f[,2]));D<-pmax(0,pmin(1,colSums(masshi*f[,3]),1-colSums(masslo*(1-f[,3]))));U<-rg$min+colSums(masslo*(pay-rg$min))
 data.frame(environment=g$env,employment_lower=E,distress_upper=D,utility_lower=U,completion_nodes=completed,base_environment=g$worlds$base_environment,path_id=g$worlds$path_id)
}
out<-list()
for(i in seq_len(nrow(X$D))){
 ca<-X$D[i,];rg<-ref_range(ca);g<-ref_graph15(d,bank,ca,PATHS15_REF,"hidden");rr<-rules[rules$context_id==ca$context_id&rules$group=="joint",];ev<-list()
 for(col in unique(rr$column)){
  e<-ref_envelope(g,rr[rr$column==col,],rg,ca$scenario);ev[[as.character(col)]]<-e;out[[length(out)+1]]<-cbind(context_id=ca$context_id,column=col,e)
 }
 cat("reference envelope",ca$context_id,"\n");flush.console();rm(g);invisible(gc())
}
compare(witness,bnd(out),c("context_id","column","environment"),"M17 independent marginal-product replay")
# Independently reduce each mixture by using split matrices and direct rows.
check(nrow(bound)==nrow(S[S$group=="joint",])&&!anyDuplicated(keys(bound,c("context_id","objective"))),"M17 bound domain")
for(i in seq_len(nrow(X$D))){
 ca<-X$D[i,];id<-ca$context_id;rg<-ref_range(ca);ww<-W[W$scenario==ca$scenario,];or<-O[O$context_id==id,]
 ref<-ww[ww$feedback_id=="closure",];ref$eta<-ref$deltaU<-ref$oracle<-NA_real_
 for(j in seq_len(nrow(ref))){
  c0<-couple[couple$scenario==ca$scenario&couple$environment==ref$environment[j],];c0<-c0[order(c0$t),];check(nrow(c0)==4,"M17_REF_DELTA")
  ref$eta[j]<-c0$eta[4];ref$deltaU[j]<-sum(c0$eta*rg$flow)+c0$eta[4]*rg$term;ref$oracle[j]<-or$known_world_optimum[match(ref$environment[j],or$environment)]
 }
 groups<-split(seq_len(nrow(ref)),keys(ref,c("base_environment","path_id")));orUpper<-vapply(groups,function(j)min(ref$oracle[j]+ref$deltaU[j]),0.0)
 stopR<-max(0,max(orUpper,or$known_world_optimum[or$feedback_id!="closure"])-rg$stop)
 for(j in which(bound$context_id==id)){
  b<-bound[j,];s<-S[S$context_id==id&S$group=="joint"&S$objective==b$objective,];check(nrow(s)==1,"M17_REF_BOUND_KEY")
  if(s$status!="OPTIMAL_CERTIFIED"){check(b$status==if(s$status=="INFEASIBLE_CERTIFIED")"FULL_INFEASIBLE_CERTIFIED"else"FULL_UNRESOLVED","M17_REF_BOUND_INFEASIBLE");check(all(is.na(b[setdiff(names(b),c("context_id","objective","cap","floor","status"))])),"M17_REF_BOUND_NA");next}
  su<-L[L$context_id==id&L$group=="joint"&L$objective==b$objective,];m<-matrix(0,nrow(ww),3);en<-matrix(0,length(groups),3);idx<-names(groups)
  for(k in seq_len(nrow(su))){
   v<-V[V$context_id==id&V$group=="joint"&V$column==su$column[k],];v<-v[match(ww$environment,v$environment),];check(!anyNA(v$environment),"M17_REF_BOUND_SUPPORT")
   m<-m+as.matrix(v[c("E","D","U")])*su$lambda[k]
   e<-witness[witness$context_id==id&witness$column==su$column[k],];e<-e[match(idx,keys(e,c("base_environment","path_id"))),];check(!anyNA(e$environment),"M17_REF_BOUND_ENV_SUPPORT")
   en<-en+as.matrix(e[c("employment_lower","distress_upper","utility_lower")])*su$lambda[k]
  }
  finite<-which(ww$feedback_id!="closure");v<-m[match(ref$environment,ww$environment),];oo<-or$known_world_optimum[match(ww$environment[finite],or$environment)]
  e<-min(m[finite,1]);dd<-max(m[finite,2]);u<-min(m[finite,3]);r<-max(oo-m[finite,3])
  for(k in seq_along(groups)){
   ix<-groups[[k]]
   e<-min(e,max(0,max(v[ix,1]-ref$eta[ix]),en[k,1]))
   dd<-max(dd,min(1,min(v[ix,2]+ref$eta[ix]),en[k,2]))
   u<-min(u,max(max(v[ix,3]-ref$deltaU[ix]),en[k,3]))
   r<-max(r,min(min(pmax(0,ref$oracle[ix]-v[ix,3]+2*ref$deltaU[ix])),max(0,orUpper[k]-en[k,3])))
  }
  wt<-if(dd<=s$cap+1e-10)1 else s$cap/dd
  if(s$floor==0&&((s$objective=="utility"&&u<rg$stop-1e-10)||(s$objective=="regret"&&r>stopR+1e-10)))wt<-0
  E<-wt*e;D1<-wt*dd;U<-wt*u+(1-wt)*rg$stop;R<-wt*r+(1-wt)*stopR;status<-if(E+1e-10>=s$floor&&D1<=s$cap+1e-10)"FULL_BOUNDED"else"FULL_LOWER_UNRESOLVED"
  val<-if(status=="FULL_BOUNDED")switch(s$objective,employment_zero=E,employment_ten=E,utility=U,regret=-R,mandate=U)else NA_real_
  if(!(b$status==status&&near_ref(as.numeric(b[c("panel_upper","panel_weight","employment_lower","distress_upper","utility_lower","regret_upper")]),c(s$upper,wt,E,D1,U,R),1e-8))){
    print(c(id,b$objective,b$status,status));print(as.numeric(b[c("panel_upper","panel_weight","employment_lower","distress_upper","utility_lower","regret_upper")]));print(c(s$upper,wt,E,D1,U,R));stop("M17_REF_BOUND_VALUES",call.=FALSE)
  }
  check(isTRUE(all.equal(b$witness_lower,val,tolerance=1e-8))&&isTRUE(all.equal(b$gap,s$upper-val,tolerance=1e-8))&&(is.na(val)||val<=s$upper+1e-6),"M17_REF_BOUND_INTERVAL")
 }
 cs<-bound[bound$context_id==id,];f0<-final[final$context_id==id,];check(nrow(cs)==nrow(f0)&&!anyDuplicated(f0$objective),"M17_REF_RESCUE_DOMAIN")
 for(k in seq_len(nrow(cs))){
  b<-cs[k,];a<-f0[f0$objective==b$objective,];expect<-b;src<-b$objective
  if(b$objective=="mandate"&&!is.na(b$panel_upper)){
   eligible<-cs[cs$status=="FULL_BOUNDED"&!is.na(cs$employment_lower)&cs$employment_lower>=b$floor-1e-10&cs$distress_upper<=b$cap+1e-10,]
   for(l in seq_len(nrow(eligible))){
    x<-eligible[l,];alpha<-if(rg$stop-x$utility_lower>1e-10)min(1,b$floor/x$employment_lower)else 1;u<-alpha*x$utility_lower+(1-alpha)*rg$stop
    if(is.na(expect$witness_lower)||u>expect$witness_lower+1e-10){
     expect$status<-"FULL_BOUNDED";expect$witness_lower<-u;expect$gap<-expect$panel_upper-u;expect$panel_weight<-alpha*x$panel_weight;expect$employment_lower<-alpha*x$employment_lower;expect$distress_upper<-alpha*x$distress_upper;expect$utility_lower<-u;expect$regret_upper<-alpha*x$regret_upper+(1-alpha)*stopR;src<-x$objective
    }
   }
  }
  compare(a[names(expect)],expect,c("context_id","objective"),"M17 cross-objective bound");check(a$witness_objective==src,"M17_REF_RESCUE_SOURCE")
 }
}
cat("II-M17 independent full-closure bounds: coupling, marginal-product replay, and 30 intervals PASS\n")
