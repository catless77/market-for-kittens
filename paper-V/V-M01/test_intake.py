#!/usr/bin/env python3
"""Synthetic tests only. Never uses the actual NLS release."""
from pathlib import Path
import csv
import json
import os
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parent
INSPECT = ROOT / 'inspect_nls_archive.py'
AUDIT = ROOT / 'blind_audit.R'
checks = 0

def check(condition, name):
    global checks
    if not condition:
        raise AssertionError(name)
    checks += 1
    print(f'PASS {checks:02d} {name}', flush=True)


def run(cmd, ok=True):
    r = subprocess.run(cmd, text=True, capture_output=True, env={**os.environ,'LC_ALL':'C','LANG':'C'})
    if (r.returncode == 0) != ok:
        raise AssertionError(f'Unexpected return code {r.returncode}: {r.stdout}\n{r.stderr}')
    return r


def make_zip(path, contents):
    with zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as z:
        for name, value in contents:
            z.writestr(name, value)


def write(path, fields, records):
    with path.open('w', encoding='utf-8', newline='') as f:
        w=csv.writer(f); w.writerow(fields); w.writerows(records)


def tally(path):
    with path.open() as f:
        return {r['metric']:int(r['count']) for r in csv.DictReader(f,delimiter='\t')}


def main():
    with tempfile.TemporaryDirectory() as d:
        t=Path(d)
        z=t/'fixture.zip'
        make_zip(z,[('fixture.csv','C00001.00,C0123400,Y12345.00\n8123456,9,888888\n'),
                    ('fixture.cdb','C01234.00 DIGITB2000 2000\nY12345.00 YAINTV2008 2008\n'),
                    ('fixture.NLSCYA','C00001.00\nC01234.00\nY12345.00\n')])
        out=t/'meta'; run([sys.executable,str(INSPECT),str(z),str(out),'--crc','--fixture'])
        rec=json.loads((out/'archive_receipt.json').read_text())
        check(rec['mode']=='SYNTHETIC_FIXTURE_ONLY' and rec['crc']=='PASS_ALL_MEMBERS' and rec['required_structure_present'], 'archive structure and CRC synthetic receipt')
        check(rec['microdata_rows_exported']==0 and '8123456' not in ''.join(p.read_text() for p in out.iterdir()), 'no respondent row values in metadata artifacts')
        check('C0123400' in (out/'reference_headers.tsv').read_text() and 'DIGITB2000' in (out/'candidate_metadata.tsv').read_text(), 'reference headers and candidate qnames preserved')
        run([sys.executable,str(INSPECT),str(z),str(out),'--fixture'],ok=False)
        check(rec==json.loads((out/'archive_receipt.json').read_text()), 'existing output directory refused without overwrite')
        bad=t/'unsafe.zip'; make_zip(bad,[('../escape.csv','data')]); run([sys.executable,str(INSPECT),str(bad),str(t/'bad'),'--fixture'],ok=False)
        check(not (t/'bad').exists() and not (t/'escape.csv').exists(), 'ZIP traversal rejected before output')
        collision=t/'collision.zip'; make_zip(collision,[('Data.csv','C0000100'),('data.csv','C0000100')]); run([sys.executable,str(INSPECT),str(collision),str(t/'dupe'),'--fixture'],ok=False)
        check(not (t/'dupe').exists(), 'case-colliding ZIP members rejected')
        unknown=t/'unknownheader.zip'; make_zip(unknown,[('anon.csv','12345678,6,9\n'),('anon.cdb','C00001.00 CPUBID\n')]); u=t/'unknownmeta'
        run([sys.executable,str(INSPECT),str(unknown),str(u),'--fixture'])
        check('HEADER_UNVERIFIED_NO_VALUES_EMITTED' in (u/'header_status.tsv').read_text() and '12345678' not in ''.join(p.read_text() for p in u.iterdir()), 'unrecognized first record not exported as header')
        missing=t/'missing.zip'; make_zip(missing,[('raw.csv','C0000100\n1\n')]); m=t/'missingmeta'
        run([sys.executable,str(INSPECT),str(missing),str(m),'--fixture'],ok=False)
        check(not json.loads((m/'archive_receipt.json').read_text())['required_structure_present'], 'missing codebook reported as incomplete structure')

        f=t/'canonical'; f.mkdir()
        write(f/'people.csv',['child_id','mother_id','birth_year'],[
            ('i1','f1',1990),('i2','f1',1990),('i3','f2',1992),('i4','f3',1994),('i5','f4',1985),('i6','f5',1991),('i7','f6',1994),('i8','f7',1992),('i9','f8',1990)])
        write(f/'assessments.csv',['child_id','survey_year','age_months','backward_raw','forward_raw'],[
            ('i1',2000,120,4,5),('i1',2002,143,12,6), # earliest valid; do not pick best score
            ('i2',2000,131,5,6),('i3',2002,120,6,7),('i4',2004,121,7,9),('i5',1996,132,8,9),
            ('i6',2000,110,4,5), # fallback only
            ('i7',2004,123,8,''),('i8',2002,120,2,9),('i9',2000,125,1,7)])
        write(f/'waves.csv',['child_id','survey_year','age_years','interviewed','job_roster_complete','confirmed_nonemployment','annual_income_observed'],[
            ('i1',2008,18,1,1,0,1),('i1',2010,20,1,1,0,1),('i2',2010,20,1,1,0,1),
            ('i3',2010,18,1,1,0,1),('i3',2012,20,1,1,1,0),
            ('i4',2010,16,1,1,0,1),('i4',2012,18,1,1,0,1),
            ('i5',2004,19,1,1,0,1),('i6',2010,19,1,1,0,1),
            ('i7',2012,18,1,0,0,0),('i8',2010,18,1,0,0,0),
            ('i9',2008,18,1,1,1,0),('i9',2010,20,0,'','','')])
        jf=['child_id','survey_year','job_record_id','employer_uid','occupation_frame','occupation_code','current_job','wage_observed']
        records=[('i1',2008,'r1','e1','FRAME_A','1010',1,1),('i1',2010,'r1','e1','FRAME_A','1010',1,1),
                 ('i2',2010,'r1','e2','FRAME_A','9990',1,1), # unmapped => unknown
                 ('i3',2010,'r1','e3','FRAME_A','0020',1,1),
                 ('i4',2010,'r1','e4','FRAME_A','1010',1,1),('i4',2012,'r1','e4','FRAME_A','1010',1,1), # prior IT
                 ('i5',2004,'r1','e5','FRAME_A','1010',1,1),('i6',2010,'r1','e6','FRAME_A','1010',1,1),
                 ('i7',2012,'r1','e7','FRAME_A','1010',1,0),('i7',2012,'r2','e8','FRAME_A','9990','',0)]
        write(f/'jobs.csv',jf,records)
        write(f/'occupation_crosswalk.csv',['occupation_frame','occupation_code','classification'], [('FRAME_A','1010','IT_CORE'),('FRAME_A','0020','NON_IT')])
        a=t/'counts';run(['Rscript','--vanilla',str(AUDIT),str(f),str(a),'--fixture'])
        q=tally(a/'counts.tsv')
        check(q['people_total']==9 and q['primary_birth_and_baseline_eligible']==7 and q['people_valid_backward_age_7_11_fallback_only']==1,'eligible age window, birth restriction, fallback separate')
        check(q['known_pre18_recorded_it_excluded']==1 and q['primary_first_observed_it_to_age25_inclusive']==2, 'distinct observed IT entrants, pre-18 exclusion, repeated employer dedup')
        check(q['primary_unknown_recorded_occupation_waves']==2 and q['primary_no_recorded_it_waves']==3, 'unknown code/incomplete roster not treated as non-IT')
        check(q['first_it_next_interview_current_it']==1 and q['first_it_no_later_interview']==1, 'persistence eligibility counted from next interviewed wave')
        check(q['primary_baseline_with_valid_forward_same_wave']==6, 'same-wave forward score coverage')
        with (a/'baseline_span_marginal.tsv').open() as fp: dist={int(r['backward_raw']):int(r['count']) for r in csv.DictReader(fp,delimiter='\t')}
        check(dist[4]==1 and dist[12]==0, 'earliest valid baseline rather than max raw score')
        check('NO_SCORE_OUTCOME_ASSOCIATION_FITTED' in (a/'STATUS.txt').read_text() and 'SYNTHETIC_FIXTURE_ONLY' in (a/'STATUS.txt').read_text(), 'no regression or empirical claims')
        check(all('child_id' not in p.read_text() and 'i1' not in p.read_text() for p in a.iterdir()), 'aggregate-only audit output')
        run(['Rscript','--vanilla',str(AUDIT),str(f),str(a),'--fixture'],ok=False)
        check(q==tally(a/'counts.tsv'),'existing audit output refused without overwrite')
        write(f/'jobs.csv',jf,records+[records[0]])
        run(['Rscript','--vanilla',str(AUDIT),str(f),str(t/'dupjob'),'--fixture'],ok=False)
        check(not (t/'dupjob').exists(),'duplicate canonical job row refused')
        write(f/'jobs.csv',jf,records+[('i9',2010,'r1','e9','FRAME_A','1010',1,1)])
        run(['Rscript','--vanilla',str(AUDIT),str(f),str(t/'noninterviewjob'),'--fixture'],ok=False)
        check(not (t/'noninterviewjob').exists(),'job attached to noninterview refused')
        write(f/'jobs.csv',jf,records)
        write(f/'assessments.csv',['child_id','survey_year','age_months','backward_raw','forward_raw'],[('i1',2000,120,-7,7)])
        run(['Rscript','--vanilla',str(AUDIT),str(f),str(t/'negative'),'--fixture'],ok=False)
        check(not (t/'negative').exists(),'unmapped raw missing code refused')
    print(f'QUALIFIED {checks} SYNTHETIC CHECKS; no empirical data admitted')

if __name__=='__main__': main()
