#!/usr/bin/env python3
"""Pinned NLSY97 release; metadata and selected private CSV only. No raw records printed."""
import argparse,csv,hashlib,os,re,zipfile
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('archive',type=Path);p.add_argument('out',type=Path);a=p.parse_args()
os.umask(0o077)
expected='8c513e4804e5b07fce0e6b913258747dcf8707c73bb9ae54cce88dbff6d23c28'
with a.archive.open('rb') as f:assert hashlib.file_digest(f,'sha256').hexdigest()==expected,'wrong archive'
a.out.mkdir(mode=0o700,parents=True,exist_ok=False)
years=set(map(str,range(1997,2011)))
with zipfile.ZipFile(a.archive) as z:
 def member(ext):
  names=[n for n in z.namelist() if n.lower().endswith(ext)]
  assert len(names)==1,ext
  return names[0]
 meta={}
 for raw in z.open(member('.sdf')):
  s=raw.decode('utf-8').rstrip('\r\n')
  ref=s[:11].strip()
  if not re.fullmatch(r'[A-Z]\d{5}\.\d{2}',ref):continue
  assert ref not in meta
  meta[ref]=(s[11:17].strip(),s[172:].strip(),s[17:172].strip())
 chosen={}
 for ref,(year,q,d) in meta.items():
  if (year=='XRND' and q in ('ASVAB_MATH_VERBAL_SCORE_PCT','ASVAB_TEST_DATE~M','ASVAB_TEST_DATE~Y')) or (year=='1997' and q in ('PUBID','SIDCODE','KEY!BDATE_M','KEY!BDATE_Y','KEY!SEX','KEY!RACE_ETHNICITY','CV_SAMPLE_TYPE','CV_HGC_BIO_DAD','CV_HGC_BIO_MOM','CV_HGC_RES_DAD','CV_HGC_RES_MOM','CV_INCOME_GROSS_YR','CV_HH_SIZE')) or (year in years and (q in ('CV_AGE_INT_DATE','CV_AGE(MONTHS)_INT_DATE','CV_AGE_MONTHS_INT_DATE','CV_MAINJOB_FLG','CV_INTERVIEW_CMONTH','CV_INTERVIEW_DATE_M','CV_INTERVIEW_DATE_Y','CV_INTERVIEW_DATE~M','CV_INTERVIEW_DATE~Y','CV_ESR','CV_ESR_COLLAPSED','CV_WKSWK_DLI_SE') or re.fullmatch(r'YEMP_(?:UID|CURFLAG|OCCODE-2002|SELFEMP|MILFLAG|MILITARY|JOBTYPE)\.\d+',q) or re.fullmatch(r'YEMP-(?:10801|14305|55607|37500-COD-2002|55502-COD-2002|80500-COD-2002)\.\d+',q))):
   chosen[ref]=(year,q,d)
 cdb={}
 rx=re.compile(r'^([A-Z]\d{5}\.\d{2})\s+\[([^\]]+)\]\s+Survey Year:\s*(\S+)')
 for raw in z.open(member('.cdb')):
  m=rx.match(raw.decode('utf-8',errors='replace'))
  if m and m[1] in chosen:cdb[m[1]]=(m[3],m[2])
 assert set(cdb)==set(chosen),('codebook missing',len(set(chosen)-set(cdb)))
 assert all(cdb[k]==v[:2] for k,v in chosen.items()),'CDB/SDF metadata disagreement'
 with (a.out/'variable-map.tsv').open('w',newline='') as f:
  w=csv.writer(f,delimiter='\t');w.writerow(['ref','year','question','description'])
  for k,v in chosen.items():w.writerow([k,*v])
 with z.open(member('.csv')) as f,(a.out/'selected.csv').open('w',newline='') as o:
  h=next(csv.reader([f.readline().decode('ascii')]))
  assert len(h)==len(set(h))==len(meta)==305325
  assert set(h)=={k.replace('.','') for k in meta}
  lookup={x:i for i,x in enumerate(h)};ix=[lookup[k.replace('.','')] for k in chosen]
  w=csv.writer(o);w.writerow(chosen)
  n=0
  for line in f:
   assert b'"' not in line,'unexpected quoted row'
   row=line.rstrip(b'\r\n').split(b',')
   assert len(row)==len(h),'malformed row width'
   w.writerow([row[j].decode('ascii') for j in ix]);n+=1
  assert n==8984, f'unexpected rows {n}'
 print(f'PASS: exact CSV/SDF 305325 unique ids, {len(chosen)} selected CDB/SDF mappings, {n} full-width records, all selected rows private')
