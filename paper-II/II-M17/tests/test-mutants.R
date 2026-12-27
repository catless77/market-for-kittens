options(warn=2)
source("tests/reference17.R")
dir<-"expected";killed<-0L
kill<-function(label,fn){
 msg<-tryCatch({fn();NULL},error=function(e)conditionMessage(e));check(!is.null(msg),paste("M17_SURVIVED",label));cat("KILLED",label,":",msg,"\n");killed<<-killed+1L
}
X<-ref_design17();d<-read_ref11("baseline/m11/config");B<-ref_bank12(d);P<-X$P
sc<-"high_heavy_J2_B26";gid<-paste(sc,"equal_intake",0,1,1,sep=":");ss<-d$sc[d$sc$scenario==sc,]
w<-B$base$worlds[B$base$worlds$scenario==sc&B$base$worlds$environment=="w005",];p<-P[P$parameter_id=="p04",];U<-ref_universe17(ss,d);m<-ref_market17(d,w,p,ss,ref_bpool(3))
V<-readt(dir,"stage_states");E<-readt(dir,"stage_edges");V<-V[V$graph_id==gid,];E<-E[E$graph_id==gid,]
G<-ref_graph17(d,U,m,1,V,E);check(!any(V$pure)&&sum(V$sink)==113,"M17_MUTANT_NO_PURE_FIXTURE")
z<-E;z$gain[1]<-z$gain[1]+.01;kill("forged deviation gain",function()ref_graph17(d,U,m,1,V,z))
kill("missing best-response edge",function()ref_graph17(d,U,m,1,V,E[-1,]))
z<-E;z$dst[1]<-z$src[1];kill("invented loop",function()ref_graph17(d,U,m,1,V,z))
z<-V;z$firm_residual[1]<-z$firm_residual[1]+.01;kill("forged employer residual",function()ref_graph17(d,U,m,1,z,E))
z<-V;z$pure[1]<-TRUE;kill("fake pure equilibrium",function()ref_graph17(d,U,m,1,z,E))
z<-V;z$sink[1]<-!z$sink[1];kill("false sink designation",function()audit_scc17(z,E))
ix<-which(V$sink)[1];z<-V;z$size[ix]<-z$size[ix]+1;kill("incorrect SCC size",function()audit_scc17(z,E))
# Internally consistent but false decomposition into singleton components;
# condensation graph contains cycles. Conversely fake all-state SCC fails
# independent strong-connectivity check.
z<-V;z$component<-z$state;z$size<-1L;z$sink<-!z$state%in%E$src
kill("split cyclic SCC",function()audit_scc17(z,E))
z<-V;z$component<-1L;z$size<-nrow(z);z$sink<-TRUE
kill("merge disconnected SCC",function()audit_scc17(z,E))
# Independent exact layered count and correspondence from the source start.
LC<-readt(dir,"layers");R<-readt(dir,"reach");RS<-readt(dir,"reach_states");PS<-readt(dir,"panel_selection")
base<-"p04:w005";path<-"early";l<-LC[LC$scenario==sc&LC$base_environment==base&LC$path_id==path,];r<-R[R$scenario==sc&R$base_environment==base&R$path_id==path&R$activated,];rs<-RS[RS$graph_id==gid,]
check(nrow(l)==4&&l$prefixes[4]==113^3,"M17_MUTANT_LAYER_FIXTURE")
initial<-r$start[r$t==2];v<-G$states
auditLayer<-function(l,r,rs){
 prev<-data.frame(state=initial,ways=1)
 for(t in 2:4){
  ex<-list()
  for(i in seq_len(nrow(prev))){
   st<-prev$state[i];ix<-ref_bfs17(G$adj,st);ends<-ix[v$sink[ix]];q<-rs$end[rs$start==st]
   check(setequal(ends,q)&&length(q)==length(ends),"M17_MUTANT_REACH_ENDPOINTS")
   x<-r[r$t==t&r$start==st,];check(nrow(x)==1&&x$prefix_count==prev$ways[i]&&x$endpoints==length(ends)&&x$pure_reachable==sum(v$pure[ix]),"M17_MUTANT_REACH_COUNTS")
   ex[[i]]<-data.frame(state=ends,ways=prev$ways[i])
  }
  prev<-aggregate(ways~state,bnd(ex),sum);x<-l[l$t==t,];check(nrow(x)==1&&x$states==nrow(prev)&&x$prefixes==sum(prev$ways),"M17_MUTANT_LAYER_COUNT")
 }
}
auditLayer(l,r,rs)
z<-l;z$prefixes[4]<-z$prefixes[4]-1;kill("omit full trajectory",function()auditLayer(z,r,rs))
z<-r;z$prefix_count[1]<-2;kill("forge prefix count",function()auditLayer(l,z,rs))
j<-which(rs$start==initial)[1];kill("omit cyclic endpoint",function()auditLayer(l,r,rs[-j,]))
z<-rs;z$end[j]<-which(!v$sink)[1];kill("inject non-sink endpoint",function()auditLayer(l,r,z))
# Selected endpoint kernel checked via independent forward-prefix queue.
M<-readt(dir,"marginal");k<-M[M$scenario==sc&M$base_environment==base&M$path_id==path&M$t==2,][1,];state<-G$states[k$state,];a<-match(paste(k$skill,k$action,sep="_"),C);n<-as.numeric(state[C]);n[a]<-n[a]+1;u<-match(C[a],A);ans<-m(n,match(state$regime,d$regimes$regime),1)$y
kernelCheck<-function(k)check(near_ref(c(k$hire,k$flag,k$reject),c(ans$H[u]/n[a],ans$F[u]/n[a],1-(ans$H[u]+ans$F[u])/n[a]),1e-10),"M17_MUTANT_KERNEL")
kernelCheck(k);z<-k;z$hire<-z$hire+.001;z$reject<-z$reject-.001;kill("mass-preserving false marginal kernel",function()kernelCheck(z))
# Independent certificate mutant tests on inherited small context.
ca<-X$D[1,];A0<-list(worlds=readt(dir,"worlds"),kernels=readt(dir,"kernels"),demand=readt(dir,"demand"));g<-ref_graph15(d,ref_subset16(A0,F17_REF),ca,PATHS15_REF,"hidden")
nms<-c("solutions","certificates","dual","support","path_metrics","first_actions","columns","rules")
sub<-setNames(lapply(nms,function(n){a<-readt(dir,n);a[a$context_id==ca$context_id&a$group=="joint",]}),nms)
o<-readt(dir,"oracle");o<-o[o$context_id==ca$context_id,];oracle<-o$known_world_optimum[match(g$env,o$environment)]
audit<-function(x)ref_audit_pool15(g,"flex",oracle,x);audit(sub)
mut<-function(n,col,idx,val,label){z<-sub;z[[n]][[col]][idx]<-val;kill(label,function()audit(z))}
mut("support","lambda",1,sub$support$lambda[1]+.01,"nonunit mixture")
mut("dual","rhs",1,sub$dual$rhs[1]+.01,"wrong dual rhs")
mut("certificates","price",1,sub$certificates$price[1]+.01,"false global price")
mut("columns","E",1,sub$columns$E[1]+.01,"false policy employment")
mut("rules","action",1,"inaccurate","inadmissible focal action")
cat("II-M17",killed,"semantic mutation kills PASS\n")
