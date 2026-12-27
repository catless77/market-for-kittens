options(warn=2)
args<-commandArgs(TRUE);out<-if(length(args))args[1]else"combined"
source("baseline/m17/tests/reference17.R")
s<-readt(out,"slices");e<-readt(out,"endpoints");f<-readt(out,"floor_frontiers")
key<-c("context_id","slice");fk<-c(key,"floor_id")
check(nrow(s)==14&&nrow(e)==14&&nrow(f)==182&&!anyDuplicated(keys(s,key))&&!anyDuplicated(keys(e,key))&&!anyDuplicated(keys(f,fk))&&setequal(keys(s,key),keys(e,key))&&setequal(keys(s,key),keys(f,key)),"REF21_COMBINED_SCOPE")
for(n in c("slices","endpoints")){
 q<-readt(out,n);base<-readt("baseline/m20/expected",n);ref<-readt("refinement",n);new<-readt("expected",n)
 keep<-base[!keys(base,key)%in%keys(ref,key),]
 for(src in c("M20","M21_J3_REFINEMENT","M21_J2")){
  z<-switch(src,M20=keep,M21_J3_REFINEMENT=ref,M21_J2=new)
  a<-q[q$source==src,names(z)];compare(a,z,key,paste("REF21 combined",n,src))
 }
}
old<-readt("baseline/m20/expected","floor_frontiers");new<-readt("expected","floor_frontiers");r<-readt("refinement","residuals")
cols<-setdiff(names(f),"source")
compare(f[f$source=="M20",cols],old[!keys(old,fk)%in%keys(r,fk),cols],fk,"REF21 combined old floors")
compare(f[f$source=="M21_J2",cols],new[cols],fk,"REF21 combined J2 floors")
a<-f[f$source=="M21_J3_INTERSECTION",];check(nrow(a)==3&&setequal(keys(a,fk),keys(r,fk)),"REF21_COMBINED_RESIDUAL_SCOPE")
r<-r[match(keys(a,fk),keys(r,fk)),];check(near_ref(as.numeric(as.matrix(a[c("floor","utility_lower","utility_upper","gap")])),as.numeric(as.matrix(r[c("floor","new_lower","new_upper","new_gap")])),1e-12)&&identical(a$status,r$status),"REF21_COMBINED_RESIDUAL")
check(sum(f$status=="CERTIFIED_RESOLUTION")==121&&sum(f$status=="INFEASIBLE_CERTIFIED")==61&&all(s$status=="CERTIFIED_RESOLUTION"),"REF21_COMBINED_RESULT")
cat("II-M21 combined 14 slices and original 182 floor targets: 121 resolution, 61 infeasible, zero residual\n")
