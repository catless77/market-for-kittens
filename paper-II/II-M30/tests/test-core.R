options(warn=2)
source("R/design30.R");source("R/solve30.R");source("tests/reference30.R")
V<-vertices30();R<-ref_vertices30();gate9(near9(as.matrix(V[names(R)[-1]]),as.matrix(R[-1]),1e-12),"M30_VERTEX")
C<-cells30();RC<-ref_cells30();gate9(setequal(keys(C,names(C)),keys(RC,names(RC)))&&nrow(C)==nrow(RC),"M30_CELL")
# Verify analytic halfspace filters and the exact boundary overlap.
for(p in PREF28)for(q in questions30()$question_id[questions30()[[p]]]){
 z<-C[C$preference_id==p&C$question_id==q,];a<-z$objective_id[z$answer=="Y"];b<-z$objective_id[z$answer=="N"]
 v<-V[match(unique(c(a,b)),V$objective_id),]
 h<-switch(q,q01=v$weight_E-v$weight_J,q02=v$weight_C-v$weight_T,q03=v$w-13/14)
 gate9(setequal(a,v$objective_id[h>=-1e-12])&&setequal(b,v$objective_id[h<=1e-12]),"M30_HALFSPACE")
 gate9(setequal(intersect(a,b),v$objective_id[abs(h)<1e-12]),"M30_BOUNDARY")
}
# Toy two-objective problem, both pure alternatives achieve 1 in
# their own objective and 0 in the other. Root minimax regret 1/2.
# Ask which objective has higher weight; choose the corresponding pure rule.
for(a in seq(0,1,by=1/120)){
 v<-function(w)pmax(w,1-w)-(w*a+(1-w)*(1-a))
 gate9(abs(max(v(0),v(1))-max(v(seq(0,1,length.out=101))))<1e-12,"M30_VERTEX_TOY")
}
# In fact the posterior worst regret for the binary split is zero:
# midpoint is indifferent, choose the favored pure alternative.
v<-function(w,a)max(w,1-w)-(w*a+(1-w)*(1-a))
gate9(max(v(0,.5),v(1,.5))==.5&&max(v(.5,1),v(1,1))==0&&max(v(0,0),v(.5,0))==0,"M30_EXACT_TOY")
# Verify uniform path utility lower bound and nonnegative t constraint.
d<-read11("baseline/m11/config");a<-d$dyn;B<-anchors28();D<-design27()
for(i in seq_len(nrow(D))){
 ca<-D[i,];basic<-d$a$effort[d$a$action=="basic"];ev<-d$slices$cost[1]
 rr<-c(a$wait_reward,a$train_reward,a$build_reward,a$wait_reward-basic,a$wait_reward-basic-d$p$worker_flag,a$wait_reward-ev,a$wait_reward-ev-d$p$worker_flag,a$stop_reward,ca$bridge_reward,-a$default_loss,d$p$wage,d$p$wage-d$p$worker_separation,ca$outside_reward,-a$distress_loss,-a$recovery_loss)
 terminal<-c(a$terminal_distress,a$terminal_outside,as.vector(outer(c(0,a$terminal_job),as.vector(outer(c(0,a$terminal_skill),c(0,a$terminal_evidence),"+")),"+")))
 min_path<-sum(a$discount^(0:(ca$H-1))*min(rr))+a$discount^ca$H*min(terminal);b<-target28(ca$context_id,"p02",B)
 gate9(min_path>=LOW11&&max(b$upper)+20/7<K28,"M30_OFFSET")
}
cat("II-M30 exact vertex/halfspace and boundary geometry, analytic regret fixture, utility offset PASS\n")
