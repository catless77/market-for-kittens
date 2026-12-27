args<-commandArgs(TRUE);dest<-if(length(args))args[1]else"preview/II-M09-strategic.png"
dir.create(dirname(dest),recursive=TRUE,showWarnings=FALSE)
d<-read.csv("expected/summary.csv");e<-read.csv("expected/equilibria.csv");p<-read.csv("expected/paths.csv")
png(dest,width=1500,height=1000,res=135)
par(mfrow=c(2,2),mar=c(5,4.6,3,1),oma=c(2,0,3,0),las=1,bty="l",family="sans")
a<-d[d$scope=="all",];b<-d[d$scope=="truthful",]
lab<-sub("low_heavy_","L ",a$scenario);lab<-sub("high_heavy_","H ",lab);lab<-gsub("_B"," / ",lab)
blue<-"#23699B";orange<-"#BB562E";grey<-"#6D7480";green<-"#228374"
x<-seq_len(nrow(a));plot(x,a$max_inaccurate_count,ylim=c(0,8.5),pch=19,col=orange,xaxt="n",xlab="",ylab="Candidates choosing I",main="A. Unrestricted equilibrium range")
segments(x,a$min_inaccurate_count,x,a$max_inaccurate_count,col=orange,lwd=3);points(x,a$min_inaccurate_count,pch=21,bg="white",col=orange);axis(1,x,lab,las=2,cex.axis=.75);abline(v=6.5,col="grey80",lty=3)
plot(x,a$planner_welfare,ylim=c(-.6,max(a$planner_welfare)*1.12),xaxt="n",xlab="",ylab="Normalized welfare",pch=18,col=grey,main="B. Welfare: equilibrium vs planner")
segments(x-.13,a$min_welfare,x-.13,a$max_welfare,lwd=3,col=orange);points(x-.13,a$max_welfare,pch=19,col=orange)
segments(x+.13,b$min_welfare,x+.13,b$max_welfare,lwd=3,col=blue);points(x+.13,b$max_welfare,pch=19,col=blue);points(x[!is.finite(b$max_welfare)],rep(-.35,sum(!is.finite(b$max_welfare))),pch=4,col=blue)
axis(1,x,lab,las=2,cex.axis=.75);legend("topleft",c("Planner","Unrestricted","Truthful only","No pure (below zero)"),pch=c(18,19,19,4),col=c(grey,orange,blue,blue),bty="n",cex=.72)
co<-e[e$scenario=="high_heavy_J2_B26"&e$scope=="all",];co<-co[!duplicated(co$profile),]
z<-rbind(co$expected_hires,co$expected_retained)
barplot(z,beside=TRUE,col=c(grey,green),ylim=c(0,2.4),ylab="Expected people",names.arg=ifelse(co$inaccurate_count>0,"All I / light","7 E, 1 O / strict"),main="C. Coexisting equilibria: hires vs retention")
legend("topright",c("Hired","Retained"),fill=c(grey,green),bty="n",cex=.8)
path<-p[p$scenario=="high_heavy_J2_B26"&p$path=="credibility"&p$regime%in%c("light_neutral","strict_neutral"),]
l<-path[path$regime=="light_neutral",];s<-path[path$regime=="strict_neutral",]
plot(l$step,l$firm_payoff,type="b",col=blue,pch=19,ylim=range(path$firm_payoff)+c(-.02,.04),xlab="Low-type E to I switches (fixed tickets)",ylab="Firm payoff",main="D. Conditional screening best response",xaxt="n");axis(1,l$step)
lines(s$step,s$firm_payoff,type="b",col=orange,pch=19);legend("topleft",c("Light","Strict"),col=c(blue,orange),lty=1,pch=19,bty="n",cex=.85)
mtext("II-M09 | Constructed finite hiring market — not empirical estimates",outer=TRUE,side=3,font=2,cex=1.25)
mtext("L/H = low-/high-heavy cohort; J = vacancies; second number = processing budget. E = truthful evidence; I = inaccurate enhanced claim; O = withdraw.",outer=TRUE,side=1,cex=.8)
dev.off()
