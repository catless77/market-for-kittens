options(warn=2)
args<-commandArgs(TRUE);dir<-if(length(args))args[1]else"refinement"
source("baseline/m17/tests/reference17.R")
a<-readt("baseline/m20/expected","floor_frontiers");a<-a[a$status=="BOUNDED",]
r<-readt(dir,"residuals");Q<-readt(dir,"queries")
k<-c("context_id","slice","floor_id")
check(nrow(r)==3&&setequal(keys(r,k),keys(a,k))&&!anyDuplicated(keys(r,k)),"REF21_RESIDUAL_SCOPE")
for(i in seq_len(nrow(r))){
 z<-r[i,];o<-a[match(keys(z,k),keys(a,k)),];q<-Q[Q$context_id==z$context_id&Q$slice==z$slice,]
 check(near_ref(c(z$floor,z$old_lower,z$old_upper,z$old_gap),as.numeric(o[c("floor","utility_lower","utility_upper","gap")]),1e-12),"REF21_ORIGINAL_FLOOR")
 f<-o$floor
 ps<-expand.grid(l=seq_len(nrow(q)),r=seq_len(nrow(q)));l<-q$E[ps$l];h<-q$E[ps$r];ix<-which(l<f&h>=f&h>l);t<-(f-l[ix])/(h[ix]-l[ix])
 val<-max(c(q$U[q$E>=f],(1-t)*q$U[ps$l[ix]]+t*q$U[ps$r[ix]]))
 w<-q$w<1;u<-min((q$upper[w]-q$w[w]*f)/(1-q$w[w]))
 lo<-max(val,o$utility_lower);hi<-min(u,o$utility_upper)
 check(near_ref(c(z$new_witness_lower,z$new_support_upper,z$new_lower,z$new_upper,z$new_gap),c(val,u,lo,hi,hi-lo),1e-9)&&lo<=hi+1e-8,"REF21_RESIDUAL_BOUND")
 left<-q[q$query_id==z$left_query,];right<-q[q$query_id==z$right_query,];p<-q[q$query_id==z$upper_query,];t<-z$right_weight
 check(nrow(left)==1&&nrow(right)==1&&nrow(p)==1&&t>=0&&t<=1&&p$w<1,"REF21_RESIDUAL_SOURCE")
 v<-(1-t)*as.numeric(left[c("E","D","U","R")])+t*as.numeric(right[c("E","D","U","R")])
 check(v[1]>=f-1e-10&&v[2]<=o$cap+1e-8&&v[4]<=o$regret_cap+1e-8&&near_ref(v[3],val,1e-9)&&near_ref((p$upper-p$w*f)/(1-p$w),u,1e-9),"REF21_RESIDUAL_WITNESS")
 check(z$status==if(hi-lo<=2e-4)"CERTIFIED_RESOLUTION"else"BOUNDED","REF21_RESIDUAL_STATUS")
}
cat("II-M21 all three original M20 floor target intersections independently verified\n")
