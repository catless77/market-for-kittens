# Independent verifier, without source(), eval() or importing the generator.
args <- commandArgs(TRUE); stopifnot(length(args)==2L)
a <- read.csv(args[1],stringsAsFactors=FALSE); dir<-args[2]
A<-function(id){stopifnot(sum(a$id==id)==1);a$value[a$id==id]}
r<-function(n) read.csv(file.path(dir,paste0(n,".csv")),stringsAsFactors=FALSE)
ncheck<-0L
check<-function(x){stopifnot(isTRUE(x));ncheck<<-ncheck+1L}
eq<-function(x,y) check(isTRUE(all.equal(as.numeric(x),as.numeric(y),tolerance=1e-9)))
d<-r("rounding16"); check(nrow(d)==17L && !anyDuplicated(d))
# Independently enumerate formatting-compatible possibilities; no exact-half ties.
m<-4000:5000; p<-100*A("survey_yes")/m
z1<-m[sprintf("%.1f",p)=="66.2"]; z2<-m[trunc(p*10+1e-10)==662]
check(identical(z1,4260:4266));check(identical(z2,4257:4262))
check(identical(d$count[d$anchor=="P05"&d$rule=="nearest_half_up"],z1))
check(identical(d$count[d$anchor=="P05"&d$rule=="truncate"],z2))
k<-0:200; check(A("firm_n")==200)
# Exact half-up: at k=129 the percentage is 64.5, included; k=131 is 65.5, excluded.
check(identical(d$count[d$anchor=="P06"&d$rule=="nearest_half_up"],129:130))
check(identical(d$count[d$anchor=="P06"&d$rule=="truncate"],130:131))
f<-r("firm_rounding16");check(nrow(f)==1);eq(c(f$k_min,f$k_max,f$T,f$a,f$b,f$h),c(129,131,20000,5,500,7));eq(f$upper,917/20000);check(f$upper<.05 && 131*8/20000>=.05)
s<-r("participation16");check(nrow(s)==144 && !anyDuplicated(s[1:5]))
for(pair in list(c("coverage",.75,.9,1),c("response_floor",0,.5,.8,1),c("gamma",1,2,10),c("sensitivity_floor",.95,1),c("specificity_floor",.95,1))) check(setequal(s[[pair[1]]],as.numeric(pair[-1])))
# Verify extreme report mixtures, response probability feasibility, actual ratios,
# coverage transform, and endpoint inequalities independently.
rr<-range(A("survey_yes")/c(z1,z2))
for(i in seq_len(nrow(s))){
 d<-s[i,]; zl<-1-(1-rr[1])/d$specificity_floor; zh<-rr[2]/d$sensitivity_floor
 eq(c(d$z_lo,d$z_hi),c(zl,zh))
 eq(zl+(1-zl)*(1-d$specificity_floor),rr[1]);eq(zh*d$sensitivity_floor,rr[2])
 for(side in c("lo","hi")){
  z<-if(side=="lo")zl else zh; p<-d[[paste0("p_",side)]]
  # At least one of the two relevant sharp restrictions must bind.
  rho<-(z/(1-z))/(p/(1-p)); feas<-min(1,p/z,(1-p)/(1-z))
  check(rho>=1/d$gamma-1e-9 && rho<=d$gamma+1e-9 && feas>=d$response_floor-1e-9)
  alpha<-if(d$response_floor>0)d$response_floor else feas/2
  u1<-alpha*z/p;u0<-alpha*(1-z)/(1-p)
  check(u1>0 && u0>0 && u1<=1+1e-9 && u0<=1+1e-9)
  eq(p*u1+(1-p)*u0,alpha);eq(p*u1/alpha,z)
  boundratio<-if(side=="lo")d$gamma else 1/d$gamma
  boundmass<-if(side=="lo")d$response_floor*z else 1-d$response_floor*(1-z)
  check(abs(rho-boundratio)<1e-8 || abs(p-boundmass)<1e-8)
 }
 eq(c(d$lower,d$upper),c(d$coverage*d$p_lo,1-d$coverage*(1-d$p_hi)))
 check(d$strict_majority==(d$lower>.5+1e-12));check(d$strict_minority==(d$upper<.5-1e-12))
 eq(d$alpha_critical_only*d$coverage*zl,.5)
}
check(!any(s$strict_minority))
t<-r("truthful_skills16");check(nrow(t)==6&&!anyDuplicated(t[c("capacity","trained")]))
check(setequal(t$capacity,c(0,50,120)));check(setequal(t$trained,c(FALSE,TRUE)))
for(i in seq_len(nrow(t))){
 d<-t[i,]; M<-if(d$trained)60 else 30; O<-40
 eq(c(d$M,d$O),c(100,100));eq(c(d$qualified_m,d$qualified_o),c(M,O))
 eq(c(d$pass_m,d$pass_o),c(M/100,.4));eq(c(d$ret_m,d$ret_o),c(if(d$trained).85 else .7,.8))
 H<-min(d$capacity,M+O)
 # Independently allocate a deterministic expected number of hired slots by
 # qualifying group shares (proportional lottery), then retention.
 hm<-H*M/(M+O);ho<-H*O/(M+O)
 eq(d$hiring_factor,H/(M+O));eq(c(d$hires_m,d$hires_o),c(hm,ho));eq(d$total_hires,H)
 eq(c(d$retained_m,d$retained_o),c(hm*d$ret_m,ho*d$ret_o));eq(d$total_retained,hm*d$ret_m+ho*d$ret_o)
 check(d$total_retained<=H+1e-9 && d$hires_m<=M+1e-9 && d$hires_o<=O+1e-9)
}
g<-function(cap,train)t[t$capacity==cap&t$trained==train,]
check(g(50,TRUE)$hires_o<g(50,FALSE)$hires_o && g(50,TRUE)$total_retained>g(50,FALSE)$total_retained)
check(g(120,TRUE)$hires_o==g(120,FALSE)$hires_o && g(120,TRUE)$total_hires>g(120,FALSE)$total_hires)
check(all(t$total_hires[t$capacity==0]==0))
# Verify all manuscript bindings explicitly from independent calculations.
get<-function(c,a,G)s[s$coverage==c&s$response_floor==a&s$gamma==G&s$specificity_floor==1&s$sensitivity_floor==1,]
pct<-function(v)paste0(sprintf("%.2f",100*v),"\\%")
F<-function(v)sprintf("%.2f",v)
a10<-get(.75,0,10); a80<-get(1,.8,10)
expected<-c(RoundTrunc="4257--4262",RoundUnion="4257--4266",FirmTrunc="130--131",FirmCapUpperBoth="4.585\\%",
 SurveyStressLo=pct(a10$lower),SurveyStressHi=pct(a10$upper),SurveyResponseLo=pct(a80$lower),SurveyResponseHi=pct(a80$upper),
 ResponseNinety=pct(.5/(.9*rr[1])),TruthScarceBeforeM=F(50*30/70),TruthScarceAfterM="30.00",
 TruthScarceBeforeO=F(50*40/70),TruthScarceAfterO="20.00",TruthScarceBeforeR=F((.7*30+.8*40)*50/70),
 TruthScarceAfterR="41.50",TruthSlackBeforeR="53.00",TruthSlackAfterR="83.00")
b<-readLines(file.path(dir,"review16-values.tex"));check(length(b)==length(expected))
for(n in names(expected))check(any(b==paste0("\\newcommand{\\",n,"}{",expected[n],"}")))
cat("PASS:",ncheck,"independent M16 review checks\n")
