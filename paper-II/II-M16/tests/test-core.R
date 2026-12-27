options(warn=2)
source("R/design16.R")
X<-read16();d<-X$d;D<-X$D;B<-bank12(d);A<-build16(d,B,X$P,X$paths,unique(D$scenario));n<-0L
assert<-function(x,k){gate9(x,k);n<<-n+1L}
tr<-A$trace;cs<-paste0("after_",C11);bs<-paste0("before_",C11)
assert(nrow(A$worlds)==2160&&nrow(tr)==8640&&nrow(A$kernels)==34560,"M16_SIZE")
assert(!anyDuplicated(key9(tr,c("scenario","environment","t"))),"M16_TRACE_KEY")
assert(all(as.matrix(tr[cs])>=0&as.matrix(tr[cs])==trunc(as.matrix(tr[cs]))),"M16_COUNTS")
b<-as.matrix(tr[bs]);a<-as.matrix(tr[cs]);delta<-a-b
assert(all(rowSums(delta[,1:4])==0&rowSums(delta[,5:8])==0),"M16_TYPE_CONSERVATION")
assert(all(rowSums(abs(delta))%in%c(0,2)),"M16_ONE_MOVE")
assert(all(rowSums(abs(delta))[!tr$activated]==0&tr$initial_regime[!tr$activated]==tr$regime[!tr$activated]),"M16_INACTIVE")
assert(all((tr$worker_gain>FTOL16)==(tr$worker_from!="none")&(tr$worker_from!="none")== (rowSums(abs(delta))==2)),"M16_STRICT_WORKER")
assert(all((tr$firm_gain>FTOL16)==(tr$regime!=tr$initial_regime)),"M16_STRICT_FIRM")
assert(all(tr$stationary==(tr$worker_residual<=FTOL16&tr$firm_residual<=FTOL16)),"M16_STATIONARITY")
ix<-which(tr$t>1);pr<-match(paste(tr$scenario[ix],tr$environment[ix],tr$t[ix]-1),paste(tr$scenario,tr$environment,tr$t))
assert(!anyNA(pr)&&all(a[pr,]==b[ix,])&&all(tr$regime[pr]==tr$initial_regime[ix]),"M16_CARRY")
assert(all(!tr$activated[tr$path_id=="flat"|tr$t==1]),"M16_FLAT_CONTROL")
k<-A$kernels;assert(all(k$hire>=0&k$flag>=0&k$reject>=-1e-10&abs(k$hire+k$flag+k$reject-1)<1e-10),"M16_MASS")
assert(all(k$hire[k$vacancies==0]==0&k$flag[k$vacancies==0]==0),"M16_ZERO_CAPACITY")
# Test factorization against explicit dense M15 terminal tensor on the smallest context.
g<-graph16(d,subset16(A,"frozen","flat"),D[1,],"flat","hidden")
set.seed(16);w<-rnorm(g$W*length(MET11));L<-g$M[[g$H+1]]
T<-do.call(cbind,lapply(seq_len(ncol(g$F)),function(i)L*g$F[,i]));z<-as.vector(T%*%w)
v<-numeric(nrow(g$F));for(i in seq_along(MET11))v<-v+g$F[,i]*as.vector(L%*%w[(i-1)*g$W+seq_len(g$W)])
assert(near9(z,v,1e-10),"M16_FACTORED_TERMINAL")
p<-price11(g,w,"flex");q<-eval11(g,p$choice,"flex");assert(near9(sum(w*q$v),p$value,1e-9),"M16_PRICING_WITNESS")
cat("II-M16",n,"structural/analytic checks PASS\n")
