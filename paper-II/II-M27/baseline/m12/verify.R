options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected"
source("tests/reference.R")
D<-ref_design12();d0<-read_ref11("baseline/m11/config");B<-ref_bank12(d0)
tables<-c("design","slices","origins","worlds","kernels","oracle","graphs","solutions","policy_metrics","certificates","dual","support","columns","rules")
T<-setNames(lapply(tables,function(n)readt(dir,n)),tables)
for(n in tables)check(!anyDuplicated(names(T[[n]])),paste("REF_DUP_HEADER",n))
compare(T$design,D,"case_id","design")
compare(T$slices,B$base$slices,c("scenario","world","lambda","cost"),"slices")
compare(T$origins,B$base$origins,c("scenario","world","lambda","cost","profile","regime","tag"),"origins")
compare(T$worlds,B$base$worlds,c("scenario","environment"),"worlds")
compare(T$kernels,B$kernels,c("pass_scale","scenario","environment","skill","action"),"stressed kernels")
for(n in c("slices","origins","worlds","kernels","diagnostics")){
  key<-switch(n,slices=c("scenario","world","lambda","cost"),origins=c("scenario","world","lambda","cost","profile","regime","tag"),worlds=c("scenario","environment"),
    kernels=c("scenario","environment","skill","action"),diagnostics=c("scenario","environment"))
  compare(B$base[[n]],readt("baseline/m11/expected",n),key,paste("M11 bank",n))
}
core<-setdiff(tables,c("design","slices","origins","worlds","kernels"))
# Explicit global case domains; table rows may not leak into unsolved
# menu/mode/objective combinations. Per-case audit covers exact keys.
pools<-bnd(lapply(seq_len(nrow(D)),function(i){
  c<-D[i,];bnd(lapply(ref_modes12(c),function(m)bnd(lapply(ref_menus12(c,m),function(menu)
    tag_ref11(c[c("case_id","scenario","cash")],data.frame(information=m,menu=menu,objective=c("maximin","mandate",if(menu%in%c("full","full_no_exit"))"minimax_regret"else character())))))))
}))
for(n in core){
  t<-T[[n]];check(all(keys(t,c("case_id","scenario","cash"))%in%keys(D,c("case_id","scenario","cash"))),paste("REF_CASE_DOMAIN",n))
  key<-intersect(c("case_id","scenario","cash","information","menu","objective"),names(t))
  check(all(keys(t,key)%in%keys(pools,key)),paste("REF_POOL_DOMAIN",n))
}
# Full exact canonical M11 'none' correspondence at the original 51 cases:
# compare numerical summaries, oracle and graph topology, not a few aggregate counts.
bench<-D$case_id[D$panel=="benchmark"]
for(n in c("solutions","oracle","graphs")){
  a<-T[[n]][T[[n]]$case_id%in%bench,,drop=FALSE];a$case_id<-NULL
  b<-readt("baseline/m11/expected",n)
  if("information"%in%names(b))b<-b[b$information=="none",]
  key<-intersect(c("scenario","cash","menu","information","objective","benchmark","environment"),names(a))
  compare(a,b,key,paste("M11 benchmark",n))
}
case_ref12<-function(ca){
  d<-ref_params12(d0,ca);bank<-B$base;bank$kernels<-B$by[[as.character(ca$pass_scale)]]
  C<-ref_context(d,bank,ca$scenario);modes<-ref_modes12(ca)
  g<-setNames(lapply(modes,function(m)ref_graph11(d,C,ca$cash,m)),modes)
  oracle<-setNames(lapply(c("full","full_no_exit"),function(menu)vapply(seq_len(C$W),function(i){w<-numeric(C$W*length(MET));w[i]<-1;ref_price11(g$none,w,menu)},0.0)),c("full","full_no_exit"))
  sub<-lapply(T[core],function(x)x[x$case_id==ca$case_id,,drop=FALSE])
  list(ca=ca,C=C,g=g,oracle=oracle,sub=sub)
}
audit_case12<-function(x){
  p<-x$ca[c("case_id","scenario","cash")];ca<-x$ca;g<-x$g;sub<-x$sub
  o<-bnd(lapply(names(x$oracle),function(k)tag_ref11(p,data.frame(benchmark=k,environment=x$C$env,known_world_optimum=x$oracle[[k]]))))
  compare(sub$oracle,o,c("benchmark","environment"),"oracle")
  gg<-bnd(lapply(names(g),function(m){z<-g[[m]];tag_ref11(p,data.frame(information=m,worlds=z$W,nodes=sum(vapply(z$S,nrow,1L)),actions=sum(vapply(z$G,function(h)length(h$action),1L)),edges=sum(vapply(z$G,function(h)length(h$aidx),1L)),terminal=nrow(z$F),roots=nrow(z$root)))}))
  compare(sub$graphs,gg,"information","graphs")
  for(m in names(g))for(menu in ref_menus12(ca,m)){
    z<-lapply(sub[setdiff(core,c("oracle","graphs"))],function(t)t[t$information==m&t$menu==menu,,drop=FALSE])
    audit_pool11(g[[m]],menu,x$oracle[[if(menu=="full_no_exit")"full_no_exit"else"full"]],z,d0$mandate,cbind(p,menu=menu,information=m))
  }
}
if(Sys.getenv("M12_VERIFY_LIBRARY")!="1"){
  cat("II-M12 frozen M11 correspondence and stressed queue reconstruction PASS\n")
  nodes<-certs<-policies<-0
  for(i in seq_len(nrow(D))){
    x<-case_ref12(D[i,]);audit_case12(x);nodes<-nodes+sum(x$sub$graphs$nodes);certs<-certs+nrow(x$sub$certificates);policies<-policies+length(unique(keys(x$sub$columns,c("menu","information","column"))))
    cat("verified",x$ca$case_id,x$ca$panel,"\n");flush.console()
  }
  cat("II-M12 independent verification:",nrow(D),"cases;",nodes,"history nodes;",certs,"global pricing certificates;",policies,"replayed deterministic policies; all fourteen core tables checked\n")
}
