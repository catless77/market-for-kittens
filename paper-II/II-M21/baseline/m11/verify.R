options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"expected";conf<-if(length(args)>1)args[2]else"config"
source("tests/reference-bank.R");source("tests/reference-dynamic.R");source("tests/audit.R")
D<-read_ref11(conf);B<-ref_bank11(D)
tables<-c("slices","origins","worlds","kernels","diagnostics","cases","oracle","graphs","solutions","policy_metrics","certificates","dual","support","columns","rules","comparison","runway")
T<-setNames(lapply(tables,function(n)readt(dir,n)),tables)
for(n in tables)check(!anyDuplicated(names(T[[n]])),paste("REF_DUPLICATE_HEADER",n))
compare(T$slices,B$slices,c("scenario","world","lambda","cost"),"slices")
compare(T$origins,B$origins,c("scenario","world","lambda","cost","profile","regime","tag"),"origins")
compare(T$worlds,B$worlds,c("scenario","environment"),"worlds")
compare(T$kernels,B$kernels,c("scenario","environment","skill","action"),"kernels")
compare(T$diagnostics,B$diagnostics,c("scenario","environment"),"diagnostics")
compare(T$cases,D$cases,c("scenario","cash"),"cases")
# Global integrity: no unrequested case, menu, mode, objective or extra key.
core<-c("oracle","graphs","solutions","policy_metrics","certificates","dual","support","columns","rules")
for(n in core){
  t<-T[[n]];check(all(keys(t,c("scenario","cash"))%in%keys(D$cases,c("scenario","cash"))),paste(n,"case domain"))
  if("menu"%in%names(t))check(all(t$menu%in%MENUS&t$information%in%MODES&(t$information=="none"|t$menu%in%c("full","full_no_exit"))),paste(n,"menu domain"))
  if("objective"%in%names(t))check(all(t$objective%in%c("maximin","mandate","minimax_regret")&(t$objective!="minimax_regret"|t$menu%in%c("full","full_no_exit"))),paste(n,"objective domain"))
}
case_ref11<-function(ca){
  C<-ref_context(D,B,ca$scenario)
  g<-setNames(lapply(MODES,function(mode)ref_graph11(D,C,ca$cash,mode)),MODES)
  oracles<-setNames(lapply(c("full","full_no_exit"),function(menu)vapply(seq_len(C$W),function(i){w<-numeric(C$W*length(MET));w[i]<-1;ref_price11(g$none,w,menu)},0.0)),c("full","full_no_exit"))
  sub<-lapply(T[core],function(x)x[x$scenario==ca$scenario&x$cash==ca$cash,,drop=FALSE])
  list(ca=ca,C=C,g=g,oracles=oracles,sub=sub)
}
audit_case11<-function(x){
  ca<-x$ca;g<-x$g;sub<-x$sub;W<-x$C$W
  o<-bnd(lapply(names(x$oracles),function(k)tag_ref11(ca,data.frame(benchmark=k,environment=x$C$env,known_world_optimum=x$oracles[[k]]))))
  compare(sub$oracle,o,c("benchmark","environment"),"oracle")
  gg<-bnd(lapply(MODES,function(mode){z<-g[[mode]]
    tag_ref11(ca,data.frame(information=mode,worlds=W,nodes=sum(vapply(z$S,nrow,1L)),actions=sum(vapply(z$G,function(h)length(h$action),1L)),
      edges=sum(vapply(z$G,function(h)length(h$aidx),1L)),terminal=nrow(z$F),roots=nrow(z$root)))}))
  compare(sub$graphs,gg,"information","graphs")
  for(mode in MODES)for(menu in if(mode=="none")MENUS else c("full","full_no_exit")){
    z<-lapply(sub[setdiff(core,c("oracle","graphs"))],function(t)t[t$information==mode&t$menu==menu,,drop=FALSE])
    prefix<-cbind(ca,menu=menu,information=mode)
    oracle<-x$oracles[[if(menu=="full_no_exit")"full_no_exit"else"full"]]
    audit_pool11(g[[mode]],menu,oracle,z,D$mandate,prefix)
  }
}
if(Sys.getenv("M11_VERIFY_LIBRARY")!="1"){
  nodes<-0;certs<-0;policies<-0
  cat("II-M11: independent M10 slice/tag/world/kernel correspondence PASS\n")
  for(i in seq_len(nrow(D$cases))){
    x<-case_ref11(D$cases[i,]);audit_case11(x)
    nodes<-nodes+sum(x$sub$graphs$nodes);certs<-certs+nrow(x$sub$certificates);policies<-policies+length(unique(keys(x$sub$columns,c("menu","information","column"))))
    cat("verified",x$ca$scenario,x$ca$cash,"\n");flush.console()
  }
  compare(T$comparison,ref_comparison11(T$solutions),c("scenario","cash","objective","axis","from","to","fixed"),"comparison")
  compare(T$runway,ref_runway11(T$solutions),c("scenario","menu","information"),"runway")
  cat("II-M11 independent verification:",nrow(D$cases),"cases;",nodes,"history nodes;",certs,"global pricing certificates;",policies,"replayed deterministic policies; all seventeen tables checked\n")
}
