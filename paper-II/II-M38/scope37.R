# M37 report-only independent checks, numerical diagnostics and exact toy examples.
args<-commandArgs(TRUE);stopifnot(length(args)==3);root<-args[1];dest<-args[2];new<-args[3]
r<-function(m,n)read.csv(file.path(root,sprintf("II-M%02d",m),"expected",paste0(n,".csv")))
rd<-function(n)read.csv(file.path(dest,paste0(n,".csv")))
nr<-function(n)read.csv(file.path(new,paste0(n,".csv")))
put<-function(d,n)write.csv(d,file.path(dest,paste0("scope-",n,".csv")),row.names=FALSE)
ck<-function(x,n)if(!isTRUE(x))stop(n,call.=FALSE)
near<-function(a,b,t=1e-9)length(a)==length(b)&&all(is.finite(a)&is.finite(b)&abs(a-b)<=t)
# Existing full-support coordinate-target interval curves, not interpolated thresholds.
o<-r(27,"outcomes");p<-o[o$objective=="E"&o$lambda==6&o$support=="joint",];p<-p[order(p$panel,p$cash),]
panels<-c("prefix3","base4","hold5","rebound5","hold5_duration","rebound5_duration")
ck(nrow(p)==30&&all(table(p$panel)==5)&&all(p$lower<=p$upper)&&near(7*p$lower-p$stop_value,p$advantage_lower)&&near(7*p$upper-p$stop_value,p$advantage_upper),"M37_CURVE_SCOPE")
ck(all(vapply(panels,function(k)setequal(p$cash[p$panel==k],2:6),TRUE)),"M37_CURVE_CASH")
curve<-p[,c("panel","H","cash","rho","advantage_lower","advantage_upper")];put(curve,"participation-curves")
# Full scale and separate close-up; lower/upper are intervals, not confidence bands.
pdf(file.path(dest,"scope-participation.pdf"),width=7.1,height=3.35,pointsize=9,useDingbats=FALSE,timestamp=FALSE)
par(mfrow=c(1,2),mar=c(4.0,4.25,2,0.7),las=1,mgp=c(2.35,.65,0))
cols<-c("#216781","#557B36","#B45A29","#6E4A92","#B45A29","#6E4A92");pt<-c(16,17,15,18,0,2);lt<-c(1,1,1,1,2,2)
plot(NA,xlim=c(2,6),ylim=c(0,max(p$advantage_upper)*1.38),xlab="Initial cash tokens",ylab="Unscaled advantage over stop",main="All design panels",xaxt="n");axis(1,at=2:6);abline(h=0,col="#C0C7CA")
for(i in seq_along(panels)){z<-p[p$panel==panels[i],];lines(z$cash,pmax(0,z$advantage_lower),type="b",lty=lt[i],col=cols[i],pch=pt[i],lwd=1.5,cex=.65);segments(z$cash,pmax(0,z$advantage_lower),z$cash,z$advantage_upper,col=cols[i])}
legend("topleft",c("H3","H4","H5 hold","H5 rebound","Hold, duration","Rebound, duration"),col=cols,pch=pt,lty=lt,bty="n",cex=.68,ncol=2)
z<-p[p$panel=="hold5"&p$cash<6,];plot(z$cash,pmax(0,z$advantage_lower),type="b",pch=15,ylim=c(0,.00115),xlim=c(2,5),col=cols[3],lwd=1.5,xlab="Initial cash tokens",ylab="Unscaled advantage over stop",main="H5 hold: near-ties",xaxt="n",yaxt="n");axis(1,at=2:5);axis(2,at=c(0,.0005,.001),labels=c("0",".0005",".001"));abline(h=c(.0005,.001),lty=2,col="#737D82");segments(z$cash,pmax(0,z$advantage_lower),z$cash,z$advantage_upper,col=cols[3]);legend("topleft","Cash 6: 0.04022 (left panel)",bty="n",cex=.75)
dev.off()
# Counterexample to vertex reduction with joint robust utility, including mixtures.
# q mixes A (worlds (1,0),(0,1)) and B=(1/4,1/4) in both worlds.
# Value for any q is .25+q*(min(a,1-a)-.25), so max over q is at an endpoint.
a<-seq(0,1,by=.25);q<-seq(0,1,by=.25)
toy<-expand.grid(a=a,q=q);toy$w1<-toy$a*(toy$q+(1-toy$q)/4)+(1-toy$a)*(1-toy$q)/4;toy$w2<-toy$a*(1-toy$q)/4+(1-toy$a)*(toy$q+(1-toy$q)/4)
toy$joint<-pmin(toy$w1,toy$w2);toy$formula<-1/4+toy$q*(pmin(toy$a,1-toy$a)-1/4);ck(near(toy$joint,toy$formula,0),"M37_JOINT_ALGEBRA")
v<-pmax(1/4,pmin(a,1-a));z<-data.frame(a=a,joint_ideal=v,candidate_B=1/4,regret=v-1/4);ck(z$regret[1]==0&&z$regret[5]==0&&z$regret[3]==1/4,"M37_JOINT_VERTEX_FAIL");put(toy,"joint-payoffs");put(z,"joint-vertex-example")
# One-step action-rectangular, deterministic kernels, distinct attribute outcomes.
# Explicit worst regret as a function of q: max(q,1-q), where preferences span [0,1].
rect<-expand.grid(a=a,q=q);rect$ideal<-pmax(rect$a,1-rect$a);rect$score<-rect$q*rect$a+(1-rect$q)*(1-rect$a);rect$regret<-rect$ideal-rect$score
rr<-aggregate(regret~q,rect,max);ck(near(rr$regret,pmax(rr$q,1-rr$q),0)&&rr$regret[1]==1&&rr$regret[5]==1&&rr$regret[3]==.5,"M37_RECT_REGRET_EXAMPLE");put(rr,"rectangular-regret-example")
# Numeric decision margins in normalized score units. No economic materiality inference.
b<-rd("astra-corruption-classification");ck(nrow(b)==72&&all(b$lower<=b$upper),"M37_HALF_INTERVALS")
d<-rd("deterministic-reference");ck(nrow(d)==72&&sum(d$lower[d$preference_id=="p01"]>1e-6)==31&&sum(d$lower[d$preference_id=="p02"]>1e-6)==25,"M37_DET_REF_COUNTS")
r29<-r(29,"outcomes");r28<-r(28,"outcomes");ix<-match(paste(r29$context_id,r29$preference_id),paste(r28$context_id,r28$preference_id));ck(nrow(r29)==72&&!anyNA(ix)&&near(r29$mixed_upper,r28$upper[ix])&&near(r29$randomization_cost_lower,pmax(0,r29$det_lower-r29$mixed_upper)),"M37_DET_COST_CORRESPONDENCE")
# Common ideal: det lower minus mixed upper. Verify against original exported lower cost.
cut<-c(1e-6,1e-5,1e-4,.001);margins<-do.call(rbind,lapply(cut,function(m)do.call(rbind,lapply(c(0,.001),function(cost){z<-b[b$cost==cost,];data.frame(margin=m,cost=cost,positive=sum(z$lower>m),no_above=sum(z$upper<=m),open=sum(z$lower<=m&z$upper>m))}))))
ck(all(rowSums(margins[,3:5])==36)&&identical(as.numeric(margins[1,3:5]),c(9,24,3)),"M37_HALF_COUNTS");put(margins,"margin-sensitivity")
sep<-do.call(rbind,lapply(cut,function(m)data.frame(margin=m,positive=sum(r29$randomization_cost_lower>m),no_above=sum(r29$randomization_cost_upper<=m),open=sum(r29$randomization_cost_lower<=m&r29$randomization_cost_upper>m))))
ck(sep$positive[1]==72&&all(rowSums(sep[,2:4])==72),"M37_DET_MARGIN_COUNTS");put(sep,"det-cost-margin-sensitivity")
# New retention-aware fixed-policy replay receipts. Stronger than prior entry + deadline:
# final period must be a continued job, not a fresh hire.
k<-nr("retention-witnesses");w<-nr("retention-regimes");ck(nrow(k)==2&&nrow(w)==16&&all(w$worlds==307188)&&all(k$worlds==2457504)&&all(w$mass_error<1e-10)&&all(w$K>=0&w$K<=w$E)&&k$K[1]==0&&k$K[2]>0,"M37_RETENTION_SCOPE")
for(i in seq_len(nrow(k))){z<-w[w$query_id==k$query_id[i],];orig<-o[o$query_id==k$query_id[i],];ck(nrow(z)==8&&!anyDuplicated(z$regime)&&nrow(orig)==1&&near(k$K[i],min(z$K))&&near(unlist(k[i,c("E","J","C","T","U")]),unlist(orig[c("E","J","C","T","U")]))&&k$D[i]==0&&max(z$D)==0,"M37_RETENTION_CORRESPONDENCE")}
# Check the graph audits and full support envelope for every completed ledger panel.
rows<-list();for(h in c("H3","H5 hold")){
 folder<-if(h=="H3")new else file.path(new,"hold");if(!file.exists(file.path(folder,"ledger-results.csv")))stop("M37_LEDGER_MISSING",call.=FALSE)
 z<-read.csv(file.path(folder,"ledger-results.csv"));a<-read.csv(file.path(folder,"ledger-graph-audit.csv"));g<-read.csv(file.path(folder,"ledger-design.csv"));rr<-read.csv(file.path(folder,"ledger-rounds.csv"));H<-if(h=="H3")3 else 5
 ck(nrow(z)==2&&nrow(a)==2*H*3&&all(z$worlds==2457504)&&all(z$gap<=2e-7)&&all(z$lower<=z$upper)&&near(z$adv_lower,7*z$lower-z$stop)&&near(z$adv_upper,7*z$upper-z$stop),"M37_LEDGER_INTERVAL")
 expected<-if(H==3)"d02:o01"else"d14:o01";orig<-o[o$query_id==expected,];ck(near(z$lower[1],orig$lower,2e-7)&&near(z$upper[1],orig$upper,2e-7)&&all(z$D<=.1+1e-8),"M37_LEDGER_BASE")
 for(i in seq_len(nrow(g))){ca<-g[i,];aa<-a[a$case==ca$case,];ck(nrow(aa)==3*H&&!anyDuplicated(aa[c("t","action")])&&setequal(aa$action,c("wait","basic","bridge")),"M37_LEDGER_ACTIONS")
  ck(all(aa$gate==c(wait=ca$wait,basic=ca$basic,bridge=ca$bridge_gate)[aa$action]*ca$scale)&&all(aa$delta==c(wait=-ca$wait,basic=-ca$basic,bridge=ca$bridge)[aa$action]*ca$scale)&&all(aa$branches==aa$eligible*ifelse(aa$action=="basic",3,1)),"M37_LEDGER_DELTAS")
  ck(if(i==1)sum(aa$half_token_nodes)==0 else sum(aa$half_token_nodes)>0,"M37_LEDGER_FRACTIONAL")
  e<-read.csv(file.path(folder,paste0(ca$case,"-extrema.csv")));ck(nrow(e)==72&&!anyDuplicated(e[c("regime","metric")])&&max(e$mass_error)<1e-10&&near(z$E[i],min(e$value[e$metric=="E"]))&&near(z$U[i],min(e$value[e$metric=="U"]))&&near(z$D[i],max(e$value[e$metric=="D"]))&&near(z$lower[i],(6*z$E[i]+z$U[i])/7),"M37_LEDGER_REPLAY")
 }
 rows[[h]]<-data.frame(panel=h,case=z$case,score=z$lower,adv_lower=z$adv_lower,adv_upper=z$adv_upper,distress=z$D,half_token_branches=sapply(z$case,function(n)sum(a$half_token_nodes[a$case==n])))
}
ll<-do.call(rbind,rows);put(ll,"ledger-comparison")
# Transparent derived display tables.
fmt<-function(x,d=6)formatC(x,digits=d,format="f")
tab<-function(n,h,r,align){line<-function(x)paste0(paste(x,collapse=" & ")," \\\\");writeLines(c(paste0("\\begin{tabular}{",align,"}"),"\\toprule",line(h),"\\midrule",apply(r,1,line),"\\bottomrule","\\end{tabular}"),file.path(dest,paste0("scope-",n,".tex")))}
tab("ledger",c("Panel","Ledger","Lower score","Advantage","Half-token branches"),cbind(ll$panel,ifelse(ll$case=="rescaled","Rescaled base","Half-token changes"),fmt(ll$score),fmt(ll$adv_lower),ll$half_token_branches),"llrrr")
free<-margins[margins$cost==0,];tab("half-margins",c("Normalized margin","Positive","No gain above margin","Open"),cbind(sprintf("%.6f",free$margin),free[,3:5]),"lrrr")
# Opening and like-for-like rectangular display; preserve historic tables in generated.
tab("opening",c("Outcome","Deadline target","Ever-entry target"),rbind(c("Period 1","Bridge","Basic application"),c("Period 2","Build evidence","Work or reapply"),c("Period 3","First application","Work, reapply or stop"),c("Deadline employment (\\%)",fmt(100*k$E[1],2),fmt(100*k$E[2],2)),c("Ever-entry (\\%)",fmt(100*k$J[1],2),fmt(100*k$J[2],2)),c("Occupancy (\\%)",fmt(100*k$C[1],2),fmt(100*k$C[2],2)),c("Final retention diagnostic (\\%)",fmt(100*k$K[1],2),fmt(100*k$K[2],2)),c("Discounted utility",fmt(k$U[1],4),fmt(k$U[2],4))),"lll")
p35<-read.csv(file.path(dirname(new),"new-results","rectangular-comparison.csv"));ck(nrow(p35)==1&&p35$cap==0&&p35$rectangular<p35$persistent_lower,"M37_RECT_COMPARE")
tab("rectangular",c("Joint-scalar ambiguity structure","Score"),rbind(c("Persistent fixed worlds",fmt(p35$persistent_lower)),c("Action-rectangular",fmt(p35$rectangular))),"lr")
print(k);print(ll);print(margins);print(sep);cat("PASS M37: full participation curves, exact joint vertex failure and rectangular regret examples, deterministic-reference counts, gain thresholds, ledger and retention replay correspondence.\n")
