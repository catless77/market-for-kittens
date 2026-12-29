#!/usr/bin/env python3
"""Stream selected reference-number columns from the pinned public-use archive.
V-M02 extended job and covariate mapping. Output respondent records MUST remain private.
"""
import argparse, csv, hashlib, os, re, zipfile
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument('archive',type=Path);p.add_argument('out',type=Path)
a=p.parse_args()
expected='3c9834bcab972edf41413ce950590c4a39a76f9f034584c1adcae38163785c27'
with a.archive.open('rb') as f: assert hashlib.file_digest(f,'sha256').hexdigest()==expected,'Wrong source archive'
os.umask(0o077)
a.out.mkdir(mode=0o700,parents=True,exist_ok=False)
with zipfile.ZipFile(a.archive) as z:
 def member(ext):
  names=[n for n in z.namelist() if n.lower().endswith(ext)]
  assert len(names)==1,ext
  return names[0]
 meta={}
 for raw in z.open(member('.sdf')):
  s=raw.decode('latin1').rstrip('\r\n')
  ref=s[:11].strip()
  if not re.fullmatch(r'[A-Z]\d{5}\.\d{2}',ref): continue
  assert ref not in meta
  meta[ref]=(s[11:17].strip(),s[200:].strip(),s[17:200].strip())
 chosen={}
 for ref,(year,q,d) in meta.items():
  if q in ('CPUBID','MPUBID','CYRB','CASEID') or re.fullmatch(r'(?:CSAGE|DIGITB|DIGITF|MATHZ?|RECOGZ?|COMPZ?|YAINTV|AGEINT|NUMCURJOBS)\d{2,4}',q) or re.fullmatch(r'(?:OCC2000|OCC90|JOB-HISTORY_UID|JOB-HISTORY_CURRFLAG)\.\d{2}',q) or q=='Q15-5-TOP' or (      year=='XRND' and q in ('CMOB','CSEX','CRACE')) or re.fullmatch(r'(?:HGCDOI|HGCREV|CSAMWT)\d{4}|YA\d{2}WEIGHT(?:_REVISED)?',q) or (year.isdigit() and 2000<=int(year)<=2020 and (re.fullmatch(r'JOB-HISTORY_(?:START|STOP)-DATE\.\d{2}~[MY]',q) or re.fullmatch(r'Q7-(?:2HA|2MA|2OA|2QA|3|27A|27AH|27C|27K|28|29)\.\d{2}(?:~[MY])?',q) or q in ('Q7-0E','Q7-0H','Q7-1','Q15-9B') or re.fullmatch(r'MILITARY\d{2}|WORK\d{2}',q))):
   chosen[ref]=(year,q,d)
 cdb={}
 rx=re.compile(r'^([A-Z]\d{5}\.\d{2})\s+\[([^\]]+)\]\s+Survey Year:\s*(\S+)')
 for raw in z.open(member('.cdb')):
  m=rx.match(raw.decode('latin1'))
  if m and m[1] in chosen: cdb[m[1]]=(m[3],m[2])
 assert set(cdb)==set(chosen),('codebook missing',len(set(chosen)-set(cdb)))
 assert all(cdb[k]==v[:2] for k,v in chosen.items()),'CDB/SDF metadata disagreement'
 with (a.out/'variable-map.tsv').open('w',newline='') as f:
  w=csv.writer(f,delimiter='\t');w.writerow(['ref','year','question','description'])
  for k,v in chosen.items():w.writerow([k,*v])
 with z.open(member('.csv')) as f,(a.out/'selected.csv').open('w',newline='') as o:
  h=next(csv.reader([f.readline().decode('ascii')]))
  assert len(h)==len(set(h))==len(meta)==86938
  assert set(h)=={k.replace('.','') for k in meta}
  lookup={x:i for i,x in enumerate(h)}
  ix=[lookup[k.replace('.','')] for k in chosen]
  w=csv.writer(o);w.writerow(chosen)
  n=0
  for line in f:
   assert b'"' not in line, 'Unexpected quoted row'
   row=line.rstrip(b'\r\n').split(b',')
   assert len(row)==len(h),'Malformed row width'
   w.writerow([row[j].decode('ascii') for j in ix])
   n+=1
  assert n==11551, f'Unexpected row count {n}'
 print(f'PASS: exact SDF/CSV reference concordance {len(meta)}; selected CDB/SDF concordance {len(chosen)}; rows {n}; respondent records private')
