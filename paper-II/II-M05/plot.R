args<-commandArgs(TRUE);out<-if(length(args))args[1] else "results-plots/II-M05-runway.png"
dir.create(dirname(out),recursive=TRUE,showWarnings=FALSE)
e<-read.csv("expected/evaluation.csv");f<-read.csv("expected/frontier.csv");i<-read.csv("expected/information.csv");m<-read.csv("expected/mandates.csv")
png(out,width=1680,height=1380,res=145)
par(mfrow=c(2,2),mai=c(.94,1.08,.62,.22),mgp=c(3.0,.7,0),omi=c(.4,0,.6,0),las=1,cex=.91,family="sans")
cols<-c("#147D92","#C67B3B","#5C6EAE")
z<-e[e$pair=="matched"&e$H==6&e$prior_left==.5&e$initial=="U0"&e$mode=="adaptive",]
show<-c("u.truthful","employment.truthful","employment_safe.truthful")
lab<-c("Utility","Employment","Employment - distress")
plot(0,0,type="n",xlim=c(3.6,12.4),ylim=c(0,.27),xaxt="n",yaxt="n",main="A. Runway and terminal employment",xlab="Initial liquid tokens",ylab="Employment probability")
axis(1,at=c(4,8,12));axis(2,at=seq(0,.25,.05),labels=paste0(seq(0,25,5),"%"));abline(h=seq(0,.25,.05),col="#E4E8EC")
for(j in seq_along(show)){r<-z[z$policy==show[j],];lines(r$cash,r$employment,type="o",pch=19,lwd=2.5,col=cols[j])}
legend("topleft",lab,col=cols,lwd=2.5,bty="n",cex=.76)
plot(0,0,type="n",xlim=c(3.6,12.4),ylim=c(0,1),xaxt="n",yaxt="n",main="B. Runway and liquidity distress",xlab="Initial liquid tokens",ylab="Distress probability")
axis(1,at=c(4,8,12));axis(2,at=seq(0,1,.25),labels=paste0(seq(0,100,25),"%"));abline(h=seq(0,1,.25),col="#E4E8EC")
for(j in seq_along(show)){r<-z[z$policy==show[j],];lines(r$cash,r$distress,type="o",pch=19,lwd=2.5,col=cols[j])}
legend("topright",lab,col=cols,lwd=2.5,bty="n",cex=.76)
z<-f[f$pair=="matched"&f$H==6&f$prior_left==.5&f$initial=="U0"&f$cash==8&f$menu=="truthful",]
# Equivalent policy aliases may share a point; paint unique points, no line implies no interpolation.
z<-unique(round(z[,c("utility","employment","distress")],10))
ptcols<-ifelse(z$distress<1e-9,"#147D92",ifelse(z$distress<=.5,"#5C6EAE","#C67B3B"))
plot(z$employment,z$utility,xlim=c(0,.13),ylim=c(-.48,.9),pch=19,cex=1.5,col=ptcols,xaxt="n",
     xlab="Terminal employment",ylab="Normalized utility",main="C. Restricted menu: eight-token runway")
axis(1,at=seq(0,.12,.03),labels=paste0(seq(0,12,3),"%"));abline(h=0,col="#E4E8EC")
legend("bottomleft",c("Zero distress","Distress <=50%","Distress >50%"),pch=19,col=cols[c(1,3,2)],bty="n",cex=.76)
# Show the same objective and case for the information gap.
r<-i[i$pair=="stress"&i$H==4&i$cash==8&i$initial=="U1"&i$prior_left==.5&i$policy=="u_e8.truthful",]
v<-as.numeric(r[c("frozen","adaptive","perfect")])
bp<-barplot(v,names.arg=c("Frozen","Adaptive","Perfect info"),ylim=c(0,3.2),col=c("#6C7986","#147D92","#5C6EAE"),border=NA,
        ylab="Weighted score",main="D. Persistent-world information benchmark")
text(bp,v+.07,sprintf("%.3f",v),cex=.82)
mtext("Stress pair, H=4, U1, c=8, weights (1,8,0)",side=3,line=.1,cex=.72)
mtext("II-M05 | Career entry with finite runway and hidden market state",side=3,outer=TRUE,font=2,cex=1.34,line=.9)
mtext("Constructed data, not estimates. Lines connect grid points. A-C: matched pair, H=6, U0, prior .50.",side=1,outer=TRUE,line=.2,cex=.83)
dev.off()
