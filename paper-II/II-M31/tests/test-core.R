options(warn=2)
source("R/design31.R");source("R/decision31.R");source("tests/reference31.R")
v<-vertices31();r<-ref_vertices31();stopifnot(identical(v$objective_id,r$objective_id),near_ref(as.matrix(v[names(r)[-1]]),as.matrix(r[-1]),1e-12))
p<-paircells31();q<-ref_pairs31();stopifnot(nrow(p)==112,setequal(keys(p,names(q)),keys(q,names(q))))
rt<-ref_trees31();t<-trees31();l<-leaves31();stopifnot(nrow(t)==37,setequal(keys(t,names(t)),keys(rt$trees,names(t))),setequal(keys(l,names(l)),keys(rt$leaves,names(l))))
# Hand-built adaptive example: asking q01, then q02 only on N,
# avoids redundant query cost on Y while retaining the second split on N.
t<-data.frame(tree_id=c("stop","one","fixed","adaptive"),class=c("STOP","ONE","FIXED_TWO","ADAPTIVE"))
l<-data.frame(tree_id=c("stop",rep("one",2),rep("fixed",4),rep("adaptive",3)),path=c("ROOT","Y","N","YY","YN","NY","NN","Y","NY","NN"),depth=c(0,1,1,2,2,2,2,1,2,2),lower=c(.02,.006,.018,.006,.006,.004,.005,.006,.004,.005));l$upper<-l$lower
r<-valuetrees31(l,.001,t);stopifnot(near_ref(r$lower,c(.02,.019,.008,.007),1e-12),select31(r,"ADAPTIVE_UP_TO_TWO")$selected_tree=="adaptive",select31(r,"STATIC_UP_TO_TWO")$selected_tree=="fixed")
h<-threshold31(l,t,.02,.02,.018,.018);stopifnot(near_ref(h$threshold_lower,c(.0074995, .0074995),1e-12),near_ref(h$threshold_lower,h$threshold_upper,1e-12))
# Coordinate minima of a mixture can be strictly above a mixture of minima;
# the corresponding distress maximum is no greater than the mixture of maxima.
x<-c(1,0);y<-c(0,1);stopifnot(min(.5*x+.5*y)>.5*min(x)+.5*min(y),max(.5*x+.5*y)<.5*max(x)+.5*max(y))
loss<-rbind(c(0,1),c(1,0));lam<-pair_witness31(loss);stopifnot(near_ref(lam,c(.5,.5),1e-12),near_ref(max(loss%*%lam),ref_pair_opt31(loss),1e-12))
cat("II-M31 core rational geometry / adaptive path-cost / thresholds / conservative mixture / pair witness PASS\n")
