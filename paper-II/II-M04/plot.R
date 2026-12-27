args<-commandArgs(TRUE);out<-if(length(args))args[1] else "results-plots/II-M04-career.png"
dir.create(dirname(out),recursive=TRUE,showWarnings=FALSE)
e<-read.csv("expected/evaluation.csv");b<-read.csv("expected/bounds.csv");tr<-read.csv("expected/trajectory.csv")
png(out,width=1680,height=1380,res=145)
par(mfrow=c(2,2),mai=c(.94,1.17,.62,.22),mgp=c(3.1,.7,0),omi=c(.4,0,.6,0),las=1,cex=.91,family="sans")
cols<-c("#147D92","#C67B3B","#6C7986","#5C6EAE")
x<-e[e$H==12&e$world=="contraction"&e$initial=="U0",]
id<-c("fixed.search","fixed.search_more","fixed.evidence_search","fixed.inaccurate_search","fixed.learn_until_V","utility.contraction.all")
lab<-c("Passive","More search","Evidence","Inaccurate","Learn + evidence","Utility optimum")
x<-x[match(id,x$policy),]
par(mai=c(1.13,1.55,.62,.22))
barplot(rev(x$value),names.arg=rev(lab),horiz=TRUE,las=1,col=rev(c(rep("#81909C",3),"#C67B3B","#147D92","#147D92")),border=NA,
        xlim=c(0,3.55),main="A. Discounted career value",xlab="Normalized reward units",cex.names=.78)
par(mai=c(.94,1.17,.62,.22))
z<-tr[tr$H==12&tr$world=="contraction"&tr$initial=="U0",]
ids<-c("utility.contraction.all","employment.robust.all","fixed.evidence_search","utility.robust.all")
plot(0,0,type="n",xlim=c(0,12),ylim=c(0,.5),main="B. Employment trajectory",xlab="Period end",ylab="Employment probability",yaxt="n")
axis(2,at=seq(0,.5,.1),labels=paste0(seq(0,50,10),"%"));abline(h=seq(0,.5,.1),col="#E4E8EC")
for(i in seq_along(ids)){
  v<-z[z$policy==ids[i],];lines(c(0,v$t),c(0,v$employed_end),lwd=2.7,col=cols[i],type="o",pch=19,cex=.6)
}
legend("topleft",c("Known-world utility","Robust employment","Fixed evidence","Robust utility"),col=cols,lwd=2.5,bty="n",cex=.77)
z<-e[e$H==12&e$initial=="U0"&e$policy=="employment.robust.all",]
barplot(z$employed_end,names.arg=c("Stable","Contract","Weak","Distrust","Hard learn"),ylim=c(0,.8),col="#147D92",border=NA,yaxt="n",
        main="C. Robust employment, fixed-world tests",ylab="Terminal employment",cex.names=.75)
axis(2,at=seq(0,.8,.2),labels=paste0(seq(0,80,20),"%"));abline(h=z$rectangular_bound[1],lty=2,lwd=2,col="#C67B3B")
legend("topright","Switching-world bound",lty=2,lwd=2,col="#C67B3B",bty="n",cex=.76)
z<-b[b$H==12&b$initial=="U0",]
a<-c("utility.robust.all","utility.hard_learning.all","utility.contraction.all","employment.robust.all","fixed.learn_until_V")
z<-z[match(a,z$policy),]
plot(0,0,type="n",xlim=c(0,3.75),ylim=c(.8,1.55),xlab="Maximum fixed-world utility regret",ylab="Minimum fixed-world utility",main="D. Ambiguity and regret")
points(z$max_regret_utility,z$worst_fixed_value,pch=19,cex=1.6,col=c("#5C6EAE","#147D92","#147D92","#C67B3B","#6C7986"))
text(z$max_regret_utility[1:3],z$worst_fixed_value[1:3],c("Robust utility","Hard-learning policy","Contraction policy"),pos=c(2,4,4),cex=.77,offset=.6)
segments(z$max_regret_utility[4],z$worst_fixed_value[4],.70,1.078,col="#C67B3B",lwd=1.1)
segments(z$max_regret_utility[5],z$worst_fixed_value[5],.70,1.015,col="#6C7986",lwd=1.1)
text(.73,1.078,"Robust employment",adj=0,cex=.77)
text(.73,1.015,"Learn + evidence",adj=0,cex=.77)
mtext("II-M04 | Dynamic career entry under contraction",side=3,outer=TRUE,font=2,cex=1.4,line=.9)
mtext("Constructed scenarios, not estimates. H=12, initially unemployed and K=0. A/B: contraction.",side=1,outer=TRUE,line=.2,cex=.84)
dev.off()
