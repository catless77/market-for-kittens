options(warn=2)
args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"results";conf<-if(length(args)>1)args[2]else"config"
source("R/design.R");source("R/frontier.R")
d<-rd10(conf);P<-profiles9(d);SC<-scenarios9(d)
# Optional one scenario smoke; not canonical qualification.
if(length(args)>2)SC<-SC[SC$scenario==args[3],];gate9(nrow(SC)>0,"M10_SCENARIO")
Q<-queue_cache10();T<-list();E<-lapply(split(P,P$population),function(p)edges10(as.matrix(p[paste0("n_",CAT9)])))
G<-d$g$regime
for(si in seq_len(nrow(SC))){
  sc<-SC[si,];p<-P[P$population==sc$population,];M<-as.matrix(p[paste0("n_",CAT9)]);edge<-E[[sc$population]]
  for(wi in seq_len(nrow(d$worlds))){
    w<-d$worlds[wi,];term<-lapply(seq_along(G),function(k)term10(d,w,d$g[k,]))
    stat<-lapply(term,function(t)static10(M,sc,t,d$p,Q(t)))
    for(l in d$lambda){
      a<-lapply(seq_along(G),function(k)affine10(M,stat[[k]],term[[k]],d$p,retain10(d,l)))
      for(scope in c("all","truthful")){
        res<-block10(p,M,edge,a,G,scope,d$domain,d$samples)
        for(n in names(res)){
          z<-res[[n]];m<-nrow(z);z<-cbind(data.frame(scenario=rep(sc$scenario,m),world=rep(w$world,m),lambda=rep(l,m),scope=rep(scope,m)),z)
          T[[n]][[length(T[[n]])+1L]]<-z
        }
      }
    }
  }
  cat("solved",sc$scenario,"\n");flush.console()
}
T<-lapply(T,bind9);R<-lapply(SC$scenario,function(s){
  e<-T$equilibria[T$equilibria$scenario==s&T$equilibria$scope=="all",]
  robust10(e,NULL,s,d$worlds$world,d$lambda,d$domain)
})
T<-c(list(profiles=P[P$population%in%SC$population,],scenarios=SC),T,list(robust=bind9(R)))
T$frontiers<-frontier_summary10(T$robust,d$domain);T$contrasts<-contrasts10(T$samples,d$worlds$world)
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
for(n in names(T))write.csv(T[[n]],file.path(dest,paste0(n,".csv")),row.names=FALSE,na="NA")
cat("II-M10:",paste(names(T),vapply(T,nrow,integer(1)),collapse="; "),"\n")
