options(warn=2)
source("R/design.R");source("R/tree.R");source("R/solve.R")
n<-0L
test<-function(x,msg){stopifnot(isTRUE(x));n<<-n+1L;invisible(TRUE)}
d<-read11();B<-bank11(d)
test(nrow(d$cases)==51,"cases");test(nrow(B$slices)==108,"slice count")
test(sum(B$slices$status=="ADMITTED_PURE")==95,"admitted")
test(sum(B$slices$status=="NO_PURE_EXCLUDED")==13,"explicit exclusions")
test(nrow(B$origins)==244&&nrow(B$worlds)==88&&nrow(B$kernels)==352,"tag bank")
test(all(rowSums(B$kernels[c("hire","flag","reject")])>1-1e-10),"kernel mass")
test(all(abs(rowSums(B$kernels[c("hire","flag","reject")])-1)<1e-10),"unit mass")
test(all(B$kernels$hire+B$kernels$flag<=B$kernels$screen+1e-10),"screen cap")
test(all(B$kernels$action%in%c("basic","evidence")),"truthful focal")
test(all(rowSums(B$worlds[paste0("r_",C11)])==7),"fixed rivals")
test(sum(B$worlds$source_count)==244,"dedup preserves provenance")
test(!anyDuplicated(key9(B$kernels,c("scenario","environment","skill","action"))),"kernel keys")
# One-vacancy, one-evaluation two-person race: first selected proportional
# to weight, hire probability equals first-selection probability times pass.
q<-queue9(c(2,1,1,1,1,1),c(.5,.8,.5,.5,.5,.5))$eval
z<-q(c(1,1,0,0,0,0),1,1)
test(near9(z[1:2],c(2/3,1/3))&&near9(z[7:8],c(1/3,.8/3)),"analytic queue")
for(sc in d$sc$scenario){
  g<-make_graph11(d,B,sc,4,"none")
  p<-make_graph11(d,B,sc,4,"probe_relative");f<-make_graph11(d,B,sc,4,"free_relative")
  test(length(unique(g$signal))==1,"level negative control")
  test(length(unique(p$signal))==2,"relative informative")
  test(near9(colSums(f$M[[1]]),rep(1,g$W)),"signal root mass")
  test(!("evidence"%in%g$G[[1]]$a$action),"evidence prerequisite")
  test("train"%in%g$G[[1]]$a$action&&!"probe"%in%g$G[[1]]$a$action,"menu")
  test("probe"%in%p$G[[1]]$a$action,"probe admission")
  test(all(!mask11("stop","full_no_exit")),"outside disabled")
  for(t in seq_len(d$dyn$H)){
    a<-g$G[[t]];N<-g$N[[t]];C<-g$N[[t+1]]
    test(all(N$ready[a$a$node[a$a$action=="evidence"]]==1),"ready")
    test(all(N$skill[a$a$node[a$a$action=="train"]]=="L"),"train L")
    test(all(C$cash>=0),"cash")
    success<-a$e$target[a$e$label=="success"];test(all(C$skill[success]=="H"),"train transition")
    grant<-a$e$target[a$e$label=="grant"];test(all(C$cash[grant]==d$dyn$recovery_grant&C$ever[grant]==1&C$used[grant]==1),"recovery")
  }
  for(menu in MENUS11)for(w in list(rep(1,g$W*length(MET11)),rep(c(-.1,.2),length.out=g$W*length(MET11)))){
    r<-price11(g,w,menu);v<-eval11(g,r$choice,menu)
    test(abs(sum(w*v$v)-r$value)<1e-8,"price replay")
    test(!anyDuplicated(names(v$rules))&&"node_cash"%in%names(v$rules),"distinct state cash")
    test(all(abs(rowSums(v$first)-1)<1e-9),"first action mass")
    if(menu=="full_no_exit")test(all(matrix11(v$v,g)[,"O"]==0),"no exit")
  }
}
g<-make_graph11(d,B,"high_heavy_J2_B26",0,"none")
i<-which(g$N[[3]]$path=="root/default:distress/recover:grant")
test(length(i)==1&&g$N[[3]]$cash[i]==2&&g$N[[3]]$ever[i]==1,"noninitial state cash regression")
cat("II-M11 core:",n,"assertions PASS\n")
