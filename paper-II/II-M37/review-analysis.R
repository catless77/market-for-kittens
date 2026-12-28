# Fresh report-layer calculations from original verified evidence and M35 runs.
args<-commandArgs(TRUE);root<-if(length(args))args[1]else"evidence";dest<-if(length(args)>1)args[2]else"generated";new<-if(length(args)>2)args[3]else"new-results"
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
r<-function(m,n)read.csv(file.path(root,sprintf("II-M%02d",m),"expected",paste0(n,".csv")),stringsAsFactors=FALSE)
near<-function(a,b,t=1e-8)length(a)==length(b)&&all(abs(a-b)<=t)
fmt<-function(x,d=3)formatC(x,format="f",digits=d)
tab<-function(name,head,rows,align=NULL){
 if(is.null(align))align<-paste0("l",paste(rep("r",length(head)-1),collapse=""))
 line<-function(x)paste0(paste(x,collapse=" & ")," \\\\")
 writeLines(c(paste0("\\begin{tabular}{",align,"}"),"\\toprule",line(head),"\\midrule",apply(rows,1,line),"\\bottomrule","\\end{tabular}"),file.path(dest,paste0(name,".tex")))
}
d<-r(22,"endpoints"); s<-d[d$J=="J3"&d$cash%in%c(2,6),]
rows<-list();label<-c("Full path set","Mild path subset","Flat only","Train cost 1","Train cost 3","Weak bridge")
get<-list(s$axis=="base",s$axis=="path_support"&s$path_set=="mild",s$axis=="path_support"&s$path_set=="flat",s$axis=="training"&s$train_tokens==1,s$axis=="training"&s$train_tokens==3,s$axis=="bridge")
for(i in seq_along(get)){z<-s[get[[i]],];z<-z[order(z$cash),];stopifnot(nrow(z)==2,identical(z$cash,c(2L,6L)));rows[[i]]<-c(label[i],fmt(100*z$max_E_lower,2))}
tab("structural",c("Nominal sensitivity","Cash 2","Cash 6"),do.call(rbind,rows))
z<-r(22,"advantages");z<-z[is.finite(z$lambda),];stopifnot(nrow(z)==175)
q<-aggregate(cbind(material=as.integer(z$decision=="MATERIAL_CONTINUATION"),within=as.integer(z$decision=="EXIT_WITHIN_TOL"))~lambda,z,sum);stopifnot(near(q$material,c(4,4,14,26,30)),all(rowSums(q[-1])==35))
tab("lambda-legacy",c("Weight","Material","Within margin"),as.matrix(q))
x<-r(20,"endpoints");x<-x[x$context_id%in%c("k003","k009")&x$slice%in%c("d00","d10"),];stopifnot(nrow(x)==4)
x<-x[order(x$context_id,x$cap),];tab("cap-legacy",c("Cash","Cap","Maximum E (%)"),cbind(rep(c(2,6),each=2),fmt(x$cap,2),fmt(100*x$max_E_lower,2)))
# Cardinality is independently counted from the frozen per-base/path coverage.
b<-r(18,"coverage");stopifnot(nrow(b)==360,sum(b$trajectories)==306108)
t<-aggregate(trajectories~path_id,b,sum);stopifnot(near(t$trajectories[match(c("flat","early","late_deep","middle","pulse"),t$path_id)],c(72,280026,6444,7866,11700)))
tab("world-count",c("Vacancy path","Closure histories"),cbind(gsub("_","-",t$path_id),t$trajectories))
# Full-source kernel admission for original three-vacancy low-heavy case.
b<-r(11,"worlds");b<-b[b$scenario=="low_heavy_J3_B26",];stopifnot(nrow(b)==12)
tab("sources",c("ID","Technology","Gap","Regime","Low I","Low E","High I","High E"),cbind(b$environment,gsub("_","-",b$source_world),b$source_lambda,gsub("_","-",b$source_regime),b$r_L_inaccurate,b$r_L_evidence,b$r_H_inaccurate,b$r_H_evidence),"llrlrrrr")
# Reevaluate finite deterministic-only comparator and bound the unrestricted
# deterministic-reference regret at exact preference vertices. Only FULL
# replay rows (not the restricted-master catalog) qualify as lower anchors.
o<-r(29,"outcomes");A<-r(29,"anchors");P<-r(29,"full_evaluation");P<-P[P$feasible&P$D<=.1+1e-8,];Q<-r(27,"outcomes");n<-list()
for(i in seq_len(nrow(o))){
 y<-o[i,];a<-A[A$context_id==y$context_id&A$objective!="balanced",];if(y$preference_id=="p01")a<-a[is.finite(a$lambda),]
 k<-c("E","J","C","T","U");M<-as.matrix(a[paste0("weight_",k)]);stopifnot(nrow(a)==if(y$preference_id=="p01")4 else 8)
 p<-P[P$context_id==y$context_id,k,drop=FALSE];stop<-Q$stop_value[Q$context_id==y$context_id][1];p<-rbind(p,as.data.frame(as.list(setNames(c(0,0,0,0,stop),k))))
 v<-as.matrix(p)%*%t(M);l<-apply(v,2,max);u<-a$upper;stopifnot(all(l<=u+1e-8))
 # Vdet(a) between l and u at each vertex; Lipschitz comparison of max.
 gap<-max(pmax(0,u-l))
 lo<-max(0,y$det_lower-gap);hi<-min(y$det_upper,min(apply(sweep(-v,2,u,"+"),1,max)))
 finite<-min(apply(sweep(-v,2,l,"+"),1,max));stopifnot(lo<=hi+1e-8,finite>=-1e-8)
 n[[i]]<-data.frame(context_id=y$context_id,preference_id=y$preference_id,lower=lo,upper=hi,finite_only_regret=finite,anchor_gap_upper=gap,mixed_ref_lower=y$det_lower,mixed_ref_upper=y$det_upper)
}
n<-do.call(rbind,n);write.csv(n,file.path(dest,"deterministic-reference.csv"),row.names=FALSE)
for(p in c("p01","p02"))print(summary(n[n$preference_id==p,c("lower","upper","finite_only_regret","anchor_gap_upper")]))
o<-r(29,"outcomes");stopifnot(min(o$randomization_cost_lower)>30e-6,max(o$randomization_cost_lower)>0.02)
cat("Minimum numerical lower gap:",min(o$randomization_cost_lower),"\n")
# Confirm exact nested-weight equivalence of Table 6, including utility.
q<-r(27,"queries");q<-q[q$context_id=="d02"&q$lambda==6,]
q<-q[match(c("E","J","C","T","balanced"),q$objective),];k<-c("E","J","C","T","U")
val<-rowSums(as.matrix(q[k])*as.matrix(q[paste0("weight_",k)]));stopifnot(near(val,q$lower))
tab("objectives",c("Target","E","J","C","T","U","Score"),cbind(q$objective,apply(as.matrix(q[c("E","J","C","T")])*100,2,fmt,d=2),fmt(q$U,3),fmt(q$lower,4)))
c<-read.csv(file.path(new,"objective-comparison.csv"));stopifnot(nrow(c)==2,all(c$worlds==2457504),all(c$D<=.1+1e-8),c$joint[2]>c$joint[1]+.001,c$coordinate[2]<c$coordinate[1]-1e-4,c$own_upper[2]-c$own_lower[2]<=2e-7)
tab("joint-comparison",c("Optimized criterion","Coordinate score","Joint score","Distress"),cbind(c("Coordinate","Joint"),fmt(c$coordinate,6),fmt(c$joint,6),fmt(c$D,3)))
cat("PASS report-layer review analyses; deterministic-reference bounds not global closure.\n")
# Branch-by-branch example on exact frozen kernel rows.
w<-r(17,"kernels");w<-w[w$scenario=="low_heavy_J3_B26"&w$environment=="frozen:flat:p01:w001"&w$t==1&w$skill=="L"&w$action=="basic",];stopifnot(nrow(w)==1)
h<-w$hire;f<-w$flag;rr<-w$retain;reject<-w$reject;stopifnot(near(h,.435*w$screen),near(f,.05625*w$screen),near(h+f+reject,1))
beta<-.85;u<-function(a,b,c,term)a+beta*b+beta^2*c+beta^3*term
z<-data.frame(path=c("hire-stay-stay","hire-stay-separate","hire-separate-stop","flag-stop-outside","reject-stop-outside"),probability=c(h*rr^2,h*rr*(1-rr),h*(1-rr),f,reject),E=c(1,0,0,0,0),J=c(1,1,1,0,0),C=c(1,2/3,1/3,0,0),T=c(1,1,1,0,0),D=0,U=c(u(-.02,1,1,1.15),u(-.02,1,.82,0),u(-.02,.82,.08,.10),u(-.47,.08,.18,.10),u(-.02,.08,.18,.10)))
stopifnot(near(sum(z$probability),1));write.csv(z,file.path(dest,"worked-example.csv"),row.names=FALSE)
tab("worked-example",c("Path","Probability","E","J","C","U"),cbind(gsub("-"," ",z$path),fmt(z$probability,5),z$E,z$J,fmt(z$C,3),fmt(z$U,4)))
print(colSums(z[,c("E","J","C","T","D","U")]*z$probability))
# Fresh controlled sensitivity and rectangular comparison receipts.
s<-read.csv(file.path(new,"sensitivity.csv"));stopifnot(nrow(s)==12,all(s$status=="CLOSED_NUMERIC"),all(s$gap<=2e-7),all(s$D<=s$cap+1e-8),all(s$worlds==2457504))
stopifnot(near(s$lower[s$case=="base"],s$lower[s$case=="scale2"]),all(s$classification[s$case%in%c("lambda0","lambda1","lambda3")]=="WITHIN_MARGIN"))
lbl<-c("Baseline","Weight 0","Weight 1","Weight 3","Discount .70","Discount .95","Terminal job .80","Terminal job 1.50","Cap 0","Cap .20","Double cash unit scale","Training cost 1.5")
tab("new-sensitivity",c("One-factor change","Score","Advantage","Status"),cbind(lbl,fmt(s$lower,5),fmt(s$adv_lower,5),ifelse(s$classification=="MATERIAL","Above margin","Within margin")),"lrrl")
v<-read.csv(file.path(new,"rectangular-comparison.csv"));stopifnot(nrow(v)==1,v$cap==0,v$rectangular<v$persistent_lower,near(v$persistent_lower,c$own_lower[2]),near(v$gap_lower,v$persistent_lower-v$rectangular))
q<-read.csv(file.path(new,"rectangular-root.csv"));stopifnot(near(max(q$value),v$rectangular))
tab("rectangular",c("Scalar criterion / support","Score"),rbind(c("Persistent, coordinate minima",fmt(c$coordinate[1],6)),c("Persistent, joint scalar",fmt(c$joint[2],6)),c("Action-rectangular, joint scalar",fmt(v$rectangular,6))))
# Conservative deterministic-reference intervals computed above.
rows<-do.call(rbind,lapply(c("p01","p02"),function(p){v<-n[n$preference_id==p,];c(if(p=="p01")"P1"else"P2",fmt(median(v$lower),5),fmt(median(v$upper),5),sum(v$lower>1e-6),sum(v$upper-v$lower<=2e-7))}))
tab("detref",c("Set","Median lower","Median upper","Positive lower","Closed"),rows)
cat("PASS worked example, controlled panel, coarser-unit equivalence, rectangular comparison.\n")
