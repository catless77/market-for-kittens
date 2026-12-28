source("baseline/m28/tests/reference28.R")
# Reference oracle uses normalized history beliefs, conditional edge weights
# and action-wise maxima, unlike production's raw path-likelihood recursion.
ref_price29<-function(g,w,mask){
 W<-g$W;v<-numeric(nrow(g$F));B<-g$B[[g$H+1]]
 dot<-function(M,w){i<-which(w!=0);if(!length(i))return(rep(0,nrow(M)));as.vector(M[,i,drop=FALSE]%*%w[i])}
 for(j in seq_len(ncol(g$F)))v<-v+W*g$F[,j]*dot(B,w[(j-1)*W+seq_len(W)])
 for(t in g$H:1){
  z<-g$G[[t]];c<-dot(z$im,w[seq_len(W)])+as.vector(rowsum(v*z$pred,z$aidx))
  for(path in names(mask)){h<-match(path,g$paths[[t]]);if(!is.na(h))c[z$node==h&!z$action%in%mask[[path]]]<- -Inf}
  X<-matrix(c(-Inf,c)[z$lookup+1],nrow(z$lookup),ncol(z$lookup));v<-Reduce(pmax,lapply(seq_len(ncol(X)),function(i)X[,i]))
  check(all(is.finite(v)),"REF29_PRICE_DOMAIN")
 }
 sum(v*rowMeans(g$root))
}
ref_actions29<-function(g,path){
 t<-which(vapply(g$paths[seq_len(g$H)],function(z)path%in%z,TRUE))
 check(length(t)==1,"REF29_MASK_PATH");i<-match(path,g$paths[[t]])
 ACTIONS[g$G[[t]]$lookup[i,]>0]
}
ref_mask29<-function(g,parent,path,act,side){
 now<-if(path%in%names(parent))parent[[path]]else ref_actions29(g,path)
 check(length(now)>1&&act%in%now&&side%in%c("FIX","EXCLUDE"),"REF29_PARTITION")
 parent[[path]]<-if(side=="FIX")act else now[now!=act];parent
}
ref_compat29<-function(rule,mask){
 for(path in names(mask)){i<-which(rule$path==path);if(length(i)&&!all(rule$action[i]%in%mask[[path]]))return(FALSE)}
 TRUE
}
ref_node29<-function(g,n,sup,du,b,mask,values,rules,realcap){
 check(nrow(sup)>0&&!anyDuplicated(sup$policy_id)&&all(sup$policy_id%in%names(values))&&all(sup$lambda>0)&&abs(sum(sup$lambda)-1)<1e-10,"REF29_NODE_SUPPORT")
 check(all(vapply(rules[sup$policy_id],ref_compat29,TRUE,mask=mask)),"REF29_NODE_RESTRICTION")
 check(n$cap%in%c(realcap,1),"REF29_CAP_RELAXATION")
 v<-Reduce("+",Map(function(k,l)values[[k]]*l,sup$policy_id,sup$lambda));G<-ref_ext27(mat_ref(v,g$W))
 a<-as.matrix(b[paste0("weight_",ra28)]);sh<-c(0,0,0,0,-20);lo<-5-max(b$lower-as.vector(a%*%G[ra28]))
 check(G["D"]<=n$cap+1e-8&&all(G[ra28]>=sh-1e-8)&&near_ref(lo,n$payoff_primal,1e-8),"REF29_PRIMAL")
 W<-g$W;rows<-c("sum",paste0("cap:",g$env));rhs<-c(1,rep(n$cap,W))
 for(k in ra28){rows<-c(rows,paste0(k,":",g$env));rhs<-c(rhs,rep(if(k=="U")20 else 0,W))}
 rows<-c(rows,paste0("pref:",b$objective_id));rhs<-c(rhs,5-b$lower+as.vector(a%*%sh))
 check(nrow(du)==length(rows)&&!anyDuplicated(du$row)&&setequal(rows,du$row),"REF29_DUAL_ROWS")
 du<-du[match(rows,du$row),];y<-du$multiplier
 check(near_ref(du$rhs,rhs,1e-12)&&all(is.finite(y))&&all(y[-1]>=-1e-10),"REF29_DUAL_DOMAIN")
 yp<-tail(y,nrow(b));check(sum(yp)>=1-1e-10,"REF29_DUAL_TARGET")
 need<-as.vector(crossprod(yp,a));w<-numeric(length(v));off<-1L
 w[(match("D",MET)-1L)*W+seq_len(W)]<- -y[off+seq_len(W)];off<-off+W
 for(j in seq_along(ra28)){
  k<-ra28[j];ix<-(match(k,MET)-1L)*W+seq_len(W);yy<-y[off+seq_len(W)];off<-off+W
  check(sum(yy)>=need[j]-1e-10,"REF29_DUAL_AUX");w[ix]<-w[ix]+yy
 }
 price<-ref_price29(g,w,mask);ub<-sum(y*rhs)
 check(near_ref(price,n$price,2e-8)&&y[1]+1e-8>=price&&near_ref(ub,n$payoff_upper,1e-8)&&near_ref(ub-lo,n$pricing_gap,1e-8)&&ub-lo>=-1.1e-7&&near_ref(max(n$inherited_lower,0,5-ub),n$lower,1e-9),"REF29_GLOBAL_PRICE")
 check(n$phase_status%in%c("CLOSED","DUPLICATE_BOUND","PRICE_LIMIT_BOUND")&&n$iterations>=1&&n$iterations<=60&&(if(n$phase_status=="CLOSED")ub-lo<=1.1e-7 else ub-lo>=.9e-7)&&(n$phase_status!="PRICE_LIMIT_BOUND"||n$iterations==60),"REF29_PRICE_STATUS")
 # Verify a genuine branching disagreement, or that all reached histories
 # agree. Any absent history is irrelevant for that policy.
 r<-do.call(rbind,rules[sup$policy_id]);acts<-split(r$action,r$path)
 conflict<-names(acts)[vapply(acts,function(a)length(unique(a))>1,TRUE)]
 if(n$status=="INTEGRAL_RELAXATION")check(!length(conflict)&&n$split_path==""&&n$split_action=="","REF29_INTEGRAL")
 else check(n$status=="BRANCHED"&&n$split_path%in%conflict&&n$split_action%in%acts[[n$split_path]],"REF29_BRANCH_CONFLICT")
 invisible(TRUE)
}
