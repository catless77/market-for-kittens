args<-commandArgs(TRUE);d<-if(length(args))args[1]else"expected";out<-if(length(args)>1)args[2]else"preview/II-M15-timing.png"
r<-function(n)read.csv(file.path(d,paste0(n,".csv")),stringsAsFactors=FALSE)
S<-r("solutions");D<-r("demand");T<-r("transfer_comparison");O<-r("path_order")
dir.create(dirname(out),showWarnings=FALSE,recursive=TRUE)
png(out,width=1680,height=1160,res=140)
par(mfrow=c(2,2),mar=c(5,5,4.2,1.4),oma=c(2.4,0,3.8,0),las=1,cex=.91)
navy<-"#245aa4";teal<-"#128471";gold<-"#b97719";gray<-"#8d98a9";red<-"#ab4650";purple<-"#7356a5"
# Demand schedules shown as period values (not interpolation).
q<-D[D$scenario=="low_heavy_J3_B26",];paths<-c("flat","early","late_deep","middle","pulse");cs<-c(gray,navy,red,teal,gold)
plot(NA,xlim=c(1,4),ylim=c(0.7,3.6),xaxt="n",yaxt="n",xlab="Period",ylab="Vacancies",main="A. Five possible demand paths")
axis(1,at=1:4);axis(2,at=1:3)
for(i in seq_along(paths)){x<-q[q$path_id==paths[i],];lines(x$t,x$vacancies,col=cs[i],lwd=2.2,lty=i,pch=14+i,type="b",cex=.8)}
legend("bottomleft",c("Flat","Early","Late deep","Middle","Pulse"),col=cs,lty=1:5,lwd=2,pch=15:19,bty="n",cex=.77,ncol=2)
mtext("Illustrated at initial J=3; screening budget fixed",side=3,line=.1,cex=.75)
a<-S[S$objective=="mandate"&S$menu=="flex",]
n<-c(sum(a$information=="revealed"&a$group=="flat"&a$status=="OPTIMAL_CERTIFIED"),sum(a$information=="hidden"&a$status=="OPTIMAL_CERTIFIED"),sum(a$information=="current"&a$status=="OPTIMAL_CERTIFIED"),sum(T$objective=="mandate"&T$transfer_status=="REPLAYED"&T$classification!="TRANSFER_VIOLATES_CONSTRAINTS"))
b<-barplot(n,names.arg=c("Flat only","All paths\nhidden","Current J\nobserved","Flat policy\ntransferred"),col=c(gray,navy,teal,red),ylim=c(0,12),border=NA,ylab="Feasible contexts / 12",main="B. 15% employment / 10% distress mandate",cex.names=.88)
text(b,n+.5,n);mtext("Last bar: six available flat witnesses, none passes",side=3,line=.1,cex=.75)
a<-S[S$context_id=="k002"&S$information=="hidden"&S$objective=="employment_ten",]
names<-c("legacy","wait_first","prepare_first","enter_now","bridge_first","flex");v<-100*a$lower[match(names,a$menu)]
b<-barplot(v,names.arg=c("Legacy","Wait","Prepare","Enter","Bridge","Flexible"),col=c(gray,red,gold,navy,teal,purple),ylim=c(0,5.5),border=NA,ylab="Guaranteed terminal employment (%)",main="C. First-period choice with cash = 2",cex.names=.86)
text(b,v+.17,sprintf("%.2f",v),cex=.86);mtext("High-heavy J2; distress cap 10%, later decisions adaptive",side=3,line=.1,cex=.74)
q<-O[O$objective=="employment_ten",];q<-q[match(c("k007","k005","k006"),q$context_id),]
v<-rbind(q$middle_lower,q$pulse_lower)*100
b<-barplot(v,beside=TRUE,names.arg=c("J1, cash 6","J2, cash 4","J3, cash 4"),col=c(navy,gold),ylim=c(0,33),border=NA,ylab="Guaranteed terminal employment (%)",main="D. Same total vacancies, different order",cex.names=.88)
text(b,v+.8,sprintf("%.2f",v),cex=.85);legend("topleft",c("Middle decline","Pulse"),fill=c(navy,gold),bty="n",cex=.82)
mtext("Known path; all other hidden parameters still uncertain",side=3,line=.1,cex=.74)
mtext("II-M15  |  Time-varying demand and career-entry timing",outer=TRUE,side=3,line=1.5,font=2,cex=1.35)
mtext("Constructed finite model. Counts are design contexts, not workers. All focal actions truthful; bridge availability is assumed.",outer=TRUE,side=1,line=.65,cex=.81)
dev.off()
