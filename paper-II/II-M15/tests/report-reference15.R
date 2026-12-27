source("tests/reference15.R")
ref_compare15<-function(a,b){
  from<-a$status;to<-b$status
  l<-u<-NA_real_;class<-"NOT_COMPARABLE"
  if(from=="OPTIMAL_CERTIFIED"&&to=="OPTIMAL_CERTIFIED"){
    l<-b$lower-a$upper;u<-b$upper-a$lower;check(u>=-1e-7,"M15_REPORT_NESTING")
    class<-if(l>1e-6)"STRICT_GAIN"else if(u<=1e-6)"NO_MATERIAL_GAIN"else"UNRESOLVED"
  }else if(from=="INFEASIBLE_CERTIFIED"&&to=="OPTIMAL_CERTIFIED")class<-"FEASIBILITY_RESCUE"
  check(from!="OPTIMAL_CERTIFIED"||to=="OPTIMAL_CERTIFIED","M15_REPORT_NESTED_FEASIBILITY")
  data.frame(from_status=from,to_status=to,from_lower=a$lower,from_upper=a$upper,to_lower=b$lower,to_upper=b$upper,lower_gain=l,upper_gain=u,classification=class)
}
ref_report15<-function(T,D){
  S<-T$solutions;H<-S[S$group=="all"&S$information=="hidden",];a<-H[H$menu=="flex",]
  timing<-best<-dis<-order<-tr<-list()
  for(id in D$context_id)for(obj in OBJ15_REF$objective){
    h<-a[a$context_id==id&a$objective==obj,];b<-H[H$context_id==id&H$objective==obj,];k<-data.frame(context_id=id,objective=obj)
    for(m in MENUS15_REF[MENUS15_REF!="flex"])timing[[length(timing)+1]]<-cbind(k,from=m,to="flex",ref_compare15(b[b$menu==m,],h))
    x<-b[b$menu%in%c("enter_now","prepare_first","bridge_first","wait_first","exit_first"),];q<-x$status=="OPTIMAL_CERTIFIED"
    check(!any(x$status=="BOUNDARY_UNRESOLVED"),"M15_REPORT_ROOT_BOUNDARY")
    lo<-if(any(q))max(x$lower[q])else NA_real_;up<-if(any(q))max(x$upper[q])else NA_real_
    z<-data.frame(status=if(any(q))"OPTIMAL_CERTIFIED"else"INFEASIBLE_CERTIFIED",lower=lo,upper=up)
    cat<-if(any(q))paste(x$menu[q&x$lower>=lo-1e-6],collapse=";")else""
    best[[length(best)+1]]<-cbind(k,best_categories=cat,ref_compare15(z,h))
    f<-S[S$context_id==id&S$objective==obj&S$menu=="flex",]
    c<-f[f$information=="current",];r<-f[f$information=="revealed",];check(nrow(r)==5,"M15_REPORT_PATH_COUNT")
    stat<-if(all(r$status=="OPTIMAL_CERTIFIED"))"OPTIMAL_CERTIFIED"else if(any(r$status=="INFEASIBLE_CERTIFIED"))"INFEASIBLE_CERTIFIED"else"BOUNDARY_UNRESOLVED"
    z<-data.frame(status=stat,lower=if(stat=="OPTIMAL_CERTIFIED")min(r$lower)else NA_real_,upper=if(stat=="OPTIMAL_CERTIFIED")min(r$upper)else NA_real_)
    for(p in list(list("hidden","current",h,c),list("current","revealed",c,z),list("hidden","revealed",h,z)))dis[[length(dis)+1]]<-cbind(k,from=p[[1]],to=p[[2]],ref_compare15(p[[3]],p[[4]]))
    m<-r[r$group=="middle",];p<-r[r$group=="pulse",]
    order[[length(order)+1]]<-cbind(k,middle_status=m$status,pulse_status=p$status,middle_lower=m$lower,middle_upper=m$upper,pulse_lower=p$lower,pulse_upper=p$upper,pulse_minus_middle_lower=p$lower-m$upper,pulse_minus_middle_upper=p$upper-m$lower)
    x<-T$transfers[T$transfers$context_id==id&T$transfers$objective==obj,];v<-l<-u<-NA_real_;class<-"NOT_COMPARABLE"
    if(x$status=="REPLAYED"){
      v<-if(obj%in%c("employment_ten","employment_zero"))x$employment else if(obj=="regret")-x$regret else x$utility
      if(x$distress>h$cap+1e-8||x$employment<h$floor-1e-8)class<-"TRANSFER_VIOLATES_CONSTRAINTS"else if(h$status=="OPTIMAL_CERTIFIED"){
        l<-h$lower-v;u<-h$upper-v;check(u>=-1e-7,"M15_REPORT_TRANSFER_NESTING");class<-if(l>1e-6)"STRICT_GAIN"else if(u<=1e-6)"NO_MATERIAL_GAIN"else"UNRESOLVED"
      }
    }
    tr[[length(tr)+1]]<-cbind(k,transfer_status=x$status,transfer_score=v,transfer_emp=x$employment,transfer_distress=x$distress,robust_status=h$status,robust_lower=h$lower,robust_upper=h$upper,lower_loss=l,upper_loss=u,classification=class)
  }
  p<-T$path_metrics[T$path_metrics$group=="all"&T$path_metrics$menu=="flex",];k<-c("context_id","information","objective","cap","floor");f<-grep("^(min|max)_",names(p),value=TRUE)
  # Independent per-field aggregation, matched by complete policy key.
  z<-unique(p[k]);idx<-keys(z,k)
  for(n in f){
    a<-if(startsWith(n,"min_"))tapply(p[[n]],keys(p,k),min)else tapply(p[[n]],keys(p,k),max);z[[n]]<-as.numeric(a[idx])
  }
  list(timing_comparison=bnd(timing),best_first_category=bnd(best),information_comparison=bnd(dis),path_order=bnd(order),transfer_comparison=bnd(tr),timing_summary=z)
}
REPORT_KEYS15<-list(timing_comparison=c("context_id","objective","from","to"),best_first_category=c("context_id","objective"),information_comparison=c("context_id","objective","from","to"),path_order=c("context_id","objective"),transfer_comparison=c("context_id","objective"),timing_summary=c("context_id","information","objective","cap","floor"))
