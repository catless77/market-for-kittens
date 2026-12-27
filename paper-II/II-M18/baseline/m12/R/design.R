# Reuse unchanged, manifest-bound M11 core; do not modify predecessor files.
source("baseline/m11/R/design.R")
source("baseline/m11/R/tree.R")
source("baseline/m11/R/solve.R")
M12MODES<-c("none","probe_relative","free_relative")
read12<-function(){
  d<-read11("baseline/m11/config")
  D<-read.csv("config/design.csv",stringsAsFactors=FALSE,check.names=FALSE)
  gate9(identical(names(D),c("case_id","panel","scenario","cash","H","outside_reward","train_success","train_tokens","pass_scale","signal_accuracy","probe_fee")),"M12_DESIGN_SCHEMA")
  gate9(nrow(D)>0&&!anyDuplicated(D$case_id)&&!anyDuplicated(key9(D,setdiff(names(D),"case_id")))&&all(D$scenario%in%d$sc$scenario)&&all(D$panel%in%c("benchmark","factorial","horizon","information","fallback")),"M12_DESIGN")
  gate9(int9(D$cash)&&all(D$cash<=7)&&all(D$H%in%3:5)&&int9(D$train_tokens)&&all(D$train_tokens>=1&D$train_tokens<=3)&&
    prob9(D$train_success)&&prob9(D$signal_accuracy)&&all(D$signal_accuracy>=.5)&&all(D$pass_scale%in%c(.75,1))&&
    nonneg9(D$outside_reward)&&all(D$outside_reward<=.36+1e-12)&&nonneg9(D$probe_fee)&&all(D$probe_fee<=.1),"M12_PARAMETER_DOMAIN")
  list(d=d,D=D)
}
params12<-function(d,ca){
  # Exactly these six dynamics change; all other source values are fixed.
  for(k in c("H","outside_reward","train_success","train_tokens","signal_accuracy","probe_fee"))d$dyn[[k]]<-ca[[k]]
  d
}
modes12<-function(ca)if(ca$panel=="information")M12MODES else "none"
menus12<-function(ca,mode)if(mode=="none"&&ca$panel%in%c("benchmark","factorial","horizon"))MENUS11 else c("full","full_no_exit")
# Apply pass contraction to all categories. One quarter of lost pass mass
# becomes flagged rejection; the remaining three quarters unflagged rejection.
# Recompute the exact random queue for every tagged profile; no adjustment
# to strategic source selection or rival counts.
stress12<-function(d,B,scale){
  if(scale==1)return(B$kernels)
  Q<-cache11();z<-list()
  for(i in seq_len(nrow(B$worlds))){
    w<-B$worlds[i,];sc<-d$sc[d$sc$scenario==w$scenario,]
    g<-d$g[d$g$regime==w$source_regime,]
    trm<-terms11(d,d$worlds[d$worlds$world==w$source_world,],g)
    lost<-(1-scale)*trm$pass;trm$pass<-trm$pass*scale;trm$flag<-trm$flag+.25*lost
    gate9(prob9(trm$pass)&&prob9(trm$flag)&&all(trm$pass+trm$flag<=1+1e-12),"M12_SCREEN_MASS")
    rival<-as.numeric(w[paste0("r_",C11)]);q<-Q(trm)
    for(a in c(2,3,6,7)){
      nn<-rival;nn[a]<-nn[a]+1;ans<-queue_row11(nn,sc,trm,d$p,q);k<-match(a,ACTIVE9);den<-nn[a]
      pr<-ans$H[k]/den;fl<-ans$F[k]/den
      gate9(pr>=0&&fl>=0&&pr+fl<=1+1e-12,"M12_TAG_MASS")
      z[[length(z)+1L]]<-data.frame(scenario=w$scenario,environment=w$environment,skill=TYPE9[a],
        action=if(ACT9[a]=="basic")"basic"else"evidence",hire=pr,flag=fl,reject=1-pr-fl,retain=d$retain[match(TYPE9[a],c("L","H"))],
        screen=ans$S[k]/den,slots=ans$slots,applications=ans$apps,intake=ans$intake)
    }
  }
  bind9(z)
}
bank12<-function(d){
  B<-bank11(d)
  parts<-lapply(c(.75,1),function(s)cbind(pass_scale=s,stress12(d,B,s)))
  list(base=B,kernels=bind9(parts),by_scale=setNames(lapply(parts,function(x)x[setdiff(names(x),"pass_scale")]),c("0.75","1")))
}
context12<-function(B,ca){z<-B$base;z$kernels<-B$by_scale[[as.character(ca$pass_scale)]];z}
prefix12<-function(ca)ca[c("case_id","scenario","cash")]
