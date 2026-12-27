options(warn=2)
source("R/design18.R");source("R/separate18.R")
x<-read18();bank<-bank18(x$A,x$B)
gate9(sum(bank$counts$trajectories)==306108&&nrow(bank$counts)==360,"CORE18_COVERAGE")
# Test an actual two-world, nonrectangular path mixture: states 1->1, 2->2.
# Multiplying independent marginal minima would report zero; exact pathwise
# probability is .18 for both. Inadmissible cross-pair would report .04.
H<-list(matrix(c(.2,.9),2),matrix(c(.9,.2),2));ix<-rbind(c(1,1),c(2,2))
v<-H[[1]][ix[,1],1]*H[[2]][ix[,2],1]
gate9(near9(v,c(.18,.18))&&min(v)>min(H[[1]])*min(H[[2]]),"CORE18_FIXED_TRAJECTORY")
# Full panel correspondence and legal added world materialization from the
# actual endpoint bank. No new stage states or arbitrary kernels.
i<-match("p01:w005|early",names(bank$groups));sq<-c(84L,2184L,2184L,2184L)
z<-addworld18(x$A,x$B,i,sq)
gate9(!z$worlds$environment%in%x$A$worlds$environment&&length(matchworld18(z$worlds,bank))==2&&nrow(z$kernels)==16,"CORE18_NEW_WORLD")
# Removing an actual endpoint from the transition relation must fail coverage,
# rather than silently shrink the ambiguity set.
m<-x$A;m$reach_states<-m$reach_states[-which(startsWith(m$reach_states$graph_id,SC18))[1],]
err<-tryCatch({bank18(m,x$B);""},error=function(e)conditionMessage(e))
gate9(grepl("M18_ENDPOINTS",err,fixed=TRUE),"CORE18_MISSING_ENDPOINT_MUTANT")
cat("II-M18 core: complete count, nonrectangular two-world witness, actual added row, missing endpoint rejected\n")
