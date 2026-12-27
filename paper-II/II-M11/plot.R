args<-commandArgs(TRUE);d<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M11-dynamic.png"
s<-read.csv(file.path(d,"solutions.csv"));c<-read.csv(file.path(d,"comparison.csv"));f<-s[s$information=="none",]
dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1440,height=1000,res=130)
par(mfrow=c(2,2),mar=c(5,5,4,1),oma=c(2,0,3,0),las=1,cex=.9)
blue<-"#2166ac";gold<-"#b97719";green<-"#28816b";gray<-"#c0c6ce"
menus<-c("basic","evidence","full","full_no_exit")
n<-sapply(menus,function(m)sum(f$menu==m&f$objective=="mandate"&f$status=="OPTIMAL_CERTIFIED"))
b<-barplot(n,names.arg=c("Basic","Evidence","Full","No exit"),col=c(gray,blue,green,gold),ylim=c(0,51),ylab="Feasible cases / 51",main="A. Career mandate",border=NA);text(b,n+2,n)
x<-f[f$scenario=="high_heavy_J2_B26"&f$objective=="mandate",]
plot(c(0,6),c(0,.95),type="n",xlab="Initial cash tokens",ylab="Minimum common violation",main="B. Liquidity and feasible entry");abline(h=0,lty=3)
for(i in seq_along(menus)){a<-x[x$menu==menus[i],];lines(a$cash,a$min_violation,type="b",col=c(gray,blue,green,gold)[i],pch=c(1,2,16,5)[i],lty=c(1,2,1,3)[i],lwd=2)}
legend("topright",c("Basic","Evidence","Full","No exit"),col=c(gray,blue,green,gold),pch=c(1,2,16,5),lty=c(1,2,1,3),bty="n",cex=.8)
a<-f[f$menu=="full"&f$objective=="maximin",];b<-f[f$menu=="full_no_exit"&f$objective=="maximin",];b<-b[match(paste(a$scenario,a$cash),paste(b$scenario,b$cash)),]
plot(a$lower-b$lower,a$cash,pch=19,col=adjustcolor(blue,.55),xlab="Maximin utility gain from outside option",ylab="Initial cash tokens",main="C. Fallback value",xlim=c(0,1.25));abline(v=0,lty=3)
a<-c[c$axis=="information"&c$from=="none"&c$to=="free_relative"&c$objective=="minimax_regret",]
v<-sapply(c("full","full_no_exit"),function(m)sum(a$fixed==m&!is.na(a$value_gain)&a$value_gain>1e-7))
z<-barplot(v,names.arg=c("With exit","No exit"),col=c(blue,gold),ylim=c(0,51),ylab="Cases with lower worst regret / 51",main="D. Free informative signal",border=NA);text(z,v+2,v)
mtext("II-M11  |  Dynamic career entry under ambiguity",outer=TRUE,side=3,line=1,font=2,cex=1.35)
mtext("All numbers are constructed-model results; not empirical labor-market predictions.",outer=TRUE,side=1,line=.5,cex=.85)
dev.off()
