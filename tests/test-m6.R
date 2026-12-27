source("R/m5.R",encoding="UTF-8")
source(Sys.getenv("M6_CODE","R/m6.R"),encoding="UTF-8")
n<-0L
check<-function(x,label){n<<-n+1L;if(!isTRUE(x))stop(paste("FAIL M6:",label),call.=FALSE)}
eq<-function(x,y)isTRUE(all.equal(x,y,tolerance=1e-8,check.attributes=FALSE))
cfg<-m6_config()
check(nrow(cfg$grid)==99 && sum(cfg$grid$design=="factorial")==96,"complete assumption grid")
check(!anyDuplicated(m6_key(cfg$grid,M6_AXES)),"unique assumption combination")
g<-function(fixed="matched",post="unrestricted",cost="parity",loss="none",reference="point") {
  data.frame(fixed=fixed,post=post,cost=cost,loss=loss,reference=reference)
}
z<-function(F=100,A=200,C=100,D=80,r=.1,defined=TRUE) {
  data.frame(F=if(defined)F else NA_real_,A=if(defined)A else NA_real_,C=if(defined)C else NA_real_,D=if(defined)D else NA_real_,
    V=if(defined)F+C else NA_real_,royalty=r,q0=if(defined&&A>0)C/A else NA_real_,defined=defined)
}
p<-function(...)m6_pars(cfg,g(...))
bb<-function(...)m6_bounds(z(),p(...))
a<-bb()
check(eq(a$pair$G_W$lo,-90)&&eq(a$pair$G_W$hi,90),"unrestricted collection endpoints")
check(eq(a$pair$B_G$lo,-180)&&eq(a$pair$B_G$hi,180),"B-G common exposure")
check(eq(a$abs_lo[,"W"],100)&&eq(a$abs_hi[,"W"],100),"reference contribution identity")
a<-bb(post="no_advantage")
check(eq(a$pair$G_W$lo,-90)&&eq(a$pair$G_W$hi,0),"no advantage weak boundary")
a<-bb(post="no_advantage",reference="flex")
check(eq(a$pair$G_W$hi,0)&&eq(a$pair$B_W$hi,0)&&eq(a$pair$G_W$lo,-108),"ordered flex shared fraction upper")
a<-bb(reference="flex")
check(eq(a$pair$G_W$lo,-108)&&eq(a$pair$G_W$hi,108),"parity flex no delta cost")
a<-bb(post="no_advantage",loss="material_floor",reference="flex")
check(eq(a$pair$G_W$hi,-20)&&eq(a$pair$B_W$hi,-50),"incremental loss reduces contribution")
check(eq(a$pair$G_W$lo,-208),"loss floor and ceiling signs")
a<-bb(post="no_advantage",cost="ordered_savings")
check(eq(a$pair$G_W$hi,28)&&eq(a$pair$B_W$hi,60),"directional cost savings not guaranteed rank")
check(eq(m6_floor(a$pair$B_W$pre_hi,200)$fraction,.3),"governance required fraction")
a<-bb(post="no_advantage",cost="reverse_order")
check(eq(a$pair$B_W$hi,-20),"reverse cost hypothesis retained")
a<-m6_bounds(z(A=0,C=0),p())
check(eq(a$pair$G_W$lo,0)&&eq(a$pair$G_W$hi,0),"zero assessed exposure no monetary post effect")
check(is.infinite(m6_floor(10,0)$fraction),"positive saving at zero gross no finite fraction")
check(m6_floor(-10,0)$fraction==0&&m6_floor(0,0)$fraction==0,"zero gross no required loss")
check(m6_sign(0,0)=="tie"&&m6_sign(-1,0)=="weak_negative"&&m6_sign(0,1)=="weak_positive","ties not strict")
check(m6_sign(-1,1)=="ambiguous"&&m6_sign(1,2)=="strict_positive"&&m6_sign(-2,-1)=="strict_negative","sign classification")
check(m6_sign(1,2,5,6)=="incomplete"&&m6_sign(NA,NA,0,6)=="undefined","undefined not promoted")
a<-m6_bounds(z(defined=FALSE),p())
check(all(is.na(a$abs_lo))&&is.na(a$pair$G_W$hi),"undefined engagement propagated")
h<-m6_reduce(c(3,2,4,0,1,6),c(4,5,7,9,2,6))
check(h$lower==0&&h$upper==9&&h$lower_seed==270504&&h$upper_seed==270504,"finite hull attained witnesses")
check(eq(h$mean_seed_lower,16/6)&&eq(h$mean_seed_upper,33/6),"seed mean endpoints")
h<-m6_reduce(c(NA,-2,3,NA,1,0),c(NA,-1,5,NA,4,3))
check(h$defined_seeds==4&&h$status=="incomplete"&&h$lower== -2&&h$upper==5,"incomplete hull status")
h<-m6_reduce(rep(NA_real_,6),rep(NA_real_,6))
check(h$defined_seeds==0&&h$status=="undefined"&&is.na(h$lower_seed),"all undefined no witness")
h<-m6_reduce(rep(0,6),c(0,0,Inf,0,0,0))
check(is.infinite(h$upper)&&h$upper_seed==270503,"infinite burden witness")
# Independent vertex enumeration by component, INCLUDING all vertices of ordered q and shared k.
# Separate component minima/maxima sum exactly because the parameter blocks are Cartesian.
vertices <- function(l,h) as.matrix(expand.grid(lapply(1:3,function(j)unique(c(l[j],h[j]))),KEEP.OUT.ATTRS=FALSE))
vertex_oracle<-function(z,p,pair) {
  L<-m6_limits(z,p); i<-match(pair[1],c("W","G","B"));j<-match(pair[2],c("W","G","B"))
  F<-vertices(L$fl[1,],L$fh[1,]); Q<-vertices(L$ql[1,],L$qh[1,])
  if(L$ordered) Q<-do.call(rbind,lapply(unique(c(L$ql[1,"W"],L$qh[1,"W"])),function(w)as.matrix(expand.grid(W=w,G=c(0,w),B=c(0,w)))))
  K<-if(L$coupled)rbind(rep(L$kl[1,"W"],3),rep(L$kh[1,"W"],3)) else vertices(L$kl[1,],L$kh[1,])
  E<-vertices(L$ll[1,],L$lh[1,])
  terms<-list((1-z$royalty)*z$F*(F[,i]-F[,j]),(1-z$royalty)*z$A*(Q[,i]-Q[,j]),-z$D*(K[,i]-K[,j]),-z$V*(E[,i]-E[,j]))
  c(sum(vapply(terms,min,numeric(1))),sum(vapply(terms,max,numeric(1))))
}
fixtures<-list(z(),z(F=0,A=100,C=0,D=100,r=0),z(F=0,A=0,C=0,D=100,r=.25),z(F=400,A=100,C=100,D=10,r=.25),z(F=2,A=3,C=1,D=0,r=1),z(F=111,A=177,C=126,D=94,r=.13))
for(s in fixtures)for(i in seq_len(nrow(cfg$grid))) {
  q<-m6_pars(cfg,cfg$grid[i,]);ans<-m6_bounds(s,q); L<-ans$limits
  for(nm in names(M6_PAIRS)){
    pair<-M6_PAIRS[[nm]];res<-ans$pair[[nm]]
    check(eq(c(res$lo,res$hi),vertex_oracle(s,q,pair)),"independent component vertex extrema")
    for(upper in c(FALSE,TRUE)) {
      w<-m6_witness(s,q,pair,upper)
      check(eq(w$difference,if(upper)res$hi else res$lo),"feasible endpoint witness")
      for(name in c("f","q","k","ell")) {
        k<-if(name=="ell")"l" else name
        check(all(w[[name]]>=L[[paste0(k,"l")]][1,]-1e-9&w[[name]]<=L[[paste0(k,"h")]][1,]+1e-9),"witness in declared interval")
      }
      if(L$ordered)check(all(w$q[c("G","B")]<=w$q["W"]+1e-9),"ordered witness constraint")
      if(L$coupled)check(length(unique(w$k))==1,"shared-cost witness constraint")
    }
    # Absolute intervals are valid outer bounds on paired differences (pairing can narrow them).
    check(res$lo>=ans$abs_lo[,pair[1]]-ans$abs_hi[,pair[2]]-1e-7&&res$hi<=ans$abs_hi[,pair[1]]-ans$abs_lo[,pair[2]]+1e-7,"paired not wider than independent absolute hull")
  }
}
# Same fixed reference and ordered post. A stronger floor can never increase upper advantage.
for(post in c("unrestricted","no_advantage"))for(cost in c("parity","overlap","ordered_savings"))for(ref in c("point","flex")){
  lapply(c("G_W","B_W"),function(pair){
    vals<-vapply(c("none","zero_floor","material_floor","higher_floor"),function(loss)bb(post=post,cost=cost,loss=loss,reference=ref)$pair[[pair]]$hi,numeric(1))
    check(all(diff(vals)<=M6_TOL),"increasing loss floor cannot increase upper advantage")
  })
}
# Tiny exact same-world preference example. H is uniformly weak best but not strict in tie.
mr<-data.frame(regime=1,market="X",scope="all",contrast=c("G_W","B_W","B_G"),defined_worlds=6,total_worlds=6,lower=c(-10,-20,-30),upper=c(0,-1,10))
pr<-m6_preference(mr);w<-pr[pr$practice=="W",]
check(w$uniform_weak_best&&!w$uniform_strict_best&&w$max_regret==0,"weak best with tie not strict")
check(pr$max_regret[pr$practice=="B"]==30,"worst pairwise regret")
# Finite design with all actual factor levels but analytic response from one M5 factor.
m<-m5_grid();rg<-cfg$grid[cfg$grid$design=="factorial",]
d<-expand.grid(cell=m$cell,regime=rg$regime,KEEP.OUT.ATTRS=FALSE)
d$scope<-"main";d$market<-"X";d$contrast<-"G_W";d$defined_seeds<-6
d$lower<-m$demand[match(d$cell,m$cell)];d$upper<-d$lower+1
sn<-m6_sens(d,m,cfg$grid)
ss<-sn[sn$endpoint=="lower",]
check(eq(ss$first_order[ss$factor=="M5_demand"],1)&&eq(ss$total_order[ss$factor=="M5_demand"],1),"finite design analytic main factor")
check(all(abs(ss$first_order[ss$factor!="M5_demand"])<1e-10)&&all(abs(ss$total_order[ss$factor!="M5_demand"])<1e-10),"irrelevant factors zero")
check(all(sn$status[sn$endpoint=="width"]=="undefined_constant"),"constant sensitivity not fabricated")
cat("PASS:",n,"M6 conditional-bound, vertex, witness and sensitivity assertions\n")
