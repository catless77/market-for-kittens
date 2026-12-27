options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference.R")
X<-ref_design13();D<-X$D;P<-X$P;d0<-read_ref11("baseline/m11/config");B<-ref_bank12(d0);A<-ref_augment13(B,P);G<-ref_groups13(P)
tables<-c("contexts","parameters","slices","origins","worlds","kernels","thresholds","membership","oracle","graphs","solutions","policy_metrics","certificates","dual","support","columns","rules","transfers","transfer_metrics")
T<-setNames(lapply(tables,function(n)readt(dir,n)),tables)
for(n in tables)check(!anyDuplicated(names(T[[n]])),paste("REF_DUP_HEADER",n))
compare(T$contexts,D,"context_id","contexts")
compare(T$parameters,P,"parameter_id","parameters")
sk<-c("scenario","world","lambda","cost");ok<-c(sk,"profile","regime","tag")
compare(T$slices,B$base$slices,sk,"slices");compare(T$origins,B$base$origins,ok,"origins")
compare(T$worlds,A$worlds,c("scenario","environment"),"joint worlds")
compare(T$kernels,A$kernels,c("scenario","environment","skill","action"),"joint kernels")
compare(T$thresholds,A$thresholds,"scenario","thresholds")
compare(T$membership,ref_membership13(A,P),c("scenario","environment","group"),"membership")
for(n in c("slices","origins","worlds","kernels")){
  a<-if(n=="kernels")B$kernels else B$base[[n]]
  key<-switch(n,slices=sk,origins=ok,worlds=c("scenario","environment"),kernels=c("pass_scale","scenario","environment","skill","action"))
  compare(a,readt("baseline/m12/expected",n),key,paste("M12 bank",n))
}
core<-setdiff(tables,c("contexts","parameters","slices","origins","worlds","kernels","thresholds","membership"))
pool<-bnd(lapply(seq_len(nrow(D)),function(i){
  c<-D[i,];bnd(lapply(names(G),function(g)bnd(lapply(ref_modes13(g),function(m)bnd(lapply(ref_menus13(g,m),function(menu)
    tag_ref11(ref_prefix13(c,g,m,menu),data.frame(objective=c("maximin","mandate",if(menu%in%c("full","full_no_exit"))"minimax_regret"else character())))))))))
}))
for(n in core){
  t<-T[[n]];key<-intersect(c("context_id","scenario","cash","group","disclosure","information","menu","objective"),names(t))
  check(all(keys(t,key)%in%keys(pool,key)),paste("REF_POOL_DOMAIN",n))
  if(n%in%c("transfers","transfer_metrics"))check(all(t$disclosure=="both"&t$information=="none"),"REF_TRANSFER_DOMAIN")
}
# Exact overlap of conditioned M13 parameter pairs with M12 predecessor
# settings: 96 factorial + 6 central nominal cells. Witness ties can change;
# check certified optimal values, slacks, feasibility and known-world oracles.
audit_predecessor13<-function(){
  old<-readt("baseline/m12/expected","design");s<-readt("baseline/m12/expected","solutions");c<-readt("baseline/m12/expected","certificates");o<-readt("baseline/m12/expected","oracle")
  z<-merge(D,P,by=NULL);k<-c("scenario","cash","H","outside_reward","train_tokens","signal_accuracy","probe_fee","train_success","pass_scale")
  old<-old[old$panel%in%c("factorial","benchmark"),];j<-match(keys(z,k),keys(old,k));rows<-which(!is.na(j))
  check(length(rows)==102,"REF_M12_PARAMETER_OVERLAP")
  nsol<-nor<-0
  for(i in rows){
    cc<-z[i,];id<-old$case_id[j[i]];g<-paste0("both_",cc$parameter_id)
    a<-T$solutions[T$solutions$context_id==cc$context_id&T$solutions$group==g,];b<-s[s$case_id==id&s$information=="none"&s$menu%in%c("full","full_no_exit"),]
    b<-b[match(keys(a,c("menu","objective")),keys(b,c("menu","objective"))),]
    check(nrow(a)==6&&nrow(b)==6&&identical(a$status,b$status)&&near_ref(a$min_violation,b$min_violation,TOL),"REF_M12_STATUS_SLACK")
    q<-a$status=="OPTIMAL_CERTIFIED"
    check(all(a$lower[q]<=b$upper[q]+TOL&b$lower[q]<=a$upper[q]+TOL),"REF_M12_VALUE")
    a1<-T$certificates[T$certificates$context_id==cc$context_id&T$certificates$group==g&T$certificates$phase=="feasibility",]
    b1<-c[c$case_id==id&c$information=="none"&c$menu%in%c("full","full_no_exit")&c$phase=="feasibility",]
    b1<-b1[match(a1$menu,b1$menu),]
    check(nrow(a1)==2&&all(a1$lower<=b1$upper+TOL&b1$lower<=a1$upper+TOL),"REF_M12_PHASE1")
    a2<-T$oracle[T$oracle$context_id==cc$context_id&startsWith(T$oracle$environment,paste0(cc$parameter_id,":")),c("benchmark","environment","known_world_optimum")]
    a2$environment<-sub("^[^:]+:","",a2$environment)
    b2<-o[o$case_id==id,c("benchmark","environment","known_world_optimum")]
    compare(a2,b2,c("benchmark","environment"),"REF_M12_ORACLE")
    nsol<-nsol+nrow(a);nor<-nor+nrow(a2)
  }
  cat("II-M13 M12 overlap:",length(rows),"parameter-informed contexts;",nsol,"objective results;",nor,"oracle rows PASS\n")
}
case_ref13<-function(ca){
  gs<-list()
  for(g in names(G))gs[[g]]<-setNames(lapply(ref_modes13(g),function(m)ref_graph13(d0,A,ca,G[[g]],m)),ref_modes13(g))
  env<-gs$hidden$none$env
  oracle<-list()
  for(menu in c("full","full_no_exit")){
    # Independent known-world values, evaluated with a one-hot utility weight
    # on the independently reconstructed full hidden graph.
    q<-gs$hidden$none;v<-vapply(seq_len(q$W),function(i){w<-numeric(q$W*length(MET));w[i]<-1;ref_price11(q,w,menu)},0.0)
    oracle[[menu]]<-setNames(v,env)
  }
  sub<-lapply(T[core],function(x)x[x$context_id==ca$context_id,,drop=FALSE])
  list(ca=ca,gs=gs,oracle=oracle,sub=sub)
}
audit_transfers13<-function(x){
  ca<-x$ca;h<-x$gs$hidden$none;sub<-x$sub
  out<-metrics<-list()
  for(g in names(G)[startsWith(names(G),"both_")])for(menu in c("full","full_no_exit"))for(obj in c("maximin","mandate","minimax_regret")){
    p<-cbind(ref_prefix13(ca,g,"none",menu),objective=obj)
    sol<-sub$solutions[sub$solutions$group==g&sub$solutions$menu==menu&sub$solutions$objective==obj,]
    check(nrow(sol)==1,"REF_TRANSFER_SOURCE")
    if(sol$status!="OPTIMAL_CERTIFIED"){
      out[[length(out)+1]]<-tag_ref11(p,data.frame(transfer_status="NO_CONDITIONAL_VALUE",worst_utility=NA_real_,worst_employment=NA_real_,worst_distress=NA_real_,max_regret=NA_real_,mandate_violation=NA_real_));next
    }
    sup<-sub$support[sub$support$group==g&sub$support$menu==menu&sub$support$objective==obj&sub$support$phase=="value",]
    r<-sub$rules[sub$rules$group==g&sub$rules$menu==menu,]
    q<-lapply(sup$column,function(c)ref_replay11(h,r[r$column==c,],menu))
    v<-Reduce("+",Map(function(a,l)a$v*l,q,sup$lambda));F<-Reduce("+",Map(function(a,l)a$first*l,q,sup$lambda))
    V<-mat_ref(v,h$W);or<-unname(x$oracle[[menu]][h$env])
    check(all(V[,"U"]<=or+TOL)&&all(abs(rowSums(F)-1)<TOL),"REF_TRANSFER_MASS")
    own<-sub$policy_metrics[sub$policy_metrics$group==g&sub$policy_metrics$menu==menu&sub$policy_metrics$objective==obj,]
    at<-match(own$environment,h$env);check(!anyNA(at)&&near_ref(as.vector(V[at,,drop=FALSE]),as.vector(as.matrix(own[MET])))&&near_ref(as.vector(F[at,,drop=FALSE]),as.vector(as.matrix(own[paste0("first_",ACTIONS)]))),"REF_TRANSFER_OWN")
    violation<-max(0,d0$mandate$min_employment-min(V[,"E"]),max(V[,"D"])-d0$mandate$max_distress)
    out[[length(out)+1]]<-tag_ref11(p,data.frame(transfer_status="REPLAYED",worst_utility=min(V[,"U"]),worst_employment=min(V[,"E"]),worst_distress=max(V[,"D"]),max_regret=max(or-V[,"U"]),mandate_violation=violation))
    metrics[[length(metrics)+1]]<-tag_ref11(p,data.frame(environment=h$env,V,F,check.names=FALSE))
  }
  compare(sub$transfers,bnd(out),c("group","menu","objective"),"transfers")
  compare(sub$transfer_metrics,bnd(metrics),c("group","menu","objective","environment"),"transfer_metrics")
}
audit_case13<-function(x){
  p<-x$ca[c("context_id","scenario","cash")];ca<-x$ca;sub<-x$sub;gs<-x$gs;h<-gs$hidden$none
  o<-bnd(lapply(names(x$oracle),function(k)tag_ref11(p,data.frame(benchmark=k,environment=h$env,known_world_optimum=unname(x$oracle[[k]][h$env])))))
  compare(sub$oracle,o,c("benchmark","environment"),"oracle")
  q<-list()
  for(g in names(gs))for(m in names(gs[[g]])){
    z<-gs[[g]][[m]]
    q[[length(q)+1]]<-tag_ref11(ref_prefix13(ca,g,m),data.frame(worlds=z$W,nodes=sum(vapply(z$S,nrow,1L)),actions=sum(vapply(z$G,function(h)length(h$action),1L)),edges=sum(vapply(z$G,function(h)length(h$aidx),1L)),terminal=nrow(z$F),roots=nrow(z$root)))
    for(menu in ref_menus13(g,m)){
      oracle<-unname(x$oracle[[if(menu=="full_no_exit")"full_no_exit"else"full"]][z$env])
      a<-lapply(sub[setdiff(core,c("oracle","graphs","transfers","transfer_metrics"))],function(t)t[t$group==g&t$information==m&t$menu==menu,,drop=FALSE])
      audit_pool11(z,menu,oracle,a,d0$mandate,ref_prefix13(ca,g,m,menu))
    }
  }
  compare(sub$graphs,bnd(q),c("group","information"),"graphs")
  audit_transfers13(x)
}
if(Sys.getenv("M13_VERIFY_LIBRARY")!="1"){
  audit_predecessor13();cat("II-M13 predecessor and augmented-bank reconstruction PASS\n")
  nodes<-certs<-policies<-replays<-0
  for(i in seq_len(nrow(D))){
    x<-case_ref13(D[i,]);audit_case13(x)
    nodes<-nodes+sum(x$sub$graphs$nodes);certs<-certs+nrow(x$sub$certificates);policies<-policies+length(unique(keys(x$sub$columns,c("group","information","menu","column"))));replays<-replays+sum(x$sub$transfers$transfer_status=="REPLAYED")
    cat("verified",x$ca$context_id,"\n");flush.console()
  }
  cat("II-M13 independent verification:",nrow(D),"contexts;",nodes,"history nodes;",certs,"global pricing certificates;",policies,"replayed deterministic policies;",replays,"transferred policy mixtures; all nineteen core tables checked\n")
}
