#!/usr/bin/env python3
"""Candidate mapping; no score-outcome associations. Private canonical rows only."""
import argparse,csv,os,re
from collections import Counter
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('selected',type=Path);p.add_argument('out',type=Path);a=p.parse_args()
os.umask(0o077);a.out.mkdir(mode=0o700,parents=True,exist_ok=False)
with (a.selected/'variable-map.tsv').open() as f:
 m=list(csv.DictReader(f,delimiter='\t'))
index={}
for r in m:
 k=(r['year'],r['question']);assert k not in index,k
 index[k]=r['ref']
def val(row,y,q):
 ref=index.get((str(y),q))
 if ref is None:return None
 s=row[ref].strip()
 if not re.fullmatch(r'-?\d+(?:\.0+)?',s):raise ValueError('Noninteger selected value at '+ref)
 return int(s.split('.')[0])
def nonneg(v):return v if v is not None and v>=0 else None
def bounded(v,lo,hi):return v if v is not None and lo<=v<=hi else None
def writer(name,fields):
 f=(a.out/name).open('w',newline='');w=csv.writer(f);w.writerow(fields.split(','));return f,w
tables={
 'people':writer('people.csv','child_id,mother_id,birth_year'),
 'assessments':writer('assessments.csv','child_id,survey_year,age_months,backward_raw,forward_raw'),
 'waves':writer('waves.csv','child_id,survey_year,age_years,interviewed,job_roster_complete,confirmed_nonemployment,annual_income_observed'),
 'jobs':writer('jobs.csv','child_id,survey_year,job_record_id,employer_uid,occupation_frame,occupation_code,current_job,wage_observed'),
 'comparators':writer('comparators.csv','child_id,survey_year,math_standard,recognition_standard,comprehension_standard'),
}
def put(t,*v):tables[t][1].writerow(v)
core={'CENSUS1990_3':{64,229},'CENSUS2000_3':{100,101,102,104,106,110,111},'CENSUS2000_4':{1000,1010,1020,1040,1060,1100,1110}}
adj={'CENSUS1990_3':set(),'CENSUS2000_3':{140},'CENSUS2000_4':{1400}}
# Codebook ranges are documented group labels, not proof of exact exhaustive
# occupation enumeration. Outside these ranges stays unknown; separate 4-digit
# convention (all admitted core codes explicitly enumerated).
ranges={
 'CENSUS1990_3':[(3,22),(23,37),(43,199),(203,235),(243,285),(303,389),(403,407),(413,427),(433,469),(473,476),(477,484),(485,499),(503,699),(703,889)],
 'CENSUS2000_3':[(1,43),(50,95),(100,124),(130,156),(160,196),(200,206),(210,215),(220,255),(260,296),(300,354),(360,365),(370,395),(400,416),(420,425),(430,465),(470,496),(500,593),(600,613),(620,694),(700,762),(770,896),(900,975)],
 'CENSUS2000_4':[(10,430),(500,950),(1000,1240),(1300,1560),(1600,1760),(1800,1860),(1900,1960),(2000,2060),(2100,2150),(2200,2340),(2400,2550),(2600,2760),(2800,2960),(3000,3260),(3300,3650),(3700,3950),(4000,4160),(4200,4250),(4300,4430),(4460,4460),(4500,4650),(4700,4960),(5000,5930),(6000,6130),(6200,6940),(7000,7620),(7700,7750),(7800,7850),(7900,8960),(9000,9750)]}
def classify(fr,c):
 if c in core[fr]:return 'IT_CORE'
 if c in adj[fr]:return 'IT_ADJACENT'
 if any(l<=c<=h for l,h in ranges[fr]) and (fr!='CENSUS2000_4' or c%10==0):return 'NON_IT'
 return 'AMBIGUOUS'
cross=set(); checks=Counter(); wave_checks=Counter(); piat=Counter()
ids=set()
slots_by_year={y:sorted({int(q.rsplit('.',1)[1]) for yr,q in index if yr==str(y) and re.fullmatch(r'(?:OCC90|OCC2000|JOB-HISTORY_UID)\.\d{2}',q)}) for y in range(2000,2021,2)}
with (a.selected/'selected.csv').open() as f:
 for row in csv.DictReader(f):
  cid=val(row,'XRND','CPUBID');mid=val(row,'XRND','MPUBID');birth=val(row,'XRND','CYRB');ya=val(row,'XRND','CASEID')
  assert cid>0 and mid>0 and cid not in ids;ids.add(cid)
  if ya is not None and ya>=0:
   checks['ya_id_present']+=1
   assert ya==cid,'CASEID mismatch'
  checks['birth_1986_plus']+=birth>=1986
  put('people',cid,mid,birth)
  valid=[]
  for y in range(1986,2015,2):
   ag=bounded(val(row,y,'CSAGE'+str(y)),0,240)
   b=bounded(val(row,y,'DIGITB'+str(y)),0,14);fw=bounded(val(row,y,'DIGITF'+str(y)),0,14)
   if y==2000:checks['valid_backward_2000']+=b is not None
   if ag is None and b is None and fw is None:continue
   put('assessments',cid,y,ag,b,fw)
   comp=[nonneg(val(row,y,q+str(y))) for q in ('MATHZ','RECOGZ','COMPZ')]
   put('comparators',cid,y,*comp)
   if b is not None and ag is not None and 120<=ag<=143:valid.append(comp)
  if birth>=1986 and valid:
   piat['baseline_n']+=1
   for lab,v in zip(('math','recognition','comprehension'),valid[0]):piat[lab+'_observed']+=v is not None
  for y in range(1994,2021,2):
   interview_flag=val(row,y,'YAINTV'+str(y));assert interview_flag in (-7,0,1),('unknown interview flag',y)
   interviewed=int(interview_flag==1)
   if interview_flag==-7:wave_checks[(y,'interview_flag_out_of_universe')]+=1
   sy=str(y if y>=2000 else y%100)
   age=bounded(val(row,y,'AGEINT'+sy),0,70)
   if not interviewed:
    put('waves',cid,y,age,0,None,None,None);continue
   wave_checks[(y,'interviewed')]+=1
   nc=nonneg(val(row,y,'NUMCURJOBS'+f'{y%100:02d}'))
   income=val(row,y,'Q15-5-TOP')
   incomeobs=None if income is None else int(income>=0)
   if y<2000:
    put('waves',cid,y,age,1,None,None,incomeobs);continue
   fr='CENSUS1990_3' if y==2000 else 'CENSUS2000_3' if y==2002 else 'CENSUS2000_4'
   prefix='OCC90' if y==2000 else 'OCC2000'
   slots=slots_by_year[y]
   complete=True; count=0; currents=0; mismatch=0; any_job=False; current_complete=True; wavejobs=[]
   for j in slots:
    suf=f'.{j:02d}'
    occ=val(row,y,prefix+suf);uid=val(row,y,'JOB-HISTORY_UID'+suf);flag=val(row,y,'JOB-HISTORY_CURRFLAG'+suf)
    present_uid=uid is not None and uid>0
    # -7 = out-of-universe; -1/-2/-3 are in-universe nonresponse/skip.
    present_occ=occ is not None and occ!=-7
    if (str(y),prefix+suf) in index and present_occ!=present_uid:
     mismatch+=1;wave_checks[(y,'occ_uid_mask_mismatch_slots')]+=1
    if not present_uid and not present_occ:continue
    any_job=True;count+=1
    if not present_uid or not present_occ:complete=False
    code=nonneg(occ)
    if code is not None:cross.add((fr,code,classify(fr,code)))
    current=bounded(flag,0,1)
    if current is None:current_complete=False
    else:currents+=current
    # Only use current flags/UID upon demonstrated slot link; defer all in
    # candidate primary run. Audit mask alignment separately.
    wavejobs.append((cid,y,j,None,fr,code,None,None))
   wave_checks[(y,'waves_with_coded_or_roster_job')]+=any_job
   wave_checks[(y,'waves_with_mask_mismatch')]+=bool(mismatch)
   wave_checks[(y,'waves_current_count_match')]+=nc is not None and current_complete and currents==nc
   wave_checks[(y,'waves_roster_slots_complete')]+=complete and any_job
   for j in wavejobs:put('jobs',*j)
   # No recorded IT negative requires all occupied roster slots represented.
   # Leave no-job waves unknown as zero current jobs does not imply no past jobs.
   # Pending linkage review, even matching masks are not negative evidence.
   put('waves',cid,y,age,1,None,None,incomeobs)
for f,w in tables.values():f.close()
assert len(ids)==11551 and wave_checks[(2020,'interviewed')]==4354 and checks['valid_backward_2000']==1341
with (a.out/'occupation_crosswalk.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['occupation_frame','occupation_code','classification']);w.writerows(sorted(cross))
with (a.out/'mapping_checks.tsv').open('w',newline='') as f:
 w=csv.writer(f,delimiter='\t');w.writerow(['metric','count']);w.writerows(sorted(checks.items()));w.writerows(('PIAT_'+k,v) for k,v in sorted(piat.items()));w.writerows((f'{y}_{k}',v) for (y,k),v in sorted(wave_checks.items()))
print('PASS: 11551 unique child IDs; YA CASEID concordant where observed; 2000 backward and 2020 interviewed counts match codebook; canonical rows private')
