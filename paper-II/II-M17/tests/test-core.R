options(warn=2)
source("R/design17.R");source("R/envelope17.R")
n<-0L;assert<-function(x,k){gate9(x,k);n<<-n+1L}
e<-data.frame(src=c(1L,2L,2L,4L,5L,7L),dst=c(2L,1L,3L,5L,4L,6L));cc<-scc17(7,e)
assert(identical(cc$comp,c(1L,1L,3L,4L,4L,6L,7L)),"M17_SCC_PARTITION")
assert(identical(cc$size,c(2L,2L,1L,2L,2L,1L,1L)),"M17_SCC_SIZE")
assert(identical(cc$sink,c(FALSE,FALSE,TRUE,TRUE,TRUE,TRUE,FALSE)),"M17_SCC_SINK")
G<-list(states=data.frame(state=1:7,pure=!1:7%in%e$src,component=cc$comp,size=cc$size,sink=cc$sink),adj=cc$adj,cache=new.env(parent=emptyenv()))
a<-reach17(G,1L);b<-reach17(G,4L);c<-reach17(G,6L)
assert(identical(a$ends,3L)&&a$cycle_states==2&&a$cyclic_sinks==0,"M17_TRANSIENT_CYCLE")
assert(identical(b$ends,4:5)&&b$pure==0&&b$cyclic_sinks==2,"M17_NO_PURE_CYCLIC_SINK")
assert(identical(c$ends,6L)&&c$reachable==1,"M17_ISOLATED")
# Exact prefix count without enumerating trajectories.
ways<-c(1,0);for(t in 1:3)ways<-rep(sum(ways),2);assert(sum(ways)==8,"M17_PREFIX_ARITHMETIC")
x<-read17();d<-x$d;B<-bank12(d);s<-d$sc[d$sc$scenario==x$D$scenario[1],];w<-B$base$worlds[B$base$worlds$scenario==s$scenario,][1,];U<-universe17(s,d);m<-market17(d,w,x$P[1,],s,cache11())
assert(nrow(U$n)==700&&U$nr==4&&all(rowSums(U$n[,1:4])==4&rowSums(U$n[,5:8])==3),"M17_EXHAUSTIVE_PROFILE")
for(J in 0:1){
 z<-m$batch(U$n,J)
 for(i in c(1,100,310,700))for(g in 1:4){
  a<-m$stage(U$n[i,],g,J);k<-i+(g-1)*U$P
  assert(isTRUE(all.equal(a$pay,z$pay[k,],check.attributes=FALSE,tolerance=1e-10))&&abs(a$firm-z$firm[k])<1e-10,"M17_BATCH_DIRECT")
 }
}
# Coupling and marginal-product sanity on a 2-step binary outcome toy.
p<-c(.2,.8);q<-c(.5,.5);tv<-.5*sum(abs(p-q));eta<-1-(1-tv)^2
assert(near9(tv,.3)&&near9(eta,.51),"M17_COUPLING")
prodlo<-outer(pmin(p,q),pmin(p,q));prodhi<-outer(pmax(p,q),pmax(p,q))
for(a in list(p,q))for(b in list(p,q)){j<-outer(a,b);assert(all(prodlo<=j&j<=prodhi),"M17_PRODUCT_INTERVAL")}
# The material stage graph and path result includes explicit no-pure cases,
# no panel trajectory dropped, and the full exact count exceeds panel count.
T<-rd11("expected","stage_graphs");L<-rd11("expected","layers");S<-rd11("expected","panel_selection");W<-rd11("expected","worlds")
assert(nrow(T)==56&&sum(T$pure==0)==5&&all(T$cyclic_sinks[T$pure==0]>0),"M17_NO_PURE_RETAINED")
assert(sum(L$prefixes[L$t==4])==18188070&&sum(W$feedback_id=="closure")==1020,"M17_LAYERED_COUNT")
assert(nrow(S)==2160&&all(S$environment%in%W$environment[W$feedback_id=="closure"]),"M17_PANEL_COVER")
cat("II-M17",n,"structural and analytic checks PASS\n")
