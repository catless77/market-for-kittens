options(warn=2)
source("R/design21.R")
x<-read21();a<-scenario19(x$A,SC21);A<-a$A;B<-a$B;L<-layers19(A,B)
ca<-x$X$D[x$X$D$context_id=="k008",];d<-x$X$d
g<-graph16(d,B,ca,x$X$paths$path_id,"hidden")
run<-"k008:d10:02:01"
sup<-read.csv("expected/support.csv");sup<-sup[sup$run_id==run,]
rules<-read.csv("expected/rules.csv");rules<-rules[rules$run_id==run,]
p<-poly18(g,rules,sup)
i<-which(L$counts$trajectories==34465)[1];stopifnot(!is.na(i))
exact<-exact21(p,L$groups[[i]],i);bound<-bounds21(p,L$groups[[i]],i,stop19(d,ca))
# Independent reference evaluation of the same real group, not sampled rows.
source("tests/reference21.R")
r<-ref_input19(read_ref19(),"high_heavy_J2_B26")
X<-ref_design17();d<-read_ref11("baseline/m11/config");ca<-X$D[X$D$context_id=="k008",]
j<-match(paste(L$counts$base_environment[i],L$counts$path_id[i]),paste(r$B$worlds$base_environment,r$B$worlds$path_id))
seq<-ref_seq21(r$A,r$B,j);stopifnot(nrow(seq)==34465)
v<-ref_full18(ref_graph15(d,r$B,ca,X$paths$path_id,"hidden"),ref_b21(r$A,r$B,seq),rules,sup)
z<-c(E=min(v[,"E"]),D=max(v[,"D"]),U=min(v[,"U"]))
stopifnot(near_ref(exact$ex,z,1e-9),bound["E"]<=z["E"]+1e-10,bound["D"]>=z["D"]-1e-10,bound["U"]<=z["U"]+1e-10)
for(k in 1:3){
 ix<-which(rowSums(as.matrix(seq[paste0("s",1:4)])==matrix(exact$seq[k,],nrow(seq),4,byrow=TRUE))==4)
 stopifnot(length(ix)==1,near_ref(v[ix,names(z)[k]],z[k],1e-9))
}
cat("II-M21 exact fallback audit: 34,465 real J2 trajectories, polynomial extrema, independent direct replay and attaining labels agree\n")
