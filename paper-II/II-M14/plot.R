args<-commandArgs(TRUE);d<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M14-frontiers.png"
r<-function(n)read.csv(file.path(d,paste0(n,".csv")),stringsAsFactors=FALSE)
S<-r("solutions");F<-r("feasibility_counts");E<-r("envelope");T<-r("tradeoffs")
dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1680,height=1160,res=140)
par(mfrow=c(2,2),mar=c(5,5,4.2,1.4),oma=c(2.4,0,3.8,0),las=1,cex=.91)
navy<-"#245aa4";teal<-"#128471";gold<-"#b97719";gray<-"#8d98a9";red<-"#ab4650"
menus<-c("basic","evidence","full","full_no_exit")
n<-sapply(menus,function(m)sapply(c(.05,.15,.25),function(f)F$feasible[F$menu==m&F$cap==0&F$floor==f]))
b<-barplot(n,beside=TRUE,names.arg=c("Basic","Evidence","Full + skill","No exit"),col=c(gray,navy,teal),ylim=c(0,37),border=NA,ylab="Feasible contexts / 30",main="A. Employment targets at zero distress",cex.names=.88)
text(b,n+.9,n,cex=.84);legend("topright",c("5%","15%","25%"),fill=c(gray,navy,teal),bty="n",horiz=TRUE,cex=.85)
a<-E[E$group=="hidden"&E$menu=="full"&E$context_id%in%c("j025","j029","j027"),]
plot(NA,xlim=c(0,100),ylim=c(0,20),xlab="Allowed probability of ever-distress (%)",ylab="Max guaranteed employment (%)",main="B. Employment vs. distress frontiers")
ids<-c("j025","j029","j027");cs<-c(navy,gold,teal)
for(i in seq_along(ids)){
  v<-a[a$context_id==ids[i],];v<-v[order(v$cap),]
  polygon(c(v$cap,rev(v$cap))*100,c(v$lower,rev(v$upper))*100,col=adjustcolor(cs[i],alpha.f=.2),border=NA)
  lines(v$cap*100,v$lower*100,col=cs[i],lwd=2.2);lines(v$cap*100,v$upper*100,col=cs[i],lty=3,lwd=1.3)
}
abline(h=15,lty=2,col=gray);legend("bottomright",c("Low-heavy J1","High-heavy J2","Low-heavy J3"),col=cs,lwd=2,bty="n",cex=.84)
mtext("Central contexts, cash = 4; lower/upper certificates",side=3,line=.1,cex=.75)
a<-S[S$context_id=="j030"&S$group=="hidden"&S$menu=="full"&S$cap==0&S$objective%in%c("utility","regret"),]
u<-a[a$objective=="utility",];v<-a[a$objective=="regret",]
plot(u$floor*100,u$utility,type="b",pch=19,lwd=2.3,col=navy,xlim=c(0,15),ylim=c(0,.60),xlab="Required employment (%)",ylab="Utility units",main="C. The cost of the employment mandate")
lines(v$floor*100,v$regret,type="b",pch=17,lwd=2.3,col=red)
legend("topright",c("Max guaranteed utility","Min worst regret"),col=c(navy,red),lwd=2,pch=c(19,17),bty="n",cex=.84)
mtext("High-heavy J2, cash = 6; tested floors, zero distress",side=3,line=.1,cex=.75)
j<-T[T$context_id=="j009"&T$group=="hidden"&T$menu=="full"&T$cap==0&T$floor==0,]
v<-rbind(c(j$utility_opt,j$regret_at_utility_opt),c(j$utility_at_regret_opt,j$regret_opt))
b<-barplot(v,beside=TRUE,names.arg=c("Guaranteed utility","Worst regret"),ylim=c(0,.30),col=c(navy,gold),border=NA,ylab="Utility units",main="D. Utility vs regret: different objectives",cex.names=.9)
text(b,v+.009,sprintf("%.3f",v),cex=.86);legend("topright",c("Utility optimum","Regret optimum"),fill=c(navy,gold),bty="n",cex=.84)
mtext("High-heavy J2, cash = 4; zero distress",side=3,line=.1,cex=.75)
mtext("II-M14  |  Robust career-entry decision frontiers",outer=TRUE,side=3,line=1.5,font=2,cex=1.35)
mtext("Constructed finite model; counts are design contexts, not observed workers. Terminal employment and ever-distress over four periods.",outer=TRUE,side=1,line=.65,cex=.81)
dev.off()
