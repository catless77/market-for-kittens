options(warn=2)
source("R/design33.R");source("R/prob33.R");source("tests/reference33.R")
g<-geometry33();r<-ref_geom33(g$vertices);stopifnot(nrow(g$vertices)==202,nrow(r)==828,setequal(keys(g$cells,names(r)),keys(r,names(r))))
# At delta=1 each reported cell includes its entire original root set.
for(c in unique(g$cells$cell_id)){
 v<-cell_weights33(c,1);p<-cell_parts33(c)$pid;z<-vertices31();z<-as.matrix(z[seq_len(if(p=="p01")4 else 8),paste0("weight_",min27)])
 stopifnot(all(apply(z,1,function(a)any(apply(v,1,function(b)near_ref(a,b,1e-10))))))
}
for(i in which(g$vertices$source=="NEW")){
 a<-g$vertices[i,];q<-decomp33(a);v<-as.matrix(g$vertices[match(q$parent,g$vertices$objective_id),paste0("weight_",min27)])
 stopifnot(near_ref(as.numeric(crossprod(q$lambda,v)),weights30(a),1e-10),abs(sum(q$lambda)-1)<1e-12)
}
# Guard LP: exact kink at 1/2 vs endpoints; slope flat endpoint.
z<-edge33(c(0,1),c(1,-1));stopifnot(near_ref(unname(z),c(.5,.5),1e-9))
z<-edge33(c(2,1),c(1,0));stopifnot(z["theta"]==0&&z["upper"]==2)
# Hand-constructed loss matrices, one honest leaf decisive. Contamination
# must include the truthful path and arbitrary cheaper/more expensive path.
l<-data.frame(path=c("Y","N"),lower=c(.01,.02),upper=c(.01,.02))
r<-list(rows=data.frame(truth=c(1,1,2,2),corrupt=c(1,2,1,2),vertex=1:4),honest=cbind(c(.01,.01,.02,.02),rep(.03,4),rep(.04,4)),bad=cbind(c(.01,.03,.05,.02),rep(.03,4),rep(.04,4)))
o<-prob_tree33(l,r,.04,.04,c(.001,.002),.25);stopifnot(o$source=="GUARDED",o$lower<=o$upper,near_ref(c(o$lower_cell,o$lower_root),c(.022,.01125),1e-12))
z<-prob_tree33(l,r,.04,.04,c(.001,.002),1);stopifnot(near_ref(c(z$lower,z$upper),c(.042,.042),1e-12))
cat("II-M33 independent geometry / convex witness / guarded kink / contamination endpoints PASS\n")
