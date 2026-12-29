#!/usr/bin/env Rscript
# Fixed model corresponding to PRE-ACQUISITION-CONTRACT.md.
# Never run on actual data before blind and independent source admission.
# Synthetic test may call these pure functions.
A <- c("log_tasks","log_submissions","log_days")
S <- c("mean_first","first_full","mean_improvement")
ridge_fit <- function(x,y,lambda=.1) {
  x <- as.matrix(x); stopifnot(nrow(x)==length(y),nrow(x)>1,all(is.finite(x)),all(is.finite(y)))
  mu <- colMeans(x); scale <- sqrt(colMeans(sweep(x,2,mu)^2)); nz <- scale>0
  z <- sweep(x,2,mu); z[,nz] <- sweep(z[,nz,drop=FALSE],2,scale[nz],"/"); z[,!nz]<-0
  y0 <- mean(y)
  beta <- solve(crossprod(z)/nrow(z)+diag(lambda,ncol(z)),crossprod(z,y-y0)/nrow(z))
  list(mu=mu,scale=scale,nz=nz,beta=beta,y0=y0)
}
ridge_predict <- function(f,x) {
  x<-as.matrix(x);stopifnot(identical(colnames(x),names(f$mu)),all(is.finite(x)))
  z<-sweep(x,2,f$mu);z[,f$nz]<-sweep(z[,f$nz,drop=FALSE],2,f$scale[f$nz],"/");z[,!f$nz]<-0
  pmin(1,pmax(0,as.vector(f$y0+z%*%f$beta)))
}
predict_locked <- function(d,h) {
  stopifnot(!anyDuplicated(d$student),!anyDuplicated(h$student),
    length(intersect(d$student,h$student))==0,all(d$exam_score>=0&d$exam_score<=1),all(h$exam_score>=0&h$exam_score<=1))
  list(M0=rep(mean(d$exam_score),nrow(h)),
       M1=ridge_predict(ridge_fit(d[,A],d$exam_score),h[,A]),
       M2=ridge_predict(ridge_fit(d[,c(A,S)],d$exam_score),h[,c(A,S)]))
}
evaluate_locked <- function(p,h) {
  y<-h$exam_score
  loss<-lapply(p,function(v)(v-y)^2)
  metrics<-do.call(rbind,lapply(names(p),function(k)data.frame(model=k,RMSE=sqrt(mean(loss[[k]])), MAE=mean(abs(p[[k]]-y)), mean_prediction_minus_outcome=mean(p[[k]]-y))))
  delta<-loss$M1-loss$M2
  cl<-sort(unique(h$section)); ix<-split(seq_along(y),h$section)
  RNGkind("Mersenne-Twister","Inversion","Rejection");set.seed(20261229)
  boot<-replicate(2000,{idx<-unlist(ix[sample(cl,length(cl),replace=TRUE)],use.names=FALSE);mean(delta[idx])})
  list(metrics=metrics,paired_MSE_improvement=mean(delta),paired_class_bootstrap_interval=unname(quantile(boot,c(.025,.975))),
       classes_improved=sum(vapply(ix,function(i)mean(delta[i])>0,logical(1))),
       classes_total=length(cl),M2_beats_M0=mean(loss$M2)<mean(loss$M0))
}
