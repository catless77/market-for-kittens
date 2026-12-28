options(warn=2)
args<-commandArgs(TRUE); root<-if(length(args))args[1] else "evidence"; dest<-if(length(args)>1)args[2] else "generated"
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
r<-function(m,n)read.csv(file.path(root,sprintf("II-M%02d",m),"expected",paste0(n,".csv")),stringsAsFactors=FALSE)
check<-function(ok,label){if(!isTRUE(ok))stop(label,call.=FALSE)}
near<-function(a,b,t=1e-10)length(a)==length(b)&&all(is.finite(a)&is.finite(b)&abs(a-b)<=t)
unique_key<-function(z,k)check(!anyDuplicated(z[k]),paste("KEY",paste(k,collapse=":")))
one<-function(z) {check(nrow(z)==1,"SINGLE_ROW");z}
fmt<-function(x,d=4)ifelse(is.na(x),"--",formatC(x,format="f",digits=d))
int<-function(x)ifelse(is.na(x),"--",as.character(x))
tab<-function(name,head,rows,align=NULL,group=NULL){
 if(is.null(dim(rows)))rows<-matrix(rows,nrow=1)
 if(is.null(align))align<-paste0("l",paste(rep("r",length(head)-1),collapse=""))
 line<-function(x)paste0(paste(x,collapse=" & ")," \\\\")
 writeLines(c(paste0("\\begin{tabular}{",align,"}"),"\\toprule",group,line(head),"\\midrule",apply(rows,1,line),"\\bottomrule","\\end{tabular}"),file.path(dest,paste0(name,".tex")))
}
s<-r(1,"funnel");unique_key(s,c("world","strategy"))
check(nrow(s)==6&&near(s$sustained,s$opportunity*(1-s$rejection_cond)*s$retention_cond),"FUNNEL")
s<-s[order(s$world,match(s$strategy,c("P","V","F"))),]
tab("funnel",c("World","Package","Opportunity","Reject","Retention","Sustained"),cbind(s$world,s$strategy,fmt(100*s$opportunity,2),fmt(100*s$rejection_cond,2),fmt(100*s$retention_cond,2),fmt(100*s$sustained,4)),"llrrrr")
q<-r(1,"decision_summary");check(identical(q$strategy[q$objective=="sustain_only"&q$maximin],"V")&&identical(q$strategy[q$objective=="sustain_only"&q$minimax_regret],"F"),"STATIC_RANKS")
check(identical(q$strategy[q$objective=="constructed_net"&q$maximin],"V")&&identical(q$strategy[q$objective=="constructed_net"&q$minimax_regret],"V"),"STATIC_UTILITY_RANKS")
s<-r(10,"samples");s<-s[s$scope=="all",];unique_key(s,c("scenario","world","lambda","cost"))
e<-aggregate(cbind(truthful_only,coexist,inaccurate_only,no_pure)~cost,s,sum)
check(nrow(s)==1680&&all(rowSums(e[-1])==420)&&identical(as.numeric(e$truthful_only),c(420,362,35,20)),"EQUILIBRIUM_COUNTS")
tab("equilibria",c("Cost","Truthful only","Coexist","Inaccurate only","No pure"),cbind(fmt(e$cost,2),e[-1]))
f<-r(10,"frontiers");check(nrow(f)==12&&near(min(f$prefix_end),.088498011,1e-8)&&!any(f$prefix_end_included),"EQUILIBRIUM_FRONTIER")
s<-r(22,"endpoints");s<-s[s$axis=="base"&s$path_set=="full",];unique_key(s,c("J","cash"));check(nrow(s)==9,"STRUCTURAL_SCOPE")
rr<-do.call(rbind,lapply(c("J1","J2","J3"),function(j){q<-s[s$J==j,];q<-q[order(q$cash),];c(paste(ifelse(j=="J1","1 vacancy",paste0(substring(j,2)," vacancies"))),fmt(q$max_E_lower*100,2))}))
tab("market",c("Market design","Cash 2","Cash 4","Cash 6"),rr)
s<-r(25,"liquidity_summary");unique_key(s,c("cash","support"));check(nrow(s)==10&&all(s$flex_E_lower<=s$flex_E_upper),"LIQUIDITY_SCOPE")
n<-s[s$support=="nominal",];n<-n[order(n$cash),];j<-s[s$support=="joint",];j<-j[order(j$cash),];check(identical(n$cash,j$cash),"LIQUIDITY_MATCH")
tab("liquidity",c("Cash","Nominal E","Joint E","Nominal threshold","Joint threshold"),cbind(n$cash,fmt(n$flex_E_lower*100,2),fmt(j$flex_E_lower*100,2),paste0(fmt(floor(100*n$threshold_lower)/100,2),"--",fmt(ceiling(100*n$threshold_upper)/100,2)),paste0(fmt(floor(100*j$threshold_lower)/100,2),"--",fmt(ceiling(100*j$threshold_upper)/100,2))))
# Check smaller source intervals independently against stored endpoints.
y<-r(25,"best_pure");x<-one(y[y$cash==3&y$support=="nominal"&y$lambda==3,])
check(x$eligible=="stop"&&x$mixing_gap_lower>1e-6&&near(x$mixing_gap_lower,x$flex_lower-x$pure_upper),"MIXING_COUNTEREXAMPLE")
z<-r(25,"feasibility");z<-z[z$class=="train",];check(nrow(z)==10&&all(z$lower[z$cash==2]==1)&all(z$upper[z$cash>2]==0),"TRAIN_FEASIBILITY")
t<-r(23,"transfer");t<-t[t$cash==2&t$policy=="nominal"&is.infinite(t$lambda),];check(nrow(t)==8&&max(t$D)>.1&&near(max(t$D),.104955,1e-6),"TRANSFER_CAP")
pdf(file.path(dest,"liquidity.pdf"),width=6.7,height=3.1,pointsize=10,useDingbats=FALSE,timestamp=FALSE)
par(mar=c(3.9,4.2,1.1,.4),las=1,mgp=c(2.4,.7,0))
plot(n$cash,n$flex_E_lower*100,type="b",pch=19,lwd=2,col="#216781",ylim=c(0,23),xlab="Initial cash tokens",ylab="Maximum terminal guarantee (%)",xaxt="n");axis(1,at=2:6);abline(h=seq(0,20,5),col="#D9E1E5");lines(j$cash,j$flex_E_lower*100,type="b",lwd=2,pch=17,col="#B45A29");legend("topleft",c("Nominal support","Hidden joint support"),col=c("#216781","#B45A29"),pch=c(19,17),lty=1,bty="n",cex=.85);dev.off()
s<-r(26,"liquidity_cutoffs");x<-s[s$support=="joint"&s$lambda==6&s$panel%in%c("prefix3","base4","hold5","rebound5"),];x<-x[match(c("prefix3","base4","hold5","rebound5"),x$panel),]
check(identical(as.numeric(x$first_certified_material),c(2,4,6,2)),"HORIZON_CUTOFF")
rec<-r(26,"recovery_comparison");check(nrow(rec)==24&&max(rec$gain_upper)<1e-6&&all(rec$enabled_witness_D==0),"RECOVERY")
s<-r(27,"design");check(nrow(s)==36&&!anyDuplicated(s$context_id)&&sum(s$support=="joint")==30&&sum(s$support=="nominal")==6&&all(s$cap==.1),"CONTEXT_SCOPE")
d<-r(27,"career_maxima");q<-d[d$support=="joint"&d$cash==6&d$H==5,];q<-q[match(c("hold5","hold5_duration","rebound5","rebound5_duration"),q$panel),]
tab("duration",c("Continuation","Factor","E","J","C","T"),cbind(c("Hold","Hold","Rebound","Rebound"),fmt(q$rho,2),fmt(100*q$E_lower,2),fmt(100*q$J_lower,2),fmt(100*q$C_lower,2),fmt(100*q$T_lower,2)))
s<-r(27,"contrasts");s<-s[grepl("^duration",s$contrast),];check(nrow(s)==108&&sum(s$status=="NEGATIVE")==94&&sum(s$status=="POSITIVE")==0&&sum(is.infinite(s$lambda)&s$status=="NEGATIVE")==48,"DURATION_CONTRAST")
x<-r(27,"liquidity_cutoffs");x<-x[x$support=="joint"&x$lambda==6,]
panels<-c("prefix3","base4","hold5","rebound5","hold5_duration","rebound5_duration")
rows<-do.call(rbind,lapply(seq_along(panels),function(i){z<-x[x$panel==panels[i],];z<-z[match(c("E","J","C","T","balanced"),z$objective),];c(c("H3","H4","H5 hold","H5 rebound","Hold + duration","Rebound + duration")[i],int(z$first_certified_material))}))
check(identical(as.character(rows[,2]),c("2","4","6","2","--","2")),"OBJECTIVE_CUTOFF")
tab("cutoff",c("Panel","E","J","C","T","Balanced"),rows)
z<-r(27,"outcomes");check(nrow(z)==324&&max(z$upper-z$lower)<2e-7,"M27_BOUNDS")
x<-z[z$panel=="prefix3"&z$cash==3&z$support=="joint"&z$lambda==6,];x<-x[match(c("E","J","C","T","balanced"),x$objective),]
check(nrow(x)==5&&all(is.finite(x$E)),"OBJECTIVE_EXAMPLE")
tab("objectives",c("Target","E","J","C","T","Initial action"),cbind(x$objective,fmt(100*x$E,2),fmt(100*x$J,2),fmt(100*x$C,2),fmt(100*x$T,2),sub("=.*","",x$witness_root)),"lrrrrl")
a<-r(28,"outcomes");unique_key(a,c("context_id","preference_id"));check(nrow(a)==72&&max(a$upper-a$lower)<2e-7&&min(a$finite_gain_lower)>1e-6&&all(a$D==0),"M28_BOUNDS")
b<-r(29,"outcomes");unique_key(b,c("context_id","preference_id"));check(nrow(b)==72&&all(b$det_lower<=b$det_upper+1e-9)&&min(b$randomization_cost_lower)>1e-6&&near(b$randomization_cost_lower,pmax(0,b$det_lower-b$mixed_upper)),"M29_COST")
rr<-do.call(rbind,lapply(c("p01","p02"),function(p){z<-a[a$preference_id==p,];y<-b[b$preference_id==p,];c(if(p=="p01")"P1"else"P2",fmt(median(z$upper),6),fmt(median(z$finite_gain_lower),6),sum(y$status=="CLOSED_NUMERIC"),sum(y$status!="CLOSED_NUMERIC"),paste0("[",fmt(median(y$randomization_cost_lower),6),", ",fmt(median(y$randomization_cost_upper),6),"]"))}))
tab("regret",c("Set","Median regret","Median gain","Closed","Open","Median pure cost"),rr,"lrrrrr")
check(sum(b$status=="CLOSED_NUMERIC")==35&&sum(b$finite_gain_lower>1e-6)==61,"M29_SUMMARY")
q<-r(30,"questions");check(nrow(q)==180,"QUESTION_SCOPE");unique_key(q,c("context_id","preference_id","question_id"))
rr<-aggregate(cbind(pos=as.integer(q$gain_lower>1e-6),none=as.integer(q$gain_upper<=1e-6))~preference_id+question_id,q,sum);rr<-rr[order(rr$preference_id,rr$question_id),]
check(identical(as.numeric(rr$pos),c(14,4,9,7,36)),"M30_COUNTS")
tab("questions",c("Set","Question","Positive","None above margin"),cbind(ifelse(rr$preference_id=="p01","P1","P2"),rr$question_id,rr$pos,rr$none),"llrr")
# Independently verify gain endpoints for every raw context/cost row,
# then classify. Differences are opposing endpoints, clipped at zero
# by menu nesting, not subtraction between matching endpoint sides.
ag<-function(z,m,keys,n){
 check(nrow(z)==n,paste0("GAIN_SCOPE_",m));unique_key(z,keys)
 for(k in c("root","one","static","adaptive"))check(all(z[[paste0(k,"_lower")]]<=z[[paste0(k,"_upper")]]+2e-7),paste0("INTERVAL_",m))
 for(k in c("net","second","adaptive")){
  base<-c(net="root",second="one",adaptive="static")[[k]]
  lo<-pmax(0,z[[paste0(base,"_lower")]]-z$adaptive_upper);hi<-pmax(0,z[[paste0(base,"_upper")]]-z$adaptive_lower)
  check(near(lo,z[[paste0(k,"_gain_lower")]])&&near(hi,z[[paste0(k,"_gain_upper")]]),paste0("GAIN_FORMULA_",m,"_",k))
 }
 z
}
g31<-ag(r(31,"gains"),31,c("context_id","preference_id","cost_id"),936)
g32<-ag(r(32,"gains"),32,c("context_id","preference_id","error_id","profile_id","cost_id"),19656)
g33<-ag(r(33,"gains"),33,c("context_id","preference_id","family","noise_id","profile_id","cost_id"),15408)
classify<-function(z,k="net"){c(pos=sum(z[[paste0(k,"_gain_lower")]]>1e-6),none=sum(z[[paste0(k,"_gain_upper")]]<=1e-6),open=sum(z[[paste0(k,"_gain_lower")]]<=1e-6&z[[paste0(k,"_gain_upper")]]>1e-6))}
# Check M31 -> M32 -> M33 exact/noise-zero correspondence for all shared rows.
key<-function(z,fields)do.call(paste,c(z[fields],sep="|"))
matchzero<-function(x,y){
 k<-c("context_id","preference_id","scale")
 m<-match(key(y,k),key(x,k));check(!anyNA(m),"PRECISION_MATCH_SCOPE")
 for(f in c("net","second","adaptive"))for(side in c("lower","upper")){
  col<-paste(f,"gain",side,sep="_");check(near(x[[col]][m],y[[col]]),"PRECISION_MATCH_VALUE")
 }
}
g31$scale<-g31$cost
matchzero(g31,g32[g32$error_id=="E0"&g32$profile_id=="k01",])
for(f in c("IMPRECISION","CORRUPTION"))matchzero(g31,g33[g33$family==f&g33$param==0&g33$profile_id=="k01",])
# Compare full M33 aggregates to exported summary, all 428 groups.
s<-r(33,"summary");fields<-c("preference_id","family","noise_id","profile_id","cost_id")
unique_key(s,fields);group<-split(seq_len(nrow(g33)),key(g33,fields));check(length(group)==nrow(s)&&nrow(s)==428,"SUMMARY_SCOPE")
for(i in seq_len(nrow(s))){
  z<-g33[group[[key(s[i,],fields)]],];check(nrow(z)==36,"SUMMARY_CONTEXTS")
  for(k in c("net","second","adaptive"))check(near(as.numeric(s[i,paste0(k,c("_positive","_no_material","_unresolved"))]),classify(z,k)),"SUMMARY_CLASS")
}
x<-g33[g33$profile_id=="k01"&g33$preference_id=="p02"&g33$scale%in%c(0,.001),]
for(f in c("IMPRECISION","CORRUPTION")){
 out<-do.call(rbind,lapply(sort(unique(x$param[x$family==f])),function(v){
  z<-x[x$family==f&x$param==v,];c(fmt(v,3),classify(z[z$scale==0,]),classify(z[z$scale==.001,]))
 }))
 tab(tolower(f),c("Parameter","Positive","None","Open","Positive","None","Open"),out,group=c(paste0(" & ", "\\multicolumn{3}{c}{Zero cost} & \\multicolumn{3}{c}{Cost .001}", " \\\\"), "\\cmidrule(lr){2-4}\\cmidrule(lr){5-7}"))
}
z<-g32[g32$profile_id=="k01"&g32$scale==0,];check(classify(z[z$error_id=="E1"&z$preference_id=="p02",])[1]==1,"E1_SINGLE")
for(f in c("IMPRECISION","CORRUPTION")){z<-g33[g33$family==f,];e<-classify(z);expected<-if(f=="IMPRECISION")c(2932,6413,15)else c(1771,3504,773);check(near(e,expected),"FULL_NET_CLASSES")}
for(p in c("p01","p02")){
 y<-g31[g31$preference_id==p&g31$cost==0,];check(classify(y,"second")[1]==if(p=="p01")0 else 17,"SECOND_QUESTION")
}
# Numeric residual classifications do not disappear into averages.
z<-r(33,"anchors");p<-r(33,"imprecision_posteriors");v<-r(33,"solves")
check(nrow(z)==7272&&sum(z$status=="BOUNDED")==2007&&sum(z$method=="NUMERIC_BOUND")==1&&nrow(p)==2808&&sum(p$status=="BOUNDED")==1521&&nrow(v)==7956&&all(v$phase_status=="CLOSED"),"M33_RESIDUAL")
pdf(file.path(dest,"elicitation.pdf"),width=6.7,height=3.2,pointsize=10,timestamp=FALSE,useDingbats=FALSE)
par(mfrow=c(1,2),mar=c(4.2,4.1,2.4,.4),mgp=c(2.6,.65,0),las=1)
for(f in c("IMPRECISION","CORRUPTION")){
 y<-s[s$family==f&s$preference_id=="p02"&s$profile_id=="k01"&s$scale%in%c(0,.001),]
 plot(NA,xlim=c(0,1),ylim=c(0,36),xlab=if(f=="IMPRECISION")"Magnitude band"else "Transcript corruption cap",ylab="Contexts (of 36)",main=if(f=="IMPRECISION")"Imprecision"else "Corruption",cex.main=1,xaxt="n")
 axis(1,at=c(0,.25,.5,1));abline(h=seq(0,36,6),col="#E0E6E8")
 for(i in 1:2){
  k<-y[y$scale==c(0,.001)[i],];k<-k[order(k$param),];lo<-k$net_positive;hi<-lo+k$net_unresolved;cl<-c("#216781","#B45A29")[i]
  xx<-k$param;segments(xx,lo,xx,hi,col=cl,lwd=2);points(xx,hi,col=cl,pch=c(1,2)[i],cex=.85);points(xx,lo,col=cl,pch=c(19,17)[i],cex=.85)
 }
 if(f=="IMPRECISION")legend("bottomleft",c("Zero cost","Cost .001"),pch=c(19,17),col=c("#216781","#B45A29"),bty="n",cex=.8)
}
dev.off()
cat("PASS synthesis: static funnel, strategic grid, 10 liquidity cases, horizon and duration, 324 objective queries, 72 mixed and 72 deterministic, 180 questions, 36,000 gain rows, all M33 summary counts, precision correspondence, and numerical residuals.\n")
