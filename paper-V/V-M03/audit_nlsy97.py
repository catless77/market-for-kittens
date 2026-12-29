#!/usr/bin/env python3
"""Blind support audit; exposure presence only, never score-outcome computation."""
import argparse,csv,os,collections,re
from pathlib import Path
from roster_rules import classify
p=argparse.ArgumentParser();p.add_argument('extended',type=Path);p.add_argument('dictionary',type=Path);p.add_argument('output',type=Path);a=p.parse_args()
os.umask(0o077);a.output.mkdir(mode=0o700,parents=True,exist_ok=False)
def read(p,sep=','):return csv.DictReader(open(p,newline=''),delimiter=sep)
meta={}
for r in read(a.extended/'variable-map.tsv','\t'):
 k=(r['year'],r['question']);assert k not in meta,k;meta[k]=r['ref']
codes={int(r['code']):r['status'] for r in read(a.dictionary,'\t')};core={k for k,v in codes.items() if v=='IT_CORE'}
assert len(codes)==506 and core=={1000,1010,1020,1040,1060,1100,1110}
years=range(1997,2011);slots={}
for y in years:
 def ix(prefix):return sorted(int(q.rsplit('.',1)[1]) for yy,q in meta if yy==str(y) and re.fullmatch(re.escape(prefix)+r'\.\d+',q))
 slots[y]=ix('YEMP_UID');assert slots[y]==ix('YEMP_CURFLAG')==ix('YEMP_OCCODE-2002') and slots[y]==list(range(1,len(slots[y])+1))
def val(r,y,q):
 ref=meta.get((str(y),q));return int(r[ref]) if ref is not None else None
def month(y,m):
 return 12*y+m-1 if y is not None and m is not None and 1900<=y<=2025 and 1<=m<=12 else None
def age_consistent(b,d,age):
 if b is None or d is None or age is None or age<0 or d<b:return False
 delta=d-b;return age==delta//12 or delta%12==0 and age==delta//12-1
cnt=collections.Counter();states=collections.Counter();anchors=collections.Counter();secondary=collections.Counter()
persons=[];wave_records=[];ids=set();households=set();codebook=collections.Counter()
def add_diagnostics(c,prefix,s):
 for k in ('duplicate','orphan','main_conflict','main_valid','roster_n','active_n','unlisted_active','unknown_active'):
  c[prefix+k]+=int(s[k])
 c[prefix+'nonempty_roster']+=bool(s['roster_n'])
 c[prefix+'no_roster']+=not s['roster_n']
 c[prefix+'all_roster_flags_known']+=bool(s['roster_n']) and s['flags_ok']
for row in read(a.extended/'selected.csv'):
 def v(y,q):return val(row,y,q)
 pid=v(1997,'PUBID');hh=v(1997,'SIDCODE');birth=v(1997,'KEY!BDATE_Y');bm=v(1997,'KEY!BDATE_M')
 assert pid>0 and pid not in ids;ids.add(pid)
 if hh is not None and hh>0:households.add(hh)
 # exposure presence only, not the magnitude in any output or model
 raw=v('XRND','ASVAB_MATH_VERBAL_SCORE_PCT');ty=v('XRND','ASVAB_TEST_DATE~Y');tm=v('XRND','ASVAB_TEST_DATE~M')
 tested=raw is not None and 0<=raw<=100000
 test=month(ty,tm);b=month(birth,bm)
 codebook['valid_scaled_percentile']+=tested
 codebook['valid_test_month_year']+=test is not None
 codebook['valid_birth_month_year']+=b is not None
 codebook['round1_core_roster_slot1_valid_uid']+=v(1997,'YEMP_UID.01')>0
 codebook['round1_interview_age_valid']+=v(1997,'CV_AGE_INT_DATE')>=0
 codebook['round1_explicit_current_slot1']+=v(1997,'YEMP_CURFLAG.01')==1
 codebook['round1_explicit_noncurrent_slot1']+=v(1997,'YEMP_CURFLAG.01')==0
 if not tested:continue
 cnt['valid_percentile']+=1
 if b is None or test is None or birth not in range(1980,1985) or ty not in (1997,1998) or test<b:
  cnt['invalid_birth_or_test_date']+=1;continue
 if test-b>=216:
  cnt['test_month_not_strictly_pre18']+=1;continue
 if hh is None or hh<=0:
  cnt['missing_household']+=1;continue
 cnt['date_pre18_household_eligible']+=1
 obs=[];pre=False
 for y in years:
  age=v(y,'CV_AGE_INT_DATE')
  iy=v(y,'CV_INTERVIEW_DATE_Y' if y==1997 else 'CV_INTERVIEW_DATE~Y')
  im=v(y,'CV_INTERVIEW_DATE_M' if y==1997 else 'CV_INTERVIEW_DATE~M')
  d=month(iy,im)
  if age is None or age<0 or d is None:
   if (age is not None and age>=0)!=(d is not None):cnt['age_date_presence_mismatch_rounds']+=1
   continue
  if not age_consistent(b,d,age):cnt['age_date_incoherent_rounds']+=1;continue
  if age<12 or age>30:cnt['age_outside_cohort_rounds']+=1;continue
  ss={}
  for j in slots[y]:
   suf=f'.{j:02d}'
   ss[j]=(v(y,'YEMP_UID'+suf),v(y,'YEMP_CURFLAG'+suf),v(y,'YEMP_OCCODE-2002'+suf))
  s=classify(ss,v(y,'CV_MAINJOB_FLG'),codes,core)
  if age<18:
   pre|=s['historical']
   continue
  if 18<=age<=25 and test<d:
   obs.append((d,y,age,s,v(y,'CV_ESR_COLLAPSED')))
 if pre:
  cnt['known_pre18_core_report_excluded']+=1;continue
 cnt['eligible_after_screen']+=1
 obs.sort(key=lambda t:(t[0],t[1]))
 cnt['person_with_18_25_observation']+=bool(obs)
 cnt['duplicate_actual_interview_month_within_window']+=len({t[0] for t in obs})!=len(obs)
 ever_current=any(t[3]['current_positive'] for t in obs)
 ever_history=any(t[3]['historical'] for t in obs)
 secondary['documented_any_current_core_age18_25_people']+=ever_current
 secondary['documented_any_roster_core_age18_25_people']+=ever_history
 secondary['documented_any_current_core_age18_24_people']+=any(t[3]['current_positive'] for t in obs if t[2]<=24)
 for d,y,age,s,esr in obs:
  states[s['state']]+=1
  add_diagnostics(cnt,'wave_',s)
  wave_records.append((pid,hh,y,age,s['state'],s['mainstate'],int(s['historical'])))
 anc=next((t for t in obs if t[2] in (24,25)),None)
 if anc is None:
  cnt['no_age24_25_anchor']+=1
  persons.append((pid,hh,birth,0,'NO_ANCHOR','NO_ANCHOR',int(ever_current),int(ever_history)))
  continue
 d,y,age,s,esr=anc;cnt['anchor_people']+=1;anchors[s['state']]+=1;secondary[s['mainstate']]+=1
 add_diagnostics(cnt,'anchor_',s)
 cnt['anchor_age24']+=age==24
 cnt['anchor_age25']+=age==25
 cnt['anchor_empty_roster_cps_not_employed_prior_week']+=not s['roster_n'] and esr in (2,3)
 cnt['anchor_unknown_with_nonempty_roster']+=s['state']=='UNKNOWN' and s['roster_n']>0
 # Background coverage, not values or outcome intersections.
 for name in ('CV_HGC_BIO_MOM','CV_HGC_BIO_DAD','CV_HGC_RES_MOM','CV_HGC_RES_DAD'):
  x=v(1997,name);cnt['anchor_covariate_'+name+'_valid']+=x is not None and 0<=x<=20
 cnt['anchor_round1_hh_income_nonnegative']+=v(1997,'CV_INCOME_GROSS_YR')>=0
 persons.append((pid,hh,birth,1,s['state'],s['mainstate'],int(ever_current),int(ever_history)))
assert len(ids)==8984 and codebook['valid_scaled_percentile']==7093 and codebook['valid_test_month_year']==7127 and codebook['round1_core_roster_slot1_valid_uid']==2286 and codebook['round1_explicit_current_slot1']==1202 and codebook['round1_explicit_noncurrent_slot1']==1084
assert cnt['eligible_after_screen']==len(persons)==cnt['anchor_people']+cnt['no_age24_25_anchor']
assert sum(anchors.values())==cnt['anchor_people']
cnt.update({'source_people':len(ids),'source_households':len(households),'primary_window_observed_person_waves':len(wave_records)})
def write(name,header,rows):
 with (a.output/name).open('x') as f:
  w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(header);w.writerows(rows)
write('observation-counts.tsv',['metric','count'],sorted(cnt.items())+[(f'codebook_check_{k}',n) for k,n in sorted(codebook.items())]+[(f'wave_state_{k}',n) for k,n in sorted(states.items())]+[(f'anchor_state_{k}',n) for k,n in sorted(anchors.items())]+[(f'secondary_{k}',n) for k,n in sorted(secondary.items())])
write('private-person.tsv',['pid','hh','birth','anchor','state','mainstate','ever_current','ever_history'],persons)
write('private-wave.tsv',['pid','hh','round','age','state','mainstate','historical'],wave_records)
print('PASS: codebook marginals, 8984 distinct IDs, linked roster slots, anchor and eligibility conservation; no score/outcome fit')
