#!/usr/bin/env python3
"""V-M02 blind observation audit. No score-outcome estimation; private row outputs."""
import argparse,csv,os,collections,math
from pathlib import Path
from observation_rules import strict_link,wave_state
p=argparse.ArgumentParser();p.add_argument('extended',type=Path);p.add_argument('m01_selected',type=Path);p.add_argument('dictionary',type=Path);p.add_argument('output',type=Path);a=p.parse_args()
os.umask(0o077);a.output.mkdir(mode=0o700,parents=True,exist_ok=False)
def read(p,sep=','):return csv.DictReader(open(p,newline=''),delimiter=sep)
meta={(r['year'],r['question']):r['ref'] for r in read(a.extended/'variable-map.tsv','\t')}
codes={int(r['code']):r['status'] for r in read(a.dictionary,'\t')}
core={k for k,v in codes.items() if v=='IT_CORE'}
assert len(codes)==506 and core=={1000,1010,1020,1040,1060,1100,1110}
years=range(2004,2021,2)
roster_slots={y:sorted(int(q.rsplit('.',1)[1]) for yr,q in meta if yr==str(y) and q.startswith('JOB-HISTORY_UID.')) for y in years}
cnt=collections.Counter(); by_wave=collections.Counter(); baseline=collections.Counter(); status_rows=[]; person_rows=[]; follow_ids=set(); events=set(); age24=set();age30=set();excluded=set();base_count=0; all_people=set()
def valid_date(y,m):
 return (y,m) if y is not None and m is not None and 1900<=y<=2025 and 1<=m<=12 else None
def get(row,y,q):
 ref=meta.get((str(y),q))
 return int(row[ref]) if ref else None
for row,old in __import__('itertools').zip_longest(read(a.extended/'selected.csv'),read(a.m01_selected/'selected.csv')):
 assert row is not None and old is not None and all(row[k]==v for k,v in old.items()),'M01 selected byte/value correspondence mismatch'
 def v(y,q):return get(row,y,q)
 cid=v('XRND','CPUBID');mid=v('XRND','MPUBID');b=v('XRND','CYRB');all_people.add(cid)
 if b<1986:continue
 base=None
 for y in range(1986,2015,2):
  age=v(y,'CSAGE'+str(y));bs=v(y,'DIGITB'+str(y))
  if age is not None and bs is not None and 120<=age<=143 and 0<=bs<=14:
   base=y;break
 if base is None:continue
 base_count+=1
 def observed(y):
  flag=v(y,'YAINTV'+str(y));age=v(y,'AGEINT'+str(y))
  return flag==1,age
 # exact same M01 positive and pre-18 screen; preserve original endpoint
 pre=False
 for y in range(2000,2021,2):
  interv,age=observed(y)
  if not interv or age is None or not 0<=age<18:continue
  prefix='OCC90' if y==2000 else 'OCC2000'
  cc={64,229} if y==2000 else {100,101,102,104,106,110,111} if y==2002 else core
  if any(v(y,prefix+f'.{j:02d}') in cc for j in range(1,8)):pre=True
 if pre:excluded.add(cid);continue
 # Availability only; no predictor magnitude/outcome joint tabulation.
 for q,valid in [('HGCDOI',lambda x:0<=x<=20),('HGCREV',lambda x:0<=x<=20),('CSAMWT',lambda x:x>0)]:
  x=v(base,q+str(base));baseline[q+'_available']+=x is not None and valid(x)
 prior=v(base-2,'HGCDOI'+str(base-2));baseline['prior_round_HGCDOI_available']+=prior is not None and 0<=prior<=20
 for q in ['CSEX','CRACE']:
  x=v('XRND',q);baseline[q+'_available']+=x is not None and x>=0
 person_waves={};ev_age=None
 for y in years:
  interv,age=observed(y)
  if not interv or age is None or not 18<=age<=30:continue
  occ={j:v(y,f'OCC2000.{j:02d}') for j in range(1,6) if v(y,f'OCC2000.{j:02d}') not in (None,-7)}
  real_occ={i:c for i,c in occ.items() if c in codes}
  if any(c in core for c in occ.values()):
   if age<=24:age24.add(cid)
   if age<=25:events.add(cid)
   if age<=30:age30.add(cid)
  roster=[]
  for j in roster_slots[y]:
   suf=f'.{j:02d}';uid=v(y,'JOB-HISTORY_UID'+suf)
   if uid is None or uid<=0:continue
   roster.append({'slot':j,'uid':uid,'start':valid_date(v(y,'JOB-HISTORY_START-DATE'+suf+'~Y'),v(y,'JOB-HISTORY_START-DATE'+suf+'~M')),'stop':valid_date(v(y,'JOB-HISTORY_STOP-DATE'+suf+'~Y'),v(y,'JOB-HISTORY_STOP-DATE'+suf+'~M')),'current':v(y,'JOB-HISTORY_CURRFLAG'+suf)})
  links={};direct_current={};start_match=0
  for j,c in occ.items():
   suf=f'.{j:02d}'
   first=valid_date(v(y,'Q7-27A'+suf+'~Y'),v(y,'Q7-27A'+suf+'~M'))
   stop=valid_date(v(y,'Q7-27K'+suf+'~Y'),v(y,'Q7-27K'+suf+'~M'))
   # Only direct same-loop yes/no and 2020 documented first-loop employment status.
   direct=[v(y,q+suf) for q in ('Q7-27C','Q7-2HA')];direct=[x for x in direct if x in (0,1)]
   if j==1 and y==2020:
    flag=v(y,'Q7-27AH'+suf)
    if flag in (1,2,3):direct.append(int(flag!=3))
   current=direct[0] if direct and len(set(direct))==1 else None
   if len(set(direct))>1:continue
   if first is not None and any(r['slot']==j and r['start']==first for r in roster):start_match+=1
   link=strict_link(j,first,stop,current,roster)
   if link is not None and len({r['uid'] for r in roster})==len(roster):links[j]=link
   if current is not None:direct_current[j]=current
  nc=v(y,'NUMCURJOBS'+f'{y%100:02d}');mil=v(y,'MILITARY'+f'{y%100:02d}')
  no_paid=v(y,'Q7-1')==0 and nc==0 and mil==0
  state=wave_state(occ,roster,links,no_paid,codes,core)
  current_state='CANDIDATE_CURRENT_CORE' if any(c in core and j in links and direct_current.get(j)==1 for j,c in occ.items()) else 'EXPLICIT_ZERO_CURRENT' if nc==0 and mil==0 else 'CURRENT_UNKNOWN'
  person_waves[y]=(age,state,current_state)
  if age>25:continue
  follow_ids.add(cid);cnt['interviewed_primary_waves']+=1
  cnt[state]+=1;by_wave[(y,state)]+=1
  cnt['nonempty_occupation_wave']+=bool(occ);cnt['documented_code_wave']+=bool(real_occ)
  cnt['documented_codes']=cnt['documented_codes']+len(real_occ)
  cnt['positive_unlisted_nonnegative_codes']+=sum(c>=0 and c not in codes for c in occ.values())
  cnt['occupation_slots_or_missing_in_universe']+=len(occ)
  cnt['exact_same_slot_start_matches']+=start_match
  cnt['strict_occ_roster_candidates']+=len(links)
  cnt['roster_jobs']+=len(roster)
  cnt['roster_extra_slot_over5_wave']+=any(r['slot']>5 for r in roster)
  cnt['roster_uid_duplicate_wave']+=len({r['uid'] for r in roster})!=len(roster)
  cnt['current_count_known']+=nc is not None and nc>=0
  cnt['roster_current_count_agreement']+=nc is not None and nc>=0 and all(r['current'] in (0,1) for r in roster) and sum(r['current']==1 for r in roster)==nc
  cnt['positive_core_wave_direct_current_candidate']+=any(c in core and j in links and direct_current.get(j)==1 for j,c in occ.items())
  cnt['candidate_no_paid_no_history_wave']+=state=='EXPLICIT_NO_PAID_WORK'
  status_rows.append([cid,mid,b,y,age,state,int(any(c in core for c in occ.values()))])
 # Four nominal calendar rounds diagnostic: y-birth 18..25. Need actual eligible
 # interviews in every such round to certify surveillance completion.
 nominal=[y for y in years if 18<=y-b<=25]
 fully_mature=(b<=1995 and len(nominal)==4)
 complete=fully_mature and all(y in person_waves and 18<=person_waves[y][0]<=25 and person_waves[y][1]!='UNKNOWN' for y in nominal)
 positive=cid in events
 if fully_mature:
  cnt['mature_nominal_people']+=1
  cnt['mature_detected_people']+=positive
  cnt['mature_complete_reported_noncore_people']+=complete and not positive
  cnt['mature_unresolved_people']+=not positive and not complete
  cnt['mature_all_nominal_interviews']+=all(y in person_waves and 18<=person_waves[y][0]<=25 for y in nominal)
 if positive:
  cnt['event_people']+=1
  first_year=min(y for y,(age,st,cur) in person_waves.items() if age<=25 and st=='CORE_DETECTED')
  future=[y for y in years if y>first_year and observed(y)[0]]
  if not future:cnt['H3_no_later_interview']+=1
  else:
   next_y=min(future)
   next_state=person_waves[next_y][2] if next_y in person_waves else 'CURRENT_UNKNOWN'
   cnt['H3_next_'+next_state]+=1
 person_rows.append([cid,mid,b,int(cid in follow_ids),int(positive),int(fully_mature),int(complete),int(fully_mature and not positive and complete)])
assert len(all_people)==11551 and base_count==3563 and len(excluded)==2 and len(follow_ids)==3364 and len(events)==96 and len(age24)==86 and len(age30)==133
assert cnt['interviewed_primary_waves']==11089
assert cnt['mature_nominal_people']==cnt['mature_detected_people']+cnt['mature_complete_reported_noncore_people']+cnt['mature_unresolved_people']
cnt.update({'baseline_eligible_before_screen':base_count,'eligible_after_screen':len(person_rows),'followup_people':len(follow_ids),'events_age24':len(age24),'events_age25':len(events),'events_age30':len(age30),'families_with_events':len({r[1] for r in person_rows if r[4]})})
def write(name,header,rows):
 with (a.output/name).open('x') as f:
  w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(header);w.writerows(rows)
write('observation_counts.tsv',['metric','count'],sorted(cnt.items())+[(f'baseline_{k}',n) for k,n in sorted(baseline.items())])
write('private_person.tsv',['child','mother','birth','follow','detected','mature','complete','noncore_complete'],person_rows)
write('private_wave.tsv',['child','mother','birth','year','age','state','detected'],status_rows)
write('private_wave_summary.tsv',['year','state','count'],[(y,s,n) for (y,s),n in sorted(by_wave.items())])
print('PASS: all M01 selected cells identical; 11551 people; primary counts 86/96/133; strict observation states and date-compatible candidates audited; no association fitted')
