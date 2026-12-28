#!/usr/bin/env Rscript
# II-M36 independent report-level calculations. No caller dependency beyond base R.
# Reconstruct the menu and vertex set, read the full priced M28 dual (not masks),
# and verify the externally supplied leaf weights without executing reviewer code.
options(digits=15)
args<-commandArgs(TRUE); root<-if(length(args))args[1]else"evidence"; out<-if(length(args)>1)args[2]else"generated"; input<-if(length(args)>2)args[3]else"reviewer-input/astra-plan.csv"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
rd<-function(m,f)read.csv(file.path(root,sprintf("II-M%02d",m),"expected",paste0(f,".csv")),stringsAsFactors=FALSE)
ck<-function(x,msg){if(!isTRUE(x))stop(msg,call.=FALSE)}
near<-function(a,b,t=2e-8)length(a)==length(b)&&all(is.finite(a))&&all(is.finite(b))&&max(abs(a-b))<=t
put<-function(x,n)write.csv(x,file.path(out,paste0("astra-",n,".csv")),row.names=FALSE)
tex<-function(n,header,rows,align=NULL){
 if(is.null(align))align<-paste0("l",paste(rep("r",length(header)-1),collapse=""))
 line<-function(x)paste0(paste(x,collapse=" & ")," \\\\")
 writeLines(c(paste0("\\begin{tabular}{",align,"}"),"\\toprule",line(header),"\\midrule",apply(rows,1,line),"\\bottomrule","\\end{tabular}"),file.path(out,paste0("astra-",n,".tex")))
}
f<-function(x,d=5)formatC(x,format="f",digits=d)
K<-c("E","J","C","T","U"); WN<-paste0("weight_",K); ids<-sprintf("d%02d",1:36); pids<-c("p01","p02")
o<-rd(27,"outcomes");oq<-rd(27,"queries");or<-rd(27,"rules");os<-rd(27,"support")
a<-rd(28,"outcomes");a$query_id<-paste(a$context_id,a$preference_id,sep=":");aq<-rd(28,"queries");d<-rd(28,"dual");rr<-rd(28,"rounds");AA<-rd(28,"anchors");ar<-rd(28,"rules");asup<-rd(28,"support")
b<-rd(29,"outcomes");po<-rd(30,"posteriors");one<-rd(30,"questions");anc<-rd(33,"anchors");g<-rd(33,"gains")
ck(nrow(o)==324&&nrow(a)==72&&nrow(b)==72&&nrow(aq)==72&&nrow(po)==360,"ASTRA_SCOPE")
ck(!anyDuplicated(o$query_id)&&!anyDuplicated(a$query_id)&&!anyDuplicated(b$query_id)&&!anyDuplicated(aq$query_id),"ASTRA_KEYS")
# Obtain policy histories from positive-mass columns of the saved witness only.
history<-function(qid){
 z<-oq[oq$query_id==qid,];ck(nrow(z)==1,"ASTRA_POLICY_QUERY")
 r<-os[os$run_id==z$witness_run,];ck(nrow(r)>0&&all(r$lambda>0)&&near(sum(r$lambda),1),"ASTRA_POLICY_MASS")
 q<-or[or$run_id==z$witness_run&or$column%in%r$column,];ck(setequal(q$column,r$column),"ASTRA_POLICY_RULES")
 merge(q,r[c("column","lambda")],by="column",sort=FALSE)
}
pE<-history("d02:o01");pJ<-history("d02:o02")
ck(nrow(pE)==3&&identical(pE$action[order(pE$t)],c("bridge","build","evidence"))&&all(pE$lambda==1),"ASTRA_DEADLINE_RULE")
ck(all(pJ$action[pJ$t==1]=="basic")&&all(pJ$action[pJ$status=="E"]=="work")&&all(pJ$action[pJ$t==3&pJ$first_hire>0&pJ$status=="U"]=="stop")&&all(pJ$action[pJ$status=="U"&pJ$first_hire==0]=="basic")&&all(pJ$lambda==1),"ASTRA_ENTRY_RULE")
pe<-o[o$query_id=="d02:o01",];pj<-o[o$query_id=="d02:o02",]
ck(near(pe$E,pe$J)&&near(pe$C,pe$J/3)&&near(pe$T,pe$J/3)&&pe$E>pj$E&&pe$J<pj$J&&pe$C<pj$C&&pe$D==0&&pj$D==0,"ASTRA_DEADLINE_SCORE")
put(rbind(pE,pJ),"policy-paths")
tex("objectives",c("Outcome","Deadline target","Ever-entry target"),
 rbind(c("Period 1","Bridge","Basic application"),c("Period 2","Build evidence","Work or reapply"),c("Period 3","First application","Work, reapply or stop"),c("Deadline employment (\\%)",f(100*pe$E,2),f(100*pj$E,2)),c("Ever-entry (\\%)",f(100*pe$J,2),f(100*pj$J,2)),c("Occupancy (\\%)",f(100*pe$C,2),f(100*pj$C,2)),c("Discounted utility",f(pe$U,4),f(pj$U,4))),"lll")
# Threshold intervals at all tested margins. Strict inequality, no guessed cells.
panels<-c("prefix3","base4","hold5","rebound5","hold5_duration","rebound5_duration")
margins<-c(1e-6,.0005,.00075,.0009,.001,.01,.05)
v<-o[o$objective=="E"&o$lambda==6&o$support=="joint",]
ck(nrow(v)==30,"ASTRA_THRESH_SCOPE")
S<-.08+.18* .85*(1-.85^(v$H-1))/.15+.1*.85^v$H
ck(near(S,v$stop_value)&&near(7*v$lower-S,v$advantage_lower)&&near(7*v$upper-S,v$advantage_upper),"ASTRA_THRESH_UNITS")
ss<-do.call(rbind,lapply(margins,function(m)do.call(rbind,lapply(panels,function(p){
 z<-v[v$panel==p,]; ck(nrow(z)==5&&setequal(z$cash,2:6),"ASTRA_THRESH_GRID")
 l<-z$cash[z$advantage_lower>m];u<-z$cash[z$advantage_upper>m]
 data.frame(margin=m,panel=p,first_lower=if(length(l))min(l)else NA_real_,first_possible=if(length(u))min(u)else NA_real_)
}))))
ck(all(is.na(ss$first_lower)==is.na(ss$first_possible))&&all(ss$first_lower[!is.na(ss$first_lower)]==ss$first_possible[!is.na(ss$first_lower)]),"ASTRA_THRESH_OPEN")
ck(identical(as.numeric(ss$first_lower[ss$margin==.001]),c(2,4,6,2,NA_real_,2))&&identical(as.numeric(ss$first_lower[ss$margin==.0005]),c(2,4,3,2,NA_real_,2)),"ASTRA_THRESH_REPRO")
put(ss,"thresholds");put(v[v$panel=="hold5",c("cash","advantage_lower","advantage_upper")],"hold-advantage")
rows<-do.call(rbind,lapply(margins,function(m){z<-ss[ss$margin==m,];c(f(m,6),ifelse(is.na(z$first_lower),"--",z$first_lower))}))
tex("thresholds",c("Required advantage","H3","H4","H5 hold","H5 reset","H5 hold dur.","H5 reset dur."),rows)
h<-history("d14:o01");ck(all(h$action%in%c("bridge","build","evidence","work")),"ASTRA_OUTSIDE_WITNESS")
# Outside perturbation affects only stop payoff in this witness, not paths or reward.
old<-o$advantage_lower[o$query_id=="d14:o01"]
outside<-data.frame(query_id="d14:o01",outside_old=.18,outside_new=.17987,lower_old=old,lower_new=old+.00013*sum(.85^(1:4)))
ck(outside$lower_new>.001,"ASTRA_OUTSIDE_RESULT");put(outside,"outside")
# Pick and solve small finite guarantee-hull games with a tableau algorithm.
# For losses L, positive shift B=L+1. Max 1'x subject to B x<=1.
# The opposing strategies are read from slack reduced costs; normalize both.
game<-function(L){
 B<-L+1; nr<-nrow(B); nc<-ncol(B);ck(min(B)>0,"ASTRA_GAME_SHIFT")
 M<-cbind(B,diag(nr),rep(1,nr)); obj<-c(rep(-1,nc),rep(0,nr),0)
 basis<-nc+seq_len(nr)
 for(it in seq_len(1000)){
   e<-which(obj[seq_len(nc+nr)]< -1e-11);if(!length(e))break
   j<-e[1]; ix<-which(M[,j]>1e-11);ck(length(ix)>0,"ASTRA_GAME_UNBOUNDED")
   ratio<-pmax(M[ix,ncol(M)],0)/M[ix,j]; pool<-ix[ratio<=min(ratio)+1e-12]; k<-pool[which.min(basis[pool])]
   M[k,]<-M[k,]/M[k,j]
   for(i in setdiff(seq_len(nr),k))M[i,]<-M[i,]-M[i,j]*M[k,]
   obj<-obj-obj[j]*M[k,];basis[k]<-j
 }
 ck(it<1000&&all(M[,ncol(M)]>=-1e-8),"ASTRA_GAME_ITER")
 x<-numeric(nc+nr);x[basis]<-pmax(M[,ncol(M)],0);p<-x[seq_len(nc)];p<-p/sum(p)
 z<-pmax(obj[nc+seq_len(nr)],0);z<-z/sum(z)
 ub<-max(L%*%p);lb<-min(drop(z%*%L))
 ck(near(sum(p),1)&&near(sum(z),1)&&ub>=lb-1e-9&&ub-lb<1e-8,"ASTRA_GAME_SADDLE")
 list(p=p,z=z,ub=ub,lb=lb)
}
comps<-list(); ws<-list(); ds<-list()
for(i in seq_len(nrow(a))){
 t<-a[i,];v<-oq[oq$context_id==t$context_id,];v<-v[order(v$objective_id),]
 cand<-v[if(t$preference_id=="p01")is.finite(v$lambda)else rep(TRUE,nrow(v)),]
 vs<-v[seq_len(if(t$preference_id=="p01")4 else 8),]
 A<-as.matrix(vs[WN]);G<-as.matrix(cand[K])
 hi<-sweep(-A%*%t(G),1,vs$upper,"+");lo<-sweep(-A%*%t(G),1,vs$lower,"+")
 x<-game(hi)
 ck(near(min(apply(hi,2,max)),t$best_finite_upper)&&near(min(apply(lo,2,max)),t$best_finite_lower)&&sum(x$p*cand$D)<=.1+1e-8&&x$ub>=t$lower-1e-8&&t$best_finite_upper-t$lower>0,"ASTRA_HULL")
 comps[[i]]<-data.frame(context=t$context_id,set=t$preference_id,best_single_lower=t$best_finite_lower,best_single_upper=t$best_finite_upper,hull_upper=x$ub,hull_game_lower=x$lb,global_lower=t$lower,global_upper=t$upper,residual_upper=max(0,x$ub-t$lower),fraction_lower=max(0,(t$best_finite_lower-x$ub)/(t$best_finite_upper-t$lower)),D_bound=sum(x$p*cand$D))
 ws[[i]]<-data.frame(context=t$context_id,set=t$preference_id,policy=cand$query_id,mass=x$p)
 ds[[i]]<-data.frame(context=t$context_id,set=t$preference_id,vertex=vs$objective_id,mass=x$z)
}
co<-do.call(rbind,comps);put(co,"hull");put(do.call(rbind,ws),"hull-mixtures");put(do.call(rbind,ds),"hull-adversary")
hull<-do.call(rbind,lapply(pids,function(p){z<-co[co$set==p,];c(if(p=="p01")"P1"else"P2",f(median(z$best_single_upper),6),f(median(z$hull_upper),6),f(median(z$global_upper),6),f(100*median(z$fraction_lower),1),f(median(z$residual_upper),6),sum(z$residual_upper<=1e-6))}))
ck(near(sapply(pids,function(p)median(co$fraction_lower[co$set==p])),c(.822516348,.829816036),1e-7),"ASTRA_HULL_REPRO")
tex("hull",c("Set","Single","Mixture","Global","Recovered (\\%)","Residual UB","Within margin"),hull)
# Dual support: all nonzero preference multipliers, including tiny positive ones.
# Check full root certificate correspondence for every context in addition to
# using the independent reference solver on the original engine.
ck(setequal(a$query_id,aq$query_id),"ASTRA_ROOT_SCOPE")
duals<-list();covers<-list()
# Construct all 1/2-question trees independently by following branch decisions.
menus<-function(n){
 ans<-list(list(code="STOP",paths=list(integer(n))))
 for(i in seq_len(n))for(y in setdiff(0:n,i))for(no in setdiff(0:n,i)){
   trunk<-rep(0L,n);p<-list()
   for(s in c(1L,-1L)){
     q<-if(s==1)y else no;path<-trunk;path[i]<-s
     if(q==0)p[[if(s==1)"Y"else"N"]]<-path else for(t in c(1L,-1L)){
       z<-path;z[q]<-t;p[[paste0(if(s==1)"Y"else"N",if(t==1)"Y"else"N")]]<-z
     }
   }
   ans[[length(ans)+1L]]<-list(code=paste0(i,y,no),paths=p)
 }
 ans
}
# Integer representations: all original vertices in units 1/28.
# For exact intersections, each pair is a pure axis or its midpoint,
# and the career total is 12/14, 13/14 or 14/14.
dirs<-rbind(2L*diag(4),c(1L,1L,0L,0L),c(0L,0L,1L,1L))
G28<-do.call(rbind,lapply(12:14,function(w)cbind(w*dirs,28L-2L*w)))
colnames(G28)<-K
V28<-rbind(G28[1:4,],G28[13:16,])
sgn<-function(W)cbind(sign(W[,1]-W[,2]),sign(W[,3]-W[,4]),sign(28-14*W[,5])) # third: 14 w_a - 13 = 1 - 14 a_U
# 28 - 14 * scaled U = 28*(1 - 14*a_U)
truth<-function(S,p)apply(S*matrix(p,nrow(S),length(p),byrow=TRUE)>=0,1,all)
for(i in seq_len(nrow(aq))){
 q<-aq[i,]; t<-a[a$query_id==q$query_id,];ck(nrow(t)==1&&near(c(t$lower,t$upper),c(q$lower,q$upper)),"ASTRA_ROOT_CORRESPONDENCE")
 u<-d[d$run_id==q$lower_run,]; r<-rr[rr$run_id==q$lower_run,];v<-AA[AA$context_id==q$context_id,]
 v<-v[match(sprintf("o%02d",seq_len(q$vertices)),v$objective_id),]
 ck(nrow(r)==1&&nrow(u)>0&&!anyDuplicated(u$row)&&all(u$multiplier[u$row!="sum"]>=0)&&near(sum(u$rhs*u$multiplier),r$payoff_upper,1e-8)&&near(max(0,5-r$payoff_upper),q$lower,1e-9),"ASTRA_ROOT_DUAL")
 p<-u[match(paste0("pref:",v$objective_id),u$row),];ck(!anyNA(p$row)&&nrow(p)==q$vertices&&all(p$multiplier>=0)&&sum(p$multiplier)>=1-1e-10,"ASTRA_ROOT_PREF_ROWS")
 ck(near(p$rhs,5-v$lower-20*v$weight_U,1e-10)&&near(as.matrix(v[WN]),V28[seq_len(q$vertices),]/28,1e-10),"ASTRA_ROOT_PREF_WEIGHTS")
 for(k in K)ck(sum(u$multiplier[startsWith(u$row,paste0(k,":"))])>=sum(p$multiplier*v[[paste0("weight_",k)]])-1e-10,"ASTRA_ROOT_AUX")
 ck(u$multiplier[u$row=="sum"]+1e-8>=r$price,"ASTRA_ROOT_PRICE")
 idx<-which(p$multiplier!=0)
 duals[[i]]<-data.frame(context=q$context_id,set=q$preference_id,run=q$lower_run,vertex=v$objective_id,multiplier=p$multiplier,retained=p$multiplier!=0)
 n<-if(q$preference_id=="p01")2L else 3L
 menu<-menus(n);ck(length(menu)==if(n==2)9 else 28,"ASTRA_MENU_SIZE")
 V<-sgn(V28[idx,,drop=FALSE])[,seq_len(n),drop=FALSE]
 krows<-lapply(menu,function(tree){
  allp<-tree$paths; ok<-vapply(allp,function(path)truth(V,path),logical(nrow(V)))
  choose<-expand.grid(l=seq_along(allp),r=seq_along(allp))
  pair<-which(vapply(seq_len(nrow(choose)),function(j)all(ok[,choose$l[j]]|ok[,choose$r[j]]),TRUE))
  # STOP has a single compatible transcript, not two distinct leaves.
  if(length(pair)){
   j<-pair[1]; l<-if(tree$code=="STOP")"STOP"else names(allp)[choose$l[j]]; r<-if(tree$code=="STOP")"STOP"else names(allp)[choose$r[j]]
  }else l<-r<-""
  data.frame(context=q$context_id,set=q$preference_id,tree=tree$code,covered=length(pair)>0,leaf1=l,leaf2=r,root_gap=t$upper-t$lower)
 })
 covers[[i]]<-do.call(rbind,krows)
}
du<-do.call(rbind,duals);cv<-do.call(rbind,covers);put(du,"dual-support");put(cv,"cover-trees")
ck(nrow(du)==432&&nrow(cv)==36*(9+28),"ASTRA_COVER_SCOPE")
covered<-aggregate(covered~context+set,cv,all);names(covered)[3]<-"all_trees_covered"
ck(all(covered$all_trees_covered[covered$set=="p01"])&&sum(covered$all_trees_covered[covered$set=="p02"])==24,"ASTRA_COVER_COUNTS")
ck(all(cv$root_gap[cv$covered]<2e-7),"ASTRA_ROOT_GAP")
put(covered,"cover-contexts")
# Every leaf witness is a convex mixture of *full feasible* saved guarantees.
# Resolve all policy IDs before arithmetic (rather than a hard-coded index alone).
plan<-read.csv(input,colClasses=c("character","character","character","integer","numeric"))
ck(nrow(plan)>0&&!anyDuplicated(plan[c("context","tree","path","column")])&&all(plan$mass_units==round(plan$mass_units)&plan$mass_units>0)&&all(plan$column%in%1:23),"ASTRA_PLAN_SCHEMA")
ck(length(unique(plan$context))==9,"ASTRA_PLAN_CONTEXT")
audit<-list();detail<-list();named<-list();bankrows<-list();leafrows<-list()
for(ctx in unique(plan$context)){
 z<-plan[plan$context==ctx,];code<-unique(z$tree); paths<-c("YY","YN","NY","NN")
 ck(length(code)==1&&setequal(z$path,paths)&&setequal(names(table(z$path)),paths),"ASTRA_PLAN_PATH")
 tree<-Filter(function(x)x$code==code,menus(3));ck(length(tree)==1&&setequal(names(tree[[1]]$paths),paths),"ASTRA_PLAN_TREE")
 tt<-tree[[1]]$paths
 same<-function(t)t[t$context_id==ctx,]
 aa<-same(a);bb<-same(b);oo<-same(o);pp<-same(po)
 pp<-pp[order(pp$preference_id,pp$question_id,match(pp$answer,c("Y","N"))),]
 mt<-rbind(aa[aa$preference_id=="p02",c(K,"D")],oo[order(oo$objective_id),c(K,"D")],aa[aa$preference_id=="p01",c(K,"D")],bb[order(bb$preference_id),c(K,"D")],pp[c(K,"D")])
 nm<-c(paste0("M28:",ctx,":p02"),paste0("M27:",oo$query_id[order(oo$objective_id)]),paste0("M28:",ctx,":p01"),paste0("M29:",bb$query_id[order(bb$preference_id)]),paste0("M30:",pp$query_id))
 ck(nrow(mt)==23&&length(unique(nm))==23&&all(mt$D>=0&mt$D<=.1+1e-8)&&nrow(pp)==10,"ASTRA_BANK")
 bankrows[[ctx]]<-cbind(data.frame(context=ctx,column=seq_len(23),policy=nm),mt)
 X<-matrix(0,4,23,dimnames=list(paths,nm));X[cbind(match(z$path,paths),z$column)]<-z$mass_units
 ck(all(rowSums(X)==1e8),"ASTRA_PLAN_MASS")
 X<-X/1e8
 bnd<-X%*%as.matrix(mt)
 ck(all(bnd[,"D"]<=.1+1e-8)&&all(bnd[,"D"]==0),"ASTRA_LEAF_RISK")
 leafrows[[ctx]]<-data.frame(context=ctx,tree=code,path=paths,bnd)
 z$policy<-nm[z$column];named[[ctx]]<-z
 aa0<-same(anc);aa0<-aa0[aa0$source=="INHERITED",]
 ck(nrow(aa0)==18,"ASTRA_ANCHOR_SCOPE")
 aw<-as.matrix(aa0[WN])*28
 ck(max(abs(aw-round(aw)))<1e-8,"ASTRA_ANCHOR_INTEGERS")
 key<-function(m)apply(m,1,paste,collapse=":")
 idx<-match(key(G28),key(round(aw)))
 ck(setequal(idx,seq_len(18)),"ASTRA_VERTEX_COMPLETENESS")
 source<-aa0[idx,];ck(all(source$lower<=source$upper+1e-10),"ASTRA_VERTEX_INTERVAL")
 # At exact cell vertices, sum two half transcript losses. Each row uses
 # the same preference vertex for both leaves; never average unrelated vertices.
 L<-sweep(-(G28/28)%*%t(bnd[,K,drop=FALSE]),1,source$upper,"+")
 S<-sgn(G28)
 vals<-list()
 for(l in paths){
  vtx<-which(truth(S,tt[[l]]))
  for(k in paths){
   vals[[paste0(l,k)]]<-data.frame(context=ctx,tree=code,vertex=source$objective_id[vtx],truth=l,corrupt=k,loss_truth=L[vtx,l],loss_corrupt=L[vtx,k],risk=(L[vtx,l]+L[vtx,k])/2)
  }
 }
 rows<-do.call(rbind,vals);detail[[ctx]]<-rows
 lower<-aa$lower[aa$preference_id=="p02"]; upper<-max(rows$risk)
 ck(nrow(rows)==160&&lower-upper>1e-6,"ASTRA_WITNESS_GAIN")
 ck(!covered$all_trees_covered[covered$context==ctx&covered$set=="p02"],"ASTRA_WITNESS_CONTRADICTION")
 audit[[ctx]]<-data.frame(context=ctx,tree=code,root_lower=lower,tree_upper=upper,gain_lower=lower-upper,risk_bound=max(bnd[,"D"]),rows=nrow(rows))
}
audit<-do.call(rbind,audit);rows<-do.call(rbind,detail)
ck(nrow(rows)==1440&&nrow(audit)==9,"ASTRA_WITNESS_SCOPE")
put(audit,"corruption-witnesses");put(rows,"corruption-rows");put(do.call(rbind,named),"named-plan");put(do.call(rbind,bankrows),"policy-bank");put(do.call(rbind,leafrows),"leaf-bounds")
# Interval tightening, not re-solving the old coupled optimization.
x<-g[g$family=="CORRUPTION"&g$param==.5&g$profile_id=="k01"&g$preference_id=="p02"&g$scale%in%c(0,.001),]
ck(nrow(x)==72,"ASTRA_CORRUPTION_SCOPE")
res<-lapply(seq_len(nrow(x)),function(i){
 t<-x[i,];c0<-covered[covered$context==t$context_id&covered$set=="p02",]
 ck(nrow(c0)==1,"ASTRA_CORRUPTION_KEY")
 lo<-t$net_gain_lower;hi<-t$net_gain_upper
 if(c0$all_trees_covered)hi<-min(hi,t$root_upper-t$root_lower)
 mat<-audit[audit$context==t$context_id,]
 if(t$scale==0&&nrow(mat)==1)lo<-max(lo,mat$gain_lower)
 ck(lo<=hi+1e-8,"ASTRA_CORRUPTION_INTERVAL")
 cl<-function(l,u)if(l>1e-6)"POSITIVE"else if(u<=1e-6)"NO_MATERIAL"else"OPEN"
 data.frame(context=t$context_id,cost=t$scale,original_lower=t$net_gain_lower,original_upper=t$net_gain_upper,lower=lo,upper=hi,original=cl(t$net_gain_lower,t$net_gain_upper),updated=cl(lo,hi),dual_cover=c0$all_trees_covered)
})
res<-do.call(rbind,res);put(res,"corruption-classification")
nclass<-function(v)as.integer(table(factor(v,levels=c("POSITIVE","NO_MATERIAL","OPEN"))))
sumrows<-do.call(rbind,lapply(c(0,.001),function(cost){
 z<-res[res$cost==cost,];rbind(c(if(cost==0)"Free"else"Cost .001","Original",nclass(z$original)),c(if(cost==0)"Free"else"Cost .001","New bounds",nclass(z$updated)))
}))
ck(identical(as.integer(sumrows[2,3:5]),c(9L,24L,3L))&&identical(as.integer(sumrows[4,3:5]),c(0L,24L,12L)),"ASTRA_CORRUPTION_COUNTS")
ck(setequal(res$context[res$cost==0&res$updated=="OPEN"],c("d03","d13","d25")),"ASTRA_CORRUPTION_OPEN")
tex("corruption",c("Question cost","Evidence","Positive","None above margin","Open"),sumrows,"llrrr")
# Context-level magnitude of exact menu gains, distinct from cost.
ex<-rd(31,"gains");ex<-ex[ex$preference_id=="p02"&ex$cost==0,]
q3<-one[one$question_id=="q03"&one$preference_id=="p02",]
ck(nrow(ex)==36&&nrow(q3)==36,"ASTRA_EFFECT_SCOPE")
put(data.frame(q03_min=min(q3$gain_lower),q03_median=median(q3$gain_lower),q03_max=max(q3$gain_lower),exact_median=median(ex$net_gain_lower),at_001=sum(ex$net_gain_lower>.001),at_002=sum(ex$net_gain_lower>.002),at_005=sum(ex$net_gain_lower>.005)),"elicitation-effects")
# Verify no risky constituents can hide in selected solutions: because every
# world distress is nonnegative, zero worst expected D of mix implies 0 per
# positive-mass constituent, conditional on full-replay values.
ck(all(a$D==0)&&all(o$D[is.finite(o$lambda)]==0)&&all(b$randomization_cost_lower>1e-6),"ASTRA_DISTRESS_OR_RESTRICTION")
# Verify selected witness run support; avoid attributing actions of unused rules.
used<-merge(ar,asup[asup$run_id%in%aq$witness_run&asup$lambda>0,c("run_id","column")],by=c("run_id","column"))
ck(!any(used$action%in%c("train","wait","recover","default")),"ASTRA_WITNESS_ACTIONS")
# Source-selection clarification: initial pure-equilibrium admission, not
# global existence theorem for subsequent closure support.
q10<-rd(10,"samples");s<-q10[q10$scope=="all"&q10$cost==.22&q10$world%in%c("baseline","equal_intake","faster_strict")&q10$lambda%in%0:2,]
sel<-s[s$scenario%in%c("low_heavy_J1_B20","high_heavy_J2_B26","low_heavy_J3_B26"),]
ck(nrow(s)==108&&sum(s$no_pure)==13&&nrow(sel)==27&&sum(sel$no_pure)==0,"ASTRA_SOURCE_ADMISSION")
cat("PASS policy histories, threshold margins, outside witness, 72 independently checked hull games, full dual support, 1,332 menu tests, 1,440 corruption rows, 72 updated intervals, effect sizes and source admission.\n")
print(hull);print(sumrows);print(audit[,c("context","gain_lower")]);print(outside)
