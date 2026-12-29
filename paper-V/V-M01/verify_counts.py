#!/usr/bin/env python3
"""Independent aggregate numerator and availability check; no score magnitudes cross-tabulated."""
import argparse,csv,collections
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('canonical',type=Path);p.add_argument('selected',type=Path);p.add_argument('audit',type=Path);p.add_argument('output',type=Path);a=p.parse_args()
def read(f):return csv.DictReader(open(a.canonical/f,newline=''))
people={r['child_id']:r for r in read('people.csv')}
birth={i for i,r in people.items() if int(r['birth_year'])>=1986}
bs={}; fallback=set()
for r in read('assessments.csv'):
 if r['age_months']!='' and r['backward_raw']!='':
  age=int(r['age_months']);i=r['child_id']
  if 84<=age<=143:fallback.add(i)
  if 120<=age<=143 and (i not in bs or int(r['survey_year'])<int(bs[i]['survey_year'])):bs[i]=r
classes={(r['occupation_frame'],r['occupation_code']):r['classification'] for r in read('occupation_crosswalk.csv')}
states=collections.defaultdict(list)
for r in read('jobs.csv'):
 states[(r['child_id'],r['survey_year'])].append(classes.get((r['occupation_frame'],r['occupation_code']),'UNKNOWN'))
waves=list(read('waves.csv'))
pre={r['child_id'] for r in waves if r['interviewed']=='1' and r['age_years'] and int(r['age_years'])<18 and 'IT_CORE' in states[(r['child_id'],r['survey_year'])]}
elig=(set(bs)&birth)-pre
def period(hi):return [r for r in waves if r['child_id'] in elig and r['interviewed']=='1' and r['age_years'] and 18<=int(r['age_years'])<=hi and int(r['survey_year'])>=2004]
def entrants(hi):return {r['child_id'] for r in period(hi) if 'IT_CORE' in states[(r['child_id'],r['survey_year'])]}
prim=period(25)
first=entrants(25)
coded=[r for r in prim if any(v in ('IT_CORE','IT_ADJACENT','NON_IT') for v in states[(r['child_id'],r['survey_year'])])]
follow={r['child_id'] for r in prim}
metrics={'primary_birth_and_baseline_eligible':len(set(bs)&birth),'known_pre18_recorded_it_excluded':len(pre&set(bs)&birth),'eligible_after_known_pre18_exclusion':len(elig),'primary_eligible_with_interview_age_18_25_post2004':len(follow),'interviewed_primary_waves':len(prim),'primary_first_observed_it_to_age24':len(entrants(24)),'primary_first_observed_it_to_age25_inclusive':len(first),'secondary_first_observed_it_to_age30_inclusive':len(entrants(30))}
with (a.audit/'counts.tsv').open() as f:
 rcounts={r['metric']:int(r['count']) for r in csv.DictReader(f,delimiter='\t')}
assert all(rcounts[k]==v for k,v in metrics.items()),'Independent sample flow mismatch'
metrics.update({'primary_waves_at_least_one_documented_group_occupation':len(coded),'primary_people_at_least_one_documented_group_occupation':len({r['child_id'] for r in coded}),'primary_eligible_interview_age_24_25':len({r['child_id'] for r in prim if int(r['age_years'])>=24}),'additional_birth_eligible_fallback_only':len((fallback-set(bs))&birth),'family_count_followup':len({people[i]['mother_id'] for i in follow})})
# Availability of current nonemployment, not interval nonemployment. No code
# magnitudes used; slot masks can diagnose potential linkage but not prove it.
with (a.selected/'variable-map.tsv').open() as f:
 meta={(r['year'],r['question']):r['ref'] for r in csv.DictReader(f,delimiter='\t')}
prim_keys={(r['child_id'],r['survey_year']) for r in prim}
zero=0;curr_known=0;roster_any=0;roster_allmask=0;history_extra=0
slots={y:sorted(int(q.rsplit('.',1)[1]) for yr,q in meta if yr==str(y) and q.startswith('JOB-HISTORY_UID.')) for y in range(2004,2021,2)}
with (a.selected/'selected.csv').open() as f:
 for row in csv.DictReader(f):
  cid=row[meta['XRND','CPUBID']]
  for y in range(2004,2021,2):
   if (cid,str(y)) not in prim_keys:continue
   def v(q):
    ref=meta.get((str(y),q));return int(row[ref]) if ref else None
   nc=v('NUMCURJOBS'+f'{y%100:02d}')
   curr_known+=nc is not None and nc>=0;zero+=nc==0
   uu=[j for j in slots[y] if (v('JOB-HISTORY_UID.'+f'{j:02d}') or 0)>0]
   oo=[j for j in range(1,6) if v('OCC2000.'+f'{j:02d}') not in (None,-7)]
   roster_any+=bool(uu)
   roster_allmask+=bool(uu) and uu==oo
   history_extra+=any(j>5 for j in uu)
metrics.update({'primary_waves_known_current_job_count':curr_known,'primary_waves_zero_current_jobs':zero,'primary_waves_any_history_uid':roster_any,'primary_waves_exact_roster_occupation_presence_match_nonempty':roster_allmask,'primary_waves_roster_has_slot_beyond_five':history_extra})
with a.output.open('x') as f:
 w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(['metric','count']);w.writerows(metrics.items())
print('PASS: independent Python and R concordance on 8 primary/sensitivity flow counts; additional observation coverage computed')
