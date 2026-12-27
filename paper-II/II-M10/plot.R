args<-commandArgs(TRUE);out<-if(length(args))args[1]else"preview/II-M10-frontiers.png"
dir.create(dirname(out),recursive=TRUE,showWarnings=FALSE)
s<-read.csv("expected/samples.csv");f<-read.csv("expected/frontiers.csv");c<-read.csv("expected/contrasts.csv")
s<-s[s$scope=="all",];c<-c[c$scope=="all"&c$cost==.22,]
blue<-"#2275A8";green<-"#18826C";amber<-"#CA8B29";red<-"#AB4A46";grey<-"#7A8290"
png(out,width=1600,height=1120,res=140)
par(mfrow=c(2,2),mai=c(.9,.65,.55,.18),oma=c(3,0,3,0),bty="l",las=1,family="sans")
cost<-sort(unique(s$cost));a<-sapply(cost,function(x)colSums(s[s$cost==x,c("truthful_only","coexist","inaccurate_only","no_pure")]))
barplot(a,col=c(green,amber,red,grey),border=NA,names.arg=sprintf("%.2f",cost),ylim=c(0,550),xlab="Net truthful-evidence cost",ylab="Constructed cells (420 per cost)",main="A. Pure equilibrium classification")
legend("top",legend=c("Truthful only","Coexistence","Inaccurate only","No pure"),fill=c(green,amber,red,grey),bty="n",cex=.78,ncol=2)
g<-expand.grid(J=1:3,B=c(20,26),pop=c("low_heavy","high_heavy"),stringsAsFactors=FALSE);g$scenario<-paste(g$pop,paste0("J",g$J,"_B",g$B),sep="_");g$frontier<-f$prefix_end[match(g$scenario,f$scenario)]
plot(1:3,rep(0,3),type="n",ylim=c(.085,.102),xaxt="n",xlab="Vacancies",ylab="Upper cost frontier (excluded)",main="B. Truthful-only region over 35 conditions")
axis(1,1:3);abline(h=min(g$frontier),lty=3,col=grey)
for(i in c(20,26))for(p in c("low_heavy","high_heavy")){
  q<-g[g$B==i&g$pop==p,];lines(q$J,q$frontier,type="b",col=if(p=="low_heavy")blue else amber,pch=if(i==20)19 else 17,lty=if(i==20)1 else 2,lwd=2)
}
legend("topright",c("Low-heavy / 20","Low-heavy / 26","High-heavy / 20","High-heavy / 26"),col=c(blue,blue,amber,amber),pch=c(19,17,19,17),lty=c(1,2,1,2),bty="n",cex=.75,ncol=2)
w<-c("neutral_priority","equal_exposure","equal_intake","faster_strict","cheaper_strict","screen_parity")
lab<-c("Neutral priority","Equal exposure","Equal intake","Faster strict","Cheaper strict","Assessment parity")
m<-sapply(w,function(i)colSums(c[c$world==i,c("truthful_only_added","inaccurate_possible_removed","no_pure_added")]))
par(mai=c(.65,1.35,.55,.15))
barplot(m,horiz=TRUE,beside=TRUE,names.arg=lab,col=c(green,blue,grey),border=NA,xlim=c(0,24),xlab="Matched pairs (60 per design)",main="C. Intervention changes at cost 0.22",cex.names=.78)
legend("topright",c("Truthful-only added","Inaccurate possible removed","No-pure added"),fill=c(green,blue,grey),bty="n",cex=.72)
par(mai=c(.9,.65,.55,.18))
l<-sort(unique(s$lambda));z<-sapply(cost,function(x)sapply(l,function(y)sum(s$cost==x&s$lambda==y&s$planner_truthful==0)))
barplot(z,col=c(red,amber,"#B2B7C0","#8EABC1",blue),border=NA,names.arg=sprintf("%.2f",cost),ylim=c(0,45),xlab="Net truthful-evidence cost",ylab="Cells with no truthful planner optimum",main="D. Planner result under retention stress")
legend("topleft",c("Retention scale 0","0.5","1","1.5","2"),fill=c(red,amber,"#B2B7C0","#8EABC1",blue),bty="n",cex=.75,ncol=2)
mtext("II-M10 | Structural robustness of the finite hiring game",outer=TRUE,side=3,font=2,cex=1.35)
mtext("All inputs constructed. Counts are scenario cells, not market prevalence. No pure does not imply absence of mixed equilibria.",outer=TRUE,side=1,cex=.85)
dev.off()
