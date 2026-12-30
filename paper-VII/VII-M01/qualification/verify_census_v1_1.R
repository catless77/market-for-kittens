# Independent base R implementation of primary eligibility, split, coverage, occupation states.
# Reads only the private transient projection. Releases aggregate comparison, no respondent rows.
args<-commandArgs(trailingOnly=TRUE);stopifnot(length(args)==3)
x<-read.csv(args[1],check.names=FALSE,colClasses='integer'); m<-read.delim(args[2],sep='\t',quote='',colClasses='character'); ref<-read.delim(args[3],sep='\t',quote='',colClasses=c('character','character','integer'))
stopifnot(nrow(x)==11551,identical(names(x),m$key),!anyDuplicated(x$child),all(x$child>0),!anyNA(x))
base<-seq(1992,2000,2);adult<-seq(2004,2020,2);core<-c(1000L,1010L,1020L,1040L,1060L,1100L,1110L)
code<-read.delim('source/census2002_codes.tsv',colClasses=c('integer','character'))
stopifnot(nrow(code)==506,setequal(core,code$code[code$status=='IT_CORE']))
mat<-as.matrix(x);slots<-lapply(adult,function(y) as.integer(sub(paste0('uid_',y,'_'),'',grep(paste0('^uid_',y,'_'),names(x),value=TRUE))));names(slots)<-as.character(adult)
# Use R's own md5sum implementation, not Python split output. Temporary files contain IDs only and are removed.
mo<-sort(unique(x$mother[x$mother>0]));td<-tempfile('vii-m01-md5-');dir.create(td,mode='0700');on.exit(unlink(td,recursive=TRUE),add=TRUE)
paths<-file.path(td,as.character(seq_along(mo)))
for(i in seq_along(mo))writeBin(charToRaw(paste0('MfK-VII-M01-D1-family-v1:',mo[i])),paths[i])
sp<-ifelse(strtoi(substr(unname(tools::md5sum(paths)),1,6),base=16)<4194304,'validation','development');names(sp)<-as.character(mo);unlink(td,recursive=TRUE)
counts<-new.env(hash=TRUE,parent=emptyenv()); fam<-new.env(hash=TRUE,parent=emptyenv())
inc<-function(g,k,n=1L){id<-paste(g,k,sep='|');if(!exists(id,counts,inherits=FALSE))assign(id,0,counts);assign(id,get(id,counts)+n,counts)}
state<-c('CORE_DETECTED','LINKED_ALL_REPORTED_NONCORE','EXPLICIT_NO_PAID_WORK','UNKNOWN','NO_ANCHOR')
groups<-c('eligible_all','ready_all','ready_development','ready_validation')
for(g in groups)for(s in c('n',state))inc(g,s,0L)
for(g in c('reading_profile','organized_profile'))for(s in c('YES_YES','MIXED','NO_NO','UNRESOLVED'))inc(g,s,0L)
addfam<-function(g,k,mo){id<-paste(g,k,sep='|');if(!exists(id,fam,inherits=FALSE))assign(id,integer(),fam);assign(id,c(get(id,fam),mo),fam)}
endpoint<-function(g,s,mo){inc(g,'n');inc(g,s);if(mo>0){addfam(g,'families',mo);if(s==state[1])addfam(g,'positive_families',mo);if(s%in%state[2:3])addfam(g,'comparator_families',mo)}}
getv<-function(r,k,y,j=NULL){key<-paste(c(k,y,j),collapse='_');z<-r[key];if(is.na(z)) -7L else unname(z)}
validage<-function(r,y){a<-getv(r,'age',y);a>=120L&&a<=179L}
prof<-function(r,k,ys){a<-vapply(ys,function(y)getv(r,k,y),integer(1));if(!all(vapply(ys,function(y)validage(r,y),logical(1)))||!all(a%in%c(0L,1L)))return('UNRESOLVED');c('NO_NO','MIXED','YES_YES')[sum(a)+1L]}
date<-function(r,p,y,j){a<-getv(r,paste0(p,'y'),y,j);b<-getv(r,paste0(p,'m'),y,j);if(a>=1900&&a<=y+2&&b>=1&&b<=12)a*100L+b else NA_integer_}
classify<-function(r,y){
 if(is.na(y))return(state[5])
 s<-slots[[as.character(y)]];getj<-function(k,j)getv(r,k,y,j)
 uid<-vapply(s,function(j)getj('uid',j),integer(1));cr<-vapply(s,function(j)getj('cur',j),integer(1));starts<-vapply(s,function(j)date(r,'rs',y,j),integer(1));ends<-vapply(s,function(j)date(r,'re',y,j),integer(1));present<-which(uid>0)
 orphan<-any(vapply(s,function(j)uid[j]<=0&&(uid[j]!=-7||any(vapply(c('cur','rsy','rsm','rey','rem'),function(k)getj(k,j),integer(1))>=0)),logical(1)))
 oc<-vapply(1:5,function(j)getj('occ',j),integer(1));used<-which(oc!=-7);uniqueid<-!anyDuplicated(uid[present]);linked<-integer();direct<-integer()
 for(j in used){
  st<-date(r,'os',y,j);en<-date(r,'oe',y,j);dc<-getj('direct',j);if(!dc%in%c(0,1))dc<-NA_integer_
  if(is.na(st)||(!is.na(en)&&en<st)||(!is.na(dc)&&dc==1&&!is.na(en)))next
  matches<-present[!is.na(starts[present])&starts[present]==st]
  if(!is.na(dc))matches<-matches[cr[matches]==dc]
  if(!is.na(en))matches<-matches[cr[matches]==0&!is.na(ends[matches])&ends[matches]==en]
  if(length(matches)!=1L||matches!=j)next
  if(!cr[j]%in%c(0L,1L)||is.na(ends[j])||ends[j]<st||(is.na(dc)&&is.na(en)))next
  if(uniqueid){linked<-c(linked,j);if(!is.na(dc)&&dc==1)direct<-c(direct,j)}
 }
 nc<-getv(r,'ncur',y);mil<-getv(r,'mil',y);paid<-getv(r,'paid',y);countok<-nc>=0&&all(cr[present]%in%c(0,1))&&sum(cr[present]==1)==nc
 anycore<-any(oc%in%core);allcode<-length(used)>0&&all(oc[used]%in%code$code)
 ds<-c(anchor_interviews=1,any_code_slot=length(used)>0,any_recognized_code=any(oc%in%code$code),unrecognized_nonnegative_slot=any(oc>=0&!oc%in%code$code),other_missing_occupation_slot=any(oc[used]<0),roster_extra_slot_over5=any(present>5),roster_uid_duplicate=!uniqueid,ambiguous_roster_slot=orphan,current_count_agreement=countok,current_core_candidate=any(oc[direct]%in%core),core_with_paid_no_conflict=anycore&&paid==0,strict_links=length(linked),uid_jobs=length(present))
 for(k in names(ds))inc('anchor_diagnostics',k,ds[[k]])
 if(anycore)return(state[1]);if(paid==0&&nc==0&&mil==0&&!length(used)&&!length(present)&&!orphan)return(state[3])
 if(allcode&&length(present)&&uniqueid&&!orphan&&countok&&mil==0&&paid!=0&&setequal(used,linked)&&setequal(linked,present))return(state[2]);state[4]
}
for(i in seq_len(nrow(mat))){
 r<-mat[i,];b<-r[['birth']];mo<-r[['mother']]
 for(yy in c(1998,2000))if(yy-b>=10&&yy-b<=14){
  g<-paste0('d3_',yy);inc(g,'nominal_eligible');if(!validage(r,yy)){inc(g,'age_unresolved');next};inc(g,'actual_age_valid');h<-getv(r,'helper',yy);user<-h%in%1:6
  inc(g,if(user)'helper_reported_user' else if(h==0)'helper_never_user' else 'helper_unresolved');if(user)inc(g,'self_taught',h==5)
  for(k in c('home','class'))inc(g,paste0(k,'_valid'),getv(r,k,yy)%in%c(0,1))
  for(k in c('program','games')){v<-getv(r,k,yy);inc(g,paste0(k,'_valid_all'),v%in%0:4);inc(g,paste0(k,'_invalid_multiple'),v==6);if(user)inc(g,paste0(k,'_user_',if(v%in%0:4)as.character(v) else 'unresolved'))}
 }
 ys<-base[base-b>=10&base-b<=14];if(b<1900||b>2020||length(ys)<2||ys[2]-ys[1]!=2){inc('cohort','no_nominal_pair');next};ys<-ys[1:2]
 inc('cohort','nominal_pair');inc('pair_years',paste(ys,collapse='_'));part<-if(mo>0)sp[[as.character(mo)]] else NA_character_;if(!is.na(part))inc('coverage','family_id_valid')
 ag<-vapply(ys,function(y)validage(r,y),logical(1));inc('coverage',paste0('ages_valid_',sum(ag)));p<-prof(r,'read',ys);inc('reading_profile',p);inc('organized_profile',prof(r,'organized',ys));inc('coverage',paste0('read_valid_waves_',sum(ag&vapply(ys,function(y)getv(r,'read',y)%in%c(0,1),logical(1)))))
 e<-getv(r,'edu',ys[1]);eh<-getv(r,'edurev',ys[1]);h<-getv(r,'hobby',ys[1]);edu<-e>=0&&e<=20;hobby<-h%in%c(0,1);inc('coverage','mother_education',edu);inc('coverage','mother_education_revised',eh>=0&&eh<=20);inc('coverage','family_hobby_context',hobby);inc('coverage','first_round_weight_positive',getv(r,'weight',ys[1])>0)
 ready<-!is.na(part)&&p!='UNRESOLVED'&&edu&&hobby;if(ready)inc('coverage','baseline_ready')
 nom<-adult[adult-b>=28&adult-b<=32];inc('coverage','nominal_adult_window',length(nom)>0);inc('coverage','nominal_at_least_one_fielded',any(vapply(nom,function(y)getv(r,'sample',y)==1,logical(1))));inc('coverage','nominal_age_window_not_fielded_code5',any(vapply(nom,function(y)getv(r,'sample',y)==5,logical(1))))
 actual<-adult[vapply(adult,function(y)getv(r,'interview',y)==1&&getv(r,'yaage',y)%in%28:32,logical(1))];y<-if(length(actual))actual[1] else NA_integer_;s<-classify(r,y);if(!is.na(y))inc('anchor_years',as.character(y));endpoint('eligible_all',s,mo);if(ready){endpoint('ready_all',s,mo);endpoint(paste0('ready_',part),s,mo)}
}
inc('cohort','archive_rows',nrow(x));for(g in c('d3_1998','d3_2000'))for(k in c('program','games'))for(v in c(0:4,'unresolved'))inc(g,paste0(k,'_user_',v),0)
for(g in groups)for(k in c('families','positive_families','comparator_families')){id<-paste(g,k,sep='|');inc(g,k,if(exists(id,fam,inherits=FALSE))length(unique(get(id,fam))) else 0)}
ids<-paste(ref$scope,ref$metric,sep='|');observed<-ls(counts,all.names=TRUE);stopifnot(setequal(ids,observed));vals<-vapply(ids,function(id)as.integer(get(id,counts)),integer(1));if(!identical(unname(vals),unname(ref$count))){bad<-which(vals!=ref$count);stop(paste('aggregate mismatch',paste(ids[bad],collapse=', ')))}
cat(sprintf('Independent R replay: all %d aggregate cells matched; %d source projection rows; family split independently recomputed; no predictor/outcome joint tables.\n',nrow(ref),nrow(x)))
