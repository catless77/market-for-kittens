#!/usr/bin/env python3
"""Frozen VII-M01 census. Emit only standalone aggregate margins; no predictor/outcome associations."""
import collections, csv, hashlib, json, math, os, sys, zipfile
from pathlib import Path
H=Path(__file__).resolve().parent
CFG=json.loads((H/'freeze.json').read_text()); BASE=CFG['baseline_years']; ADULT=CFG['adult_years']; CORE=set(CFG['core_codes']); STATES=['CORE_DETECTED','LINKED_ALL_REPORTED_NONCORE','EXPLICIT_NO_PAID_WORK','UNKNOWN','NO_ANCHOR']; PROFILES=['YES_YES','MIXED','NO_NO','UNRESOLVED']
CODES={int(r['code']):r['status'] for r in csv.DictReader((H/'census2002_codes.tsv').open(),delimiter='\t')}
assert len(CODES)==506 and {k for k,v in CODES.items() if v=='IT_CORE'}==CORE

def require(ok,msg):
 if not ok:raise ValueError(msg)
def read_map():return list(csv.DictReader((H/'field-map.tsv').open(),delimiter='\t'))
def digest(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def extract(archive,proj):
 """Transient projection only, 0600; no console records; archive identity rechecked."""
 p=Path(archive);require(p.name==CFG['archive_basename'] and p.stat().st_size==CFG['archive_bytes'] and digest(p)==CFG['archive_sha256'],'archive pin')
 m=read_map();refs=[r['ref'].replace('.','') for r in m];keys=[r['key'] for r in m];require(len(refs)==len(set(refs))==len(set(keys)), 'field map duplicate')
 with zipfile.ZipFile(p) as z:
  hits=[x for x in z.namelist() if x.endswith('.csv')];require(len(hits)==1,'csv ambiguity')
  with z.open(hits[0]) as f,Path(proj).open('x',newline='') as o:
   h=next(csv.reader([f.readline().decode('ascii')]));require(len(h)==len(set(h))==CFG['metadata_columns'],'column mismatch');lookup={k:i for i,k in enumerate(h)};ix=[lookup[r] for r in refs]
   w=csv.writer(o,lineterminator='\n');w.writerow(keys);n=0
   for line in f:
    require(b'"' not in line,'unexpected quoted respondent row');r=line.rstrip(b'\r\n').split(b',');require(len(r)==len(h),'row width');w.writerow([r[j].decode('ascii') for j in ix]);n+=1
   require(n==CFG['expected_rows'],'row count')
 require(digest(p)==CFG['archive_sha256'],'source changed')
 print(f'Projection complete: {n} rows, {len(keys)} fixed fields, private transient path; no rows emitted')

def pair(b):
 ys=[y for y in BASE if 10<=y-b<=14]
 return tuple(ys[:2]) if len(ys)>=2 and ys[1]-ys[0]==2 else None

def partition(m):
 if m<=0:return None
 s=CFG['split'];v=int(hashlib.md5((s['salt']+str(m)).encode(),usedforsecurity=False).hexdigest()[:s['prefix_hex_digits']],16)
 return 'validation' if v<s['validation_below'] else 'development'

def get(r,k,y,j=None):return r.get(f'{k}_{y}'+(f'_{j}' if j is not None else ''),-7)
def ageok(r,y):return 120<=get(r,'age',y)<=179
def profile(r,k,ys):
 if not all(ageok(r,y) and get(r,k,y) in (0,1) for y in ys):return 'UNRESOLVED'
 n=sum(get(r,k,y) for y in ys);return ['NO_NO','MIXED','YES_YES'][n]
def anchor(r):return next((y for y in ADULT if get(r,'interview',y)==1 and 28<=get(r,'yaage',y)<=32),None)
def date(r,k,y,j):
 a=get(r,k+'y',y,j);b=get(r,k+'m',y,j);return (a,b) if 1900<=a<=y+2 and 1<=b<=12 else None

def classify(r,y,slots):
 """Narrow exact code, conservative reported-channel negative, or unresolved."""
 if y is None:return 'NO_ANCHOR',{}
 occ={j:get(r,'occ',y,j) for j in range(1,6) if get(r,'occ',y,j)!=-7};roster=[];ambiguous=False
 for j in slots:
  uid=get(r,'uid',y,j);cur=get(r,'cur',y,j);start=date(r,'rs',y,j);end=date(r,'re',y,j)
  if uid>0:roster.append((j,uid,cur,start,end))
  elif uid!=-7 or any(get(r,k,y,j)>=0 for k in ('cur','rsy','rsm','rey','rem')):ambiguous=True
 unique=len({t[1] for t in roster})==len(roster);links={};direct_cur={}
 for j in occ:
  first=date(r,'os',y,j);stop=date(r,'oe',y,j);cur=get(r,'direct',y,j);cur=cur if cur in (0,1) else None
  if first is None or (stop is not None and stop<first):continue
  # Direct says current, a stop date cannot be a corroborating stopped end.
  if cur==1 and stop is not None:continue
  match=[t for t in roster if t[3]==first and (cur is None or t[2]==cur) and (stop is None or (t[2]==0 and t[4]==stop))]
  if len(match)!=1:continue
  t=match[0]
  if t[0]!=j or t[2] not in (0,1) or t[4] is None or t[4]<first:continue
  if cur is None and stop is None:continue
  if unique:links[j]=t[0];direct_cur[j]=cur
 nc=get(r,'ncur',y);mil=get(r,'mil',y);paid=get(r,'paid',y)
 countok=nc>=0 and all(t[2] in (0,1) for t in roster) and sum(t[2]==1 for t in roster)==nc
 anycore=any(c in CORE for c in occ.values());allcode=bool(occ) and all(c in CODES for c in occ.values())
 current_candidate=any(c in CORE and j in links and direct_cur.get(j)==1 for j,c in occ.items())
 diag={'anchor_interviews':1,'any_code_slot':int(bool(occ)),'any_recognized_code':int(any(c in CODES for c in occ.values())), 'unrecognized_nonnegative_slot':int(any(c>=0 and c not in CODES for c in occ.values())), 'other_missing_occupation_slot':int(any(c<0 for c in occ.values())), 'roster_extra_slot_over5':int(any(t[0]>5 for t in roster)), 'roster_uid_duplicate':int(not unique),'ambiguous_roster_slot':int(ambiguous),'current_count_agreement':int(countok),'current_core_candidate':int(current_candidate),'core_with_paid_no_conflict':int(anycore and paid==0),'strict_links':len(links),'uid_jobs':len(roster)}
 if anycore:return 'CORE_DETECTED',diag
 if paid==0 and nc==0 and mil==0 and not occ and not roster and not ambiguous:return 'EXPLICIT_NO_PAID_WORK',diag
 if (allcode and roster and unique and not ambiguous and countok and mil==0 and paid!=0 and len(occ)==len(roster)==len(links) and set(occ)==set(links) and set(links.values())=={t[0] for t in roster}):return 'LINKED_ALL_REPORTED_NONCORE',diag
 return 'UNKNOWN',diag

def guard(rows):
 g=CFG['guard'];dev=rows['ready_development'];val=rows['ready_validation'];tot=rows['ready_all'];w=1.96;half=w/(2*math.sqrt(g['min_validation_positive_families']+w*w))
 def comp(c):return c['LINKED_ALL_REPORTED_NONCORE']+c['EXPLICIT_NO_PAID_WORK']
 def missing(c):return (c['UNKNOWN']+c['NO_ANCHOR'])/c['n'] if c['n'] else 1.0
 checks={'core_total':tot['CORE_DETECTED']>=g['min_core_total'],'core_development':dev['CORE_DETECTED']>=g['min_core_development'],'core_validation':val['CORE_DETECTED']>=g['min_core_validation'],'comparator_total':comp(tot)>=g['min_comparator_total'],'comparator_development':comp(dev)>=g['min_comparator_development'],'comparator_validation':comp(val)>=g['min_comparator_validation'],'dev_positive_families':dev['positive_families']>=g['min_dev_positive_families'],'dev_comparator_families':dev['comparator_families']>=g['min_dev_comparator_families'],'validation_positive_families_precision':val['positive_families']>=g['min_validation_positive_families'],'validation_comparator_families_precision':val['comparator_families']>=g['min_validation_comparator_families'],'development_resolution':dev['n']>0 and missing(dev)<=g['max_unresolved_fraction_each_partition'],'validation_resolution':val['n']>0 and missing(val)<=g['max_unresolved_fraction_each_partition']}
 return {'disposition':'D1_FEASIBILITY_GUARDS_PASS_MODEL_DESIGN_PENDING' if all(checks.values()) else 'D1_NOT_ADMITTED','checks':checks,'unresolved_fraction_development':missing(dev),'unresolved_fraction_validation':missing(val),'wilson_planning_half_width_at_93':half,'models_fitted':0,'predictor_value_outcome_tables':0,'person_records_exported':0,'qualification_scope':'historical reported channel, not IT career success or post-AGI; no prediction/causal claim'}

def census(proj,out):
 mapping=read_map();keys=[r['key'] for r in mapping];slots={y:sorted(int(k.split('_')[-1]) for k in keys if k.startswith(f'uid_{y}_')) for y in ADULT}
 cnt=collections.defaultdict(collections.Counter);families=collections.defaultdict(set);ids=set();mothersplit={};n=0
 def bump(g,k,n=1):cnt[g][k]+=n
 def endpoint(g,st,m):
  bump(g,'n');bump(g,st)
  if m>0:
   families[g,'families'].add(m)
   if st=='CORE_DETECTED':families[g,'positive_families'].add(m)
   elif st in ('LINKED_ALL_REPORTED_NONCORE','EXPLICIT_NO_PAID_WORK'):families[g,'comparator_families'].add(m)
 with Path(proj).open(newline='') as f:
  reader=csv.DictReader(f);require(reader.fieldnames==keys,'projection header mismatch')
  for raw in reader:
   r={k:int(v) for k,v in raw.items()};cid=r['child'];m=r['mother'];b=r['birth'];require(cid>0 and cid not in ids,'duplicate/invalid child ID');ids.add(cid);n+=1
   # D3 marginal only, in calendar age eligible with actual age verified. Independent of outcome state.
   # All nominal age-eligible rows, including those without a primary pair.
   for yy in (1998,2000):
    if not 10<=yy-b<=14:continue
    g=f'd3_{yy}';bump(g,'nominal_eligible')
    if not ageok(r,yy):bump(g,'age_unresolved');continue
    bump(g,'actual_age_valid');helper=get(r,'helper',yy);user=1<=helper<=6
    bump(g,'helper_reported_user' if user else 'helper_never_user' if helper==0 else 'helper_unresolved')
    if user:bump(g,'self_taught',int(helper==5))
    for k in ('home','class'):
     v=get(r,k,yy);bump(g,k+'_valid',int(v in (0,1)))
    for k in ('program','games'):
     v=get(r,k,yy);bump(g,k+'_valid_all',int(0<=v<=4));bump(g,k+'_invalid_multiple',int(v==6))
     if user:bump(g,k+'_user_'+str(v) if 0<=v<=4 else k+'_user_unresolved')
   ys=pair(b) if 1900<=b<=2020 else None
   if not ys:
    bump('cohort','no_nominal_pair');continue
   bump('cohort','nominal_pair');bump('pair_years',str(ys[0])+'_'+str(ys[1]));part=partition(m)
   if part:
    require(mothersplit.setdefault(m,part)==part,'family split conflict');bump('coverage','family_id_valid')
   ages=sum(ageok(r,y) for y in ys);bump('coverage',f'ages_valid_{ages}')
   # Separate childhood presence/values from any outcome aggregation.
   read=profile(r,'read',ys);org=profile(r,'organized',ys);bump('reading_profile',read);bump('organized_profile',org)
   validread=sum(ageok(r,y) and get(r,'read',y) in (0,1) for y in ys);bump('coverage',f'read_valid_waves_{validread}')
   y0=ys[0];edu=0<=get(r,'edu',y0)<=20;hobby=get(r,'hobby',y0) in (0,1)
   for k,ok in [('mother_education',edu),('mother_education_revised',0<=get(r,'edurev',y0)<=20),('family_hobby_context',hobby),('first_round_weight_positive',get(r,'weight',y0)>0)]:bump('coverage',k,int(ok))
   ready=part is not None and read!='UNRESOLVED' and edu and hobby
   if ready:bump('coverage','baseline_ready')
   # Nominal adult fielding diagnostic, not used to select the anchor.
   nominal=[y for y in ADULT if 28<=y-b<=32];bump('coverage','nominal_adult_window',int(bool(nominal)));bump('coverage','nominal_at_least_one_fielded',int(any(get(r,'sample',y)==1 for y in nominal)));bump('coverage','nominal_age_window_not_fielded_code5',int(any(get(r,'sample',y)==5 for y in nominal)))
   y=anchor(r);st,diag=classify(r,y,slots.get(y,[]));endpoint('eligible_all',st,m)
   if y:bump('anchor_years',str(y));[bump('anchor_diagnostics',k,v) for k,v in diag.items()]
   if ready:endpoint('ready_all',st,m);endpoint('ready_'+part,st,m)
 require(n==CFG['expected_rows'],'projection row count');bump('cohort','archive_rows',n)
 for g in ('eligible_all','ready_all','ready_development','ready_validation'):
  for st in STATES:cnt[g][st]+=0
  for k in ('families','positive_families','comparator_families'):cnt[g][k]=len(families[g,k])
  require(cnt[g]['n']==sum(cnt[g][s] for s in STATES),'endpoint partition')
 for st in ['n']+STATES:require(cnt['ready_all'][st]==cnt['ready_development'][st]+cnt['ready_validation'][st],'split partition')
 require(cnt['ready_all']['families']==cnt['ready_development']['families']+cnt['ready_validation']['families'],'split family leakage')
 require(cnt['cohort']['nominal_pair']==cnt['eligible_all']['n'] and cnt['ready_all']['n']==cnt['coverage']['baseline_ready'],'denominator mismatch')
 for g in ('reading_profile','organized_profile'):
  for k in PROFILES:cnt[g][k]+=0
  require(sum(cnt[g].values())==cnt['cohort']['nominal_pair'],'profile denominator')
 for g in ('d3_1998','d3_2000'):
  for k in ('program','games'):
   for v in ['0','1','2','3','4','unresolved']:cnt[g][k+'_user_'+v]+=0
   require(sum(cnt[g][k+'_user_'+v] for v in ['0','1','2','3','4','unresolved'])==cnt[g]['helper_reported_user'],'D3 user partition')
 d=Path(out);d.mkdir(exist_ok=False)
 with (d/'counts.tsv').open('x',newline='') as f:
  w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(['scope','metric','count']);w.writerows((g,k,v) for g,c in sorted(cnt.items()) for k,v in sorted(c.items()))
 result=guard(cnt);(d/'disposition.json').write_text(json.dumps(result,indent=2,sort_keys=True)+'\n');print(result['disposition']);return cnt

if __name__=='__main__':
 os.umask(0o077)
 if len(sys.argv)==4 and sys.argv[1]=='extract':extract(sys.argv[2],sys.argv[3])
 elif len(sys.argv)==4 and sys.argv[1]=='census':census(sys.argv[2],sys.argv[3])
 else:raise SystemExit('usage: census.py extract ARCHIVE PROJECTION | census PROJECTION OUTDIR')
