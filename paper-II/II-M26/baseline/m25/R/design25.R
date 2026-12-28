source("baseline/m24/R/design24.R")
source("baseline/m24/R/frontier24.R")
CL25<-c(CL24,"flex")
W25<-c(0,.75,6/7,1)
TH_BUDGET25<-3L;FR_BUDGET25<-4L
TH_TARGET25<-.05;FR_TARGET25<-.003
DELTA25<-.001
design25<-function(){
 z<-expand.grid(class=CL25,cash=2:6,support=c("nominal","joint"),stringsAsFactors=FALSE)
 z$context_id<-sprintf("b%02d",seq_len(nrow(z)));z$scenario<-SC23;z$H<-4;z$outside_reward<-.18;z$train_tokens<-2;z$bridge_net<-1;z$bridge_reward<-.12;z$cap<-.1
 z
}
seed25<-function(sp){
 D<-rd11("baseline/m24/expected","design");M<-rd11("baseline/m24/expected","master")
 # Environment sequences independent of candidate cash. Re-materialize
 # union of the exact prior cash 2/6 master rows by support, once.
 e<-unique(M$environment[M$context_id%in%D$context_id[D$support==sp]])
 gate9(length(e)>1&&all(sub("[|].*$","",e)%in%regset23(sp,regimes23())),"M25_SEED")
 e
}
risk25<-function(g,menu){
 if(menu!="flex")return(risk24(g,menu))
 w<-numeric(g$W*length(MET11));w[2*g$W+1L]<- -1
 p<-price11(g,w,menu);v<-eval11(g,p$choice,menu)
 active<-seq_len(nrow(g$N[[1]]))
 for(t in 1:g$H){z<-g$G[[t]];a<-p$choice[[t]][active];active<-z$e$target[z$e$a%in%a]}
 lo<-min(g$F[,3]);hi<-max(g$F[active,3])
 gate9(lo==hi&&near9(-p$value,lo,1e-12),"M25_FLEX_RISK")
 list(lower=lo,upper=hi,rules=v$rules,terminal_count=nrow(g$F),witness_leaves=length(active))
}
menu25<-function(k)if(k=="flex")"flex"else paste0("root_",k)
lambda25<-function(w)if(w==1)Inf else w/(1-w)
old_threshold25<-function(cash,sp){
 # Equal personal coordinates, scenario, path support, no regret, d10.
 if(sp!="nominal"||!cash%in%c(2,4,6))return(c(0,Inf))
 z<-rd11("baseline/m22/expected","tightened_thresholds")
 z<-z[z$J=="J3"&z$axis=="base"&z$cash==cash&z$path_set=="full",]
 gate9(nrow(z)==1&&z$outside_reward==.18&&z$train_tokens==2&&z$bridge_net==1&&z$bridge_reward==.12,"M25_OLD_THRESHOLD")
 c(z$lambda_lower,z$lambda_upper)
}
