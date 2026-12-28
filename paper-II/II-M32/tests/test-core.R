options(warn=2)
source("R/design32.R");source("R/decision32.R");source("tests/reference32.R")
u<-union32();r<-ref_union32();stopifnot(nrow(u)==336,setequal(keys(u,names(u)),keys(r$membership,names(u))),setequal(keys(union_spec32(),names(r$spec)),keys(r$spec,names(r$spec))),sum(union_spec32()$source=="ROOT_EQUIVALENT")==8)
k<-profiles32();rc<-ref_cost32();stopifnot(near_ref(as.matrix(k[-1]),as.matrix(rc[-1]),1e-12),all(rowSums(k[-1])==3),nrow(costdesign32())==91)
l<-leaf_design32();rl<-ref_leaf32();stopifnot(setequal(keys(l,names(l)),keys(rl,names(rl))))
# Realized cost: q03=3, q01=1, q02=2, with one branch stopping.
t<-data.frame(q_first=c("STOP","q03","q03","q03"),q_second=c("STOP","STOP","q01","q02"))
stopifnot(identical(leaf_cost32(t,data.frame(c_q01=1,c_q02=2,c_q03=3)),c(0,3,4,5)))
# Heterogeneous costs can create a *nonmonotone* material-second
# advantage. A lower-regret expensive one-question tree wins at zero;
# cheaper adaptive tree wins in the interior, STOP wins at high cost.
T<-data.frame(tree_id=c("s","o","a"),class=c("STOP","ONE","ADAPTIVE"))
L<-data.frame(tree_id=c("s","o","a","a"),lower=c(.03,.01,.012,.009));L$upper<-L$lower
h<-region32(L,T,c(0,1.5,1,.5))
h<-h[h$comparison=="SECOND_VS_UP_TO_ONE"&h$bound=="CERTIFIED",]
stopifnot(nrow(h)==1,near_ref(c(h$cost_from,h$cost_to),c(.004002,.017999),1e-12),!h$include_from,!h$include_to)
# With all zero slopes a strict advantage is valid on the whole domain.
h<-region32(transform(L,lower=c(.03,.018,.012,.009),upper=c(.03,.018,.012,.009)),T,rep(0,4))
h<-h[h$comparison=="ADAPTIVE_VS_STATIC"&h$bound=="CERTIFIED",]
stopifnot(nrow(h)==1,near_ref(c(h$cost_from,h$cost_to),c(0,.05),1e-12),h$include_from,h$include_to)
cat("II-M32 rational union / root-equivalence / question costs / nonmonotone continuous-region fixtures PASS\n")
