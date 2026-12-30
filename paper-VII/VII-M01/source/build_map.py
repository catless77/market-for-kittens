#!/usr/bin/env python3
"""Metadata only; never opens CSV respondent rows or emits CDB frequencies."""
import csv, json, re, zipfile, hashlib, sys
from pathlib import Path
H=Path(__file__).resolve().parent
cfg=json.loads((H/'freeze.json').read_text());m00=json.loads((H/'m00-metadata-contract.json').read_text());p=Path(sys.argv[1]);out=Path(sys.argv[2])
def ck(b,msg):
 if not b: raise ValueError(msg)
with p.open('rb') as f:ck(hashlib.file_digest(f,'sha256').hexdigest()==cfg['archive_sha256'],'archive pin')
ck(p.name==cfg['archive_basename'] and p.stat().st_size==cfg['archive_bytes'],'archive identity')
with zipfile.ZipFile(p) as z:
 def member(ext):
  hits=[x for x in z.namelist() if x.endswith(ext)];ck(len(hits)==1,'member '+ext);return hits[0]
 md={}
 for b in z.open(member('.sdf')):
  s=b.decode('latin1').rstrip('\r\n');r=s[:11].strip()
  if re.fullmatch(r'[A-Z]\d{5}\.\d{2}',r):
   ck(r not in md,'duplicate metadata ref');md[r]=(s[11:17].strip(),s[200:].strip(),s[17:200].strip())
 ck(len(md)==cfg['metadata_columns'],'metadata count')
 by={}
 for r,(y,q,d) in md.items():by.setdefault((y,q),[]).append(r)
 chosen={}
 def add(r,key,labs=None):
  ck(r not in chosen and key not in [v[0] for v in chosen.values()],'duplicate map field '+key);chosen[r]=(key,labs)
 def one(y,q,key,labs=None,optional=False):
  hits=by.get((str(y),q),[])
  if optional and not hits:return
  ck(len(hits)==1,'missing or duplicate '+str((y,q)));add(hits[0],key,labs)
 for q,k in [('CPUBID','child'),('MPUBID','mother'),('CYRB','birth')]:one('XRND',q,k)
 for y in cfg['baseline_years']:
  for q,k in [('CSAGE','age'),('HGCDOI','edu'),('HGCREV','edurev'),('CSAMWT','weight')]:one(y,q+str(y),f'{k}_{y}')
 selected={'summer_read_fun_binary':'read','summer_organized_activity':'organized','family_hobby_support':'hobby','computer_programming':'program','computer_games':'games','computer_at_home':'home','programming_class':'class','computer_learn_helper':'helper'}
 for scope in m00['scopes']:
  if scope['family'] not in selected:continue
  for r,y in zip(scope['refs'],scope['years']):
   ck(md[r][0]==str(y),'M00 year mismatch');labs={**scope['codes'],**m00['explicit_invalid_nonnegative'].get(scope['family'],{}).get(str(y),{})};add(r,f'{selected[scope["family"]]}_{y}',labs)
 yesno={'0':'NO','1':'YES'}
 for y in cfg['adult_years']:
  yy=y%100
  for q,k,l in [(f'YAINTV{y}','interview',yesno),(f'AGEINT{y}','yaage',None),(f'YASAMP{y}','sample',None),(f'NUMCURJOBS{yy:02d}','ncur',None),(f'MILITARY{yy:02d}','mil',{'0':'NOT IN THE MILITARY','1':'IN THE ACTIVE FORCES','2':'IN THE GUARDS/RESERVES'}),('Q7-1','paid',yesno)]:one(y,q,f'{k}_{y}',l)
  roster=sorted(int(q.split('.')[-1]) for yr,q in by if yr==str(y) and re.fullmatch(r'JOB-HISTORY_UID\.\d{2}',q));ck(roster==list(range(1,len(roster)+1)) and 7<=len(roster)<=11,'roster slots')
  for j in roster:
   for q,k,l in [('JOB-HISTORY_UID','uid',None),('JOB-HISTORY_CURRFLAG','cur',yesno)]:one(y,f'{q}.{j:02d}',f'{k}_{y}_{j}',l)
   for q,k in [('JOB-HISTORY_START-DATE','rs'),('JOB-HISTORY_STOP-DATE','re')]:
    for unit in ('Y','M'):one(y,f'{q}.{j:02d}~{unit}',f'{k}{unit.lower()}_{y}_{j}')
  for j in range(1,6):
   one(y,f'OCC2000.{j:02d}',f'occ_{y}_{j}')
   one(y,f'Q7-27C.{j:02d}',f'direct_{y}_{j}',yesno,optional=(j==1 and y in (2018,2020)))
   for q,k in [('Q7-27A','os'),('Q7-27K','oe')]:
    for unit in ('Y','M'):one(y,f'{q}.{j:02d}~{unit}',f'{k}{unit.lower()}_{y}_{j}')
 head={};vals={};active=None;rx=re.compile(r'^([A-Z]\d{5}\.\d{2})\s+\[([^\]]+)\]\s+Survey Year:\s*(\S+)');vr=re.compile(r'^\s*\d+\s+(-?\d+)\s+(.+?)\s*$')
 for b in z.open(member('.cdb')):
  line=b.decode('latin1').rstrip('\r\n');m=rx.match(line)
  if m:
   active=m[1] if m[1] in chosen else None
   if active:ck(active not in head,'duplicate CDB header');head[active]=(m[3],m[2]);vals[active]={}
  elif active and chosen[active][1] is not None and (v:=vr.match(line)):
   code=v[1];label=re.sub(r'\s+\(GO TO .*','',v[2].upper().strip());ck(code not in vals[active],'duplicate label');vals[active][code]=label
 ck(set(head)==set(chosen),'CDB missing refs');ck(all(head[r]==md[r][:2] for r in chosen),'CDB/SDF mismatch')
 for r,(k,labs) in chosen.items():
  if labs is not None:ck(vals[r]==labs,'value-label mismatch '+r+' '+k+' '+repr(vals[r]))
 with z.open(member('.csv')) as f:hdr=next(csv.reader([f.readline().decode('ascii')]))
 ck(len(hdr)==len(set(hdr))==len(md) and set(hdr)=={r.replace('.','') for r in md},'header concordance')
 with out.open('x',newline='') as f:
  w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(['key','ref','year','question','description','exact_labels_checked']);
  for r,(k,labs) in chosen.items():w.writerow([k,r,*md[r],len(labs) if labs is not None else 0])
 print(f'METADATA PASS: {len(md)} header references; {len(chosen)} selected fields; {sum(len(v) for v in vals.values())} exact response labels; no respondent rows')
