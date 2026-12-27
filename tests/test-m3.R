#!/usr/bin/env Rscript
for(f in c("R/model.R","R/pipeline.R","R/m2.R","R/m3.R")) source(f,encoding="UTF-8")
n <- 0L
check <- function(x,s) { if(!isTRUE(x)) stop("FAIL: ",s,call.=FALSE); n<<-n+1L }
near <- function(x,y,s) check(isTRUE(all.equal(x,y,tolerance=1e-10,check.attributes=FALSE)),s)
err <- function(expr,s) check(tryCatch({force(expr);FALSE},error=function(e) TRUE),s)
x <- load_m3(); check(nrow(x$design)==576,"factorial size"); check(nrow(x$evidence)==12 && nrow(x$context)==6,"rebuttal inventory")
near(m3_belman(x)$fraction,c(.25,370/1200,90/1200,440/1200,300/390),"selected denominator arithmetic")
# M2 correspondence: identical endpoints and tie when feedback disabled.
near(m3_visibility(c(2,1),c(1,2),c(TRUE,TRUE),0),c(2/3,1/3),"organic M2 witness")
near(m3_visibility(c(2,1),c(1,2),c(TRUE,TRUE),.5),c(.5,.5),"M2 tie")
near(m3_visibility(c(2,1),c(1,2),c(TRUE,TRUE),1),c(1/3,2/3),"paid M2 witness")
near(m3_visibility(c(2,1),c(1,2),c(FALSE,TRUE),.5),c(0,1),"suspended provider excluded")
near(m3_visibility(c(2,1),c(1,2),c(FALSE,FALSE),.5),c(0,0),"no eligible supply")
# Fixed one-agent tape: complete, place, collect exactly once.
p <- x$params; p$intake_months<-1; p$leads<-1; p$training_months<-1; p$low_budget_share<-0; p$ability_spread<-0
cell <- x$design[1,,drop=FALSE]; cell$paid_weight<-0; cell$royalty<-.25; cell$job_slots<-1; cell$dropout_hazard<-0; cell$audit<-0; cell$rep_feedback<-0
u <- m3_tape(p,1); u[,] <- 0; u[,"conduct"]<-.9; u[,"refund"]<-.9
r <- m3_simulate(x,cell,p,1,u,TRUE); z<-r$result; tr<-r$trace
check(z$enrolled==1 && z$placements==1 && z$dropouts==0 && z$completed==1,"one-agent path")
check(z$ongoing_at_intake==1 && sum(tr$active[tr$month==2])==0,"right censor/drain")
near(sum(tr$upfront),70000,"upfront once"); near(sum(tr$postpay),200000,"success fee once"); near(sum(tr$delivery),100000,"cost once")
near(sum(tr$royalty),67500,"royalty exact"); near(z$platform_receipts,147500,"platform receipts exact"); near(z$mentor_net,22500,"net cash exact"); near(z$net_diff,-122500,"provider net delta exact")
# Dropout and refund release stock, no success fee; refund reverses royalty.
c2 <- cell; c2$dropout_hazard<-.9; u2 <- u; u2[,"drop"]<-.01; u2[,"refund"]<-0
r2 <- m3_simulate(x,c2,p,1,u2,TRUE); check(r2$result$dropouts==1 && r2$result$placements==0 && r2$result$completed==0,"dropout is not completion")
near(sum(r2$trace$refund),70000,"refund exact"); near(sum(r2$trace$royalty),0,"royalty reversal")
c3<-cell; c3$job_slots<-0; r3<-m3_simulate(x,c3,p,1,u,TRUE); check(r3$result$placements==0 && r3$result$unmatched_qualified==1,"job cap")
# Detection and sanction specifically affect next admission; no risk presumed from delivery cost.
p2 <- p; p2$intake_months<-2; u3<-m3_tape(p2,2); u3[,]<-0; u3[,"refund"]<-.9; c4<-cell; c4$audit<-1
r4<-m3_simulate(x,c4,p2,2,u3,TRUE); check(r4$result$detected==2 && r4$result$placements==0,"detected candidates excluded")
t2<-r4$trace[r4$trace$month==2,]; check(t2$suspended[1]==1 && t2$enrolled[1]==0 && t2$enrolled[2]==1,"sanction changes admission")
r5<-m3_simulate(x,cell,p2,2,u3,TRUE); check(r5$result$detected==0,"zero audit")
# Affordability, no demand and domain guards.
p3<-p; p3$low_budget_share<-1; check(m3_simulate(x,cell,p3,1,u)$result$enrolled==0,"cannot buy beyond budget")
p3<-p; p3$leads<-0; check(m3_simulate(x,cell,p3,1)$result$enrolled==0,"no leads")
p3<-p; p3$training_months<-0; err(m3_simulate(x,cell,p3,1),"invalid duration")
c3<-cell; c3$dropout_hazard<-1; err(m3_simulate(x,c3,p,1),"invalid hazard")
u3<-u; u3[1,1]<-1; err(m3_simulate(x,cell,p,1,u3),"invalid tape")
# Runtime invariants reject semantic mutants, not just malformed input.
b<-x$m2$base$providers; bad<-tr; bad$active[1]<-0; err(m3_invariants(bad,p,cell,b),"stock mutant")
bad<-tr; bad$mentor_net[1]<-bad$mentor_net[1]+1; err(m3_invariants(bad,p,cell,b),"cash mutant")
bad<-tr; bad$placed[1]<-1; err(m3_invariants(bad,p,cell,b),"placement mutant")
bad<-tr; bad$royalty[1]<-bad$royalty[1]+1; err(m3_invariants(bad,p,cell,b),"royalty mutant")
set.seed(123); rng_before<-.Random.seed; tape1<-m3_tape(x$params,41); check(identical(rng_before,.Random.seed),"RNG state restored"); check(identical(tape1,m3_tape(x$params,41)),"tape replay"); check(!identical(tape1,m3_tape(x$params,42)),"different seeds")
a<-m3_simulate(x,x$design[1,],seed=41,keep_trace=TRUE); aa<-m3_simulate(x,x$design[1,],seed=41,keep_trace=TRUE); check(identical(a,aa),"full trace replay")
check(a$result$enrolled==a$result$completed+a$result$dropouts,"terminal conservation")
# Execute complete mini factorial including paired contrasts and sensitivity.
y<-x; y$params$intake_months<-3; y$params$leads<-20; y$params$replicates<-2
keep<-with(y$design,world_id=="incumbent" & paid_weight %in% c(0,1) & royalty==0 & job_slots==3 & dropout_hazard==.04 & rep_feedback==0 & conduct_world=="equal")
y$design<-y$design[keep,,drop=FALSE]; a<-run_m3_design(y); aa<-run_m3_design(y)
check(nrow(a$runs)==8 && identical(a,aa),"mini full factorial replay")
check(nrow(a$summary)==4*length(M3_METRICS),"cell summaries")
check(nrow(a$sensitivity)==length(M3_FACTORS)*length(M3_METRICS),"all sensitivity factors")
check(all(a$summary$replicates==2 & a$summary$mcse>=0),"MCSE and replication")
check(all(a$sensitivity$interpretation==M3_MARK),"scenario labels")
check(nrow(a$contrasts$paid)==2*length(M3_METRICS) && nrow(a$contrasts$audit)==2*length(M3_METRICS),"paired contrast coverage")
err(m3_paired(a$runs[-1,],"paid_weight",0,1),"missing paired seed rejected")
err(m3_summary(a$runs[-1,],c("cell_id",M3_FACTORS)),"incomplete replicate panel rejected")
q<-a$sensitivity[!is.na(a$sensitivity$total_order),]; check(all(q$first_order>=-1e-10 & q$total_order<=1+1e-10 & q$first_order<=q$total_order+1e-10),"sensitivity bounds")
out<-tempfile(); dir.create(out); writeLines("protected",file.path(out,"x")); err(write_m3(".",out,FALSE),"no overwrite"); unlink(out,recursive=TRUE)
cat("PASS:",n,"M3 assertions; synthetic dynamic model checks complete.\n")
