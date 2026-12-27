key15<-function(x,k)do.call(paste,c(unname(as.list(x[k])),sep="|"))
bind15<-function(z){x<-do.call(rbind,z);rownames(x)<-NULL;x}
class15<-function(lo,hi)if(lo>1e-6)"STRICT_GAIN"else if(hi<=1e-6)"NO_MATERIAL_GAIN"else"UNRESOLVED"
comp15<-function(a,b){
  ok<-function(t)t$status=="OPTIMAL_CERTIFIED";lo<-hi<-NA_real_;class<-"NOT_COMPARABLE"
  if(ok(a)&&ok(b)){lo<-b$lower-a$upper;hi<-b$upper-a$lower;stopifnot(hi>=-1e-7);class<-class15(lo,hi)}
  if(!ok(a)&&ok(b)&&a$status=="INFEASIBLE_CERTIFIED")class<-"FEASIBILITY_RESCUE"
  stopifnot(!ok(a)||ok(b))
  data.frame(from_status=a$status,to_status=b$status,from_lower=a$lower,from_upper=a$upper,to_lower=b$lower,to_upper=b$upper,lower_gain=lo,upper_gain=hi,classification=class)
}
report15<-function(T,D){
  S<-T$solutions;H<-S[S$information=="hidden"&S$menu=="flex",];K<-c("context_id","objective")
  z<-list()
  for(i in seq_len(nrow(H))){
    a<-H[i,];s<-S[S$context_id==a$context_id&S$objective==a$objective,]
    for(m in setdiff(unique(s$menu[s$information=="hidden"]),"flex")){
      b<-s[s$information=="hidden"&s$menu==m,]
      z[[length(z)+1]]<-cbind(a[K],from=m,to="flex",comp15(b,a))
    }
  };timing<-bind15(z)
  # Root-action partition exhausts feasible initial actions. Best forced
  # category allows adaptation afterward; prepare permits train/build mix.
  first<-c("enter_now","prepare_first","bridge_first","wait_first","exit_first")
  best<-bind15(lapply(seq_len(nrow(H)),function(i){
    a<-H[i,];b<-S[S$context_id==a$context_id&S$objective==a$objective&S$information=="hidden"&S$menu%in%first,];ok<-b$status=="OPTIMAL_CERTIFIED"
    c<-data.frame(status=if(any(ok))"OPTIMAL_CERTIFIED"else if(all(b$status=="INFEASIBLE_CERTIFIED"))"INFEASIBLE_CERTIFIED"else"BOUNDARY_UNRESOLVED",
      lower=if(any(ok))max(b$lower[ok])else NA_real_,upper=if(any(ok))max(b$upper[ok])else NA_real_)
    # If some category is unresolved, cannot claim an upper bound on the best
    # category's constrained value; canonical run reports no such cells.
    stopifnot(!any(b$status=="BOUNDARY_UNRESOLVED"))
    ids<-if(any(ok))paste(b$menu[ok&b$lower>=c$lower-1e-6],collapse=";")else""
    cbind(a[K],best_categories=ids,comp15(c,a))
  }))
  dis<-list();order<-list()
  for(i in seq_len(nrow(H))){
    a<-H[i,];s<-S[S$context_id==a$context_id&S$objective==a$objective&S$menu=="flex",]
    cur<-s[s$information=="current",];r<-s[s$information=="revealed",];stopifnot(nrow(cur)==1,nrow(r)==5)
    status<-if(any(r$status=="INFEASIBLE_CERTIFIED"))"INFEASIBLE_CERTIFIED"else if(all(r$status=="OPTIMAL_CERTIFIED"))"OPTIMAL_CERTIFIED"else"BOUNDARY_UNRESOLVED"
    rev<-data.frame(status=status,lower=if(status=="OPTIMAL_CERTIFIED")min(r$lower)else NA_real_,upper=if(status=="OPTIMAL_CERTIFIED")min(r$upper)else NA_real_)
    dis[[length(dis)+1]]<-cbind(a[K],from="hidden",to="current",comp15(a,cur))
    dis[[length(dis)+1]]<-cbind(a[K],from="current",to="revealed",comp15(cur,rev))
    dis[[length(dis)+1]]<-cbind(a[K],from="hidden",to="revealed",comp15(a,rev))
    # Middle and pulse have the same counts/total vacancies, start/end.
    m<-r[r$group=="middle",];p<-r[r$group=="pulse",]
    order[[length(order)+1]]<-cbind(a[K],middle_status=m$status,pulse_status=p$status,middle_lower=m$lower,middle_upper=m$upper,pulse_lower=p$lower,pulse_upper=p$upper,
       pulse_minus_middle_lower=p$lower-m$upper,pulse_minus_middle_upper=p$upper-m$lower)
  }
  dis<-bind15(dis);order<-bind15(order)
  tr<-list()
  for(i in seq_len(nrow(H))){
    a<-H[i,];b<-T$transfers[T$transfers$context_id==a$context_id&T$transfers$objective==a$objective,];stopifnot(nrow(b)==1)
    status<-b$status;v<-lo<-hi<-NA_real_;class<-"NOT_COMPARABLE"
    if(status=="REPLAYED"){
      v<-switch(a$objective,employment_zero=b$employment,employment_ten=b$employment,utility=b$utility,regret=-b$regret,mandate=b$utility)
      if(b$distress>a$cap+1e-8||b$employment<a$floor-1e-8)class<-"TRANSFER_VIOLATES_CONSTRAINTS"
      else if(a$status=="OPTIMAL_CERTIFIED"){lo<-a$lower-v;hi<-a$upper-v;stopifnot(hi>=-1e-7);class<-class15(lo,hi)}
    }
    tr[[length(tr)+1]]<-cbind(a[K],transfer_status=status,transfer_score=v,transfer_emp=b$employment,transfer_distress=b$distress,robust_status=a$status,robust_lower=a$lower,robust_upper=a$upper,lower_loss=lo,upper_loss=hi,classification=class)
  };tr<-bind15(tr)
  # Comparisons of selected timing witnesses. First action distribution is
  # common across worlds, realized entry timing depends on path and outcomes.
  a<-T$path_metrics[T$path_metrics$group=="all"&T$path_metrics$menu=="flex",]
  k<-c("context_id","information","objective","cap","floor")
  timing_metrics<-bind15(lapply(split(a,key15(a,k)),function(q){
    v<-list()
    for(n in grep("^min_",names(q),value=TRUE))v[[n]]<-min(q[[n]])
    for(n in grep("^max_",names(q),value=TRUE))v[[n]]<-max(q[[n]])
    cbind(q[1,k],as.data.frame(v))
  }))
  list(timing_comparison=timing,best_first_category=best,information_comparison=dis,path_order=order,transfer_comparison=tr,timing_summary=timing_metrics)
}
