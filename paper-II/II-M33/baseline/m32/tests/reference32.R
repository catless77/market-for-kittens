source("baseline/m31/tests/reference31.R")
REFM32<-1e-6
# Independent construction: two reported constraints with one error
# produce union of the two single-answer halfspaces. For correspondence
# enumerate its three two-answer subdivisions with rational vertices.
ref_union32<-function(){
 P<-ref_pairs31();C<-unique(P[c("preference_id","q1","a1","q2","a2","cell_id")]);S<-ref_cells30();u<-list();z<-list()
 for(i in seq_len(nrow(C))){
  a<-C[i,];same<-P[P$preference_id==a$preference_id&P$q1==a$q1&P$q2==a$q2,]
  keep<-same$a1==a$a1|same$a2==a$a2;q<-same[keep,]
  u[[i]]<-data.frame(preference_id=a$preference_id,report_id=a$cell_id,truth_cell=q$cell_id,objective_id=q$objective_id)
  v<-unique(q$objective_id);single<-S$objective_id[S$cell_id%in%c(paste(a$preference_id,a$q1,a$a1,sep=":"),paste(a$preference_id,a$q2,a$a2,sep=":"))]
  check(all(single%in%v),"REF32_UNION_SINGLE_VERTICES")
  roots<-sprintf("o%02d",seq_len(if(a$preference_id=="p01")4L else 8L))
  z[[i]]<-data.frame(preference_id=a$preference_id,report_id=a$cell_id,vertices=length(v),root_vertices_present=sum(roots%in%v),source=if(all(roots%in%v))"ROOT_EQUIVALENT"else"PRICED_UNION")
 }
 list(membership=do.call(rbind,u),spec=do.call(rbind,z))
}
ref_cost32<-function(){
 x<-expand.grid(q1=c(.5,1,1.5),q2=c(.5,1,1.5),q3=c(.5,1,1.5))
 x<-x[apply(x,1,function(y)length(unique(y))==3),];x<-x[order(x$q1,x$q2,x$q3),]
 x<-rbind(c(1,1,1),x);data.frame(profile_id=sprintf("k%02d",1:7),m_q01=x$q1,m_q02=x$q2,m_q03=x$q3)
}
ref_leaf32<-function(){
 r<-ref_trees31();L<-r$leaves;t<-r$trees[match(L$tree_id,r$trees$tree_id),]
 L$q_first<-t$first;L$q_second<-vapply(seq_len(nrow(L)),function(i)if(L$depth[i]<2)"STOP"else if(substr(L$path[i],1,1)=="Y")t$after_Y[i]else t$after_N[i],"")
 L
}
ref_compare32<-function(t,k){
 if(k=="ASK_VS_STOP")list(a=which(t$class!="STOP"),b=which(t$class=="STOP"))else if(k=="SECOND_VS_UP_TO_ONE")list(a=which(t$class%in%c("FIXED_TWO","ADAPTIVE")),b=which(t$class%in%c("STOP","ONE")))else list(a=which(t$class=="ADAPTIVE"),b=which(t$class!="ADAPTIVE"))
}
