#!/usr/bin/env python3
"""Schema-bound blind CodeBench audit. Source data stay private. No association model.
Provisional against public documentation; actual-format differences require admission review."""
import argparse, csv, gzip, hashlib, io, json, os, re, tarfile
from collections import Counter, defaultdict
from pathlib import Path, PurePosixPath
from codebench_rules import assessment, landmark, submissions, task_signal, features, exam_grade

EXPECTED={'2018-1':(465,9),'2019-1':(489,9)}
F=['log_tasks','log_submissions','log_days','mean_first','first_full','mean_improvement']
# Recognize only exact known path suffixes; do not extract archive files.
META=re.compile(r'^(2018-1|2019-1)/(\d+)/(?:assessments|assignments)/(\d+)\.data$')
USER=re.compile(r'^(2018-1|2019-1)/(\d+)/users/(\d+)(?:/|$)')
EXEC=re.compile(r'^(2018-1|2019-1)/(\d+)/users/(\d+)/executions/(\d+)_(\d+)\.log$')
GRADE=re.compile(r'^(2018-1|2019-1)/(\d+)/users/(\d+)/grades/(\d+)\.log$')
def path(name,sem):
    p=PurePosixPath(name)
    if p.is_absolute() or '..' in p.parts or '\\' in name:raise ValueError('unsafe tar member')
    ix=[i for i,x in enumerate(p.parts) if x==sem]
    if len(ix)!=1:return None
    return '/'.join(p.parts[ix[0]:])
def walk(file,sem):
    seen=set()
    # Read through gzip trailer even if tar terminates before end to verify CRC.
    with gzip.open(file,'rb') as gz:
        with tarfile.open(fileobj=gz,mode='r|') as t:
            for m in t:
                name=path(m.name,sem)
                if m.issym() or m.islnk() or not (m.isdir() or m.isfile()):
                    raise ValueError('unsupported non-regular tar member')
                if name is None:continue
                if m.isfile():
                    if name in seen:raise ValueError('duplicate logical file')
                    seen.add(name)
                yield t,m,name
        while gz.read(1048576):pass

def read(t,m):
    if not m.isfile() or m.size>64*1024*1024: raise ValueError('oversized/invalid relevant member')
    b=t.extractfile(m).read()
    if len(b)!=m.size:raise ValueError('short relevant member')
    # Strict UTF-8; alternative encoding is an explicit schema decision.
    return b.decode('utf-8-sig')

def inspect(file,sem):
    with open(file,'rb') as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
    d=defaultdict(dict); people=set(); counts=Counter(); problems=Counter()
    for t,m,n in walk(file,sem):
        counts['logical_members']+=1
        u=USER.match(n)
        if u:people.add((u[2],u[3]))
        q=META.fullmatch(n)
        if q:
            counts['assessment_files']+=1
            if q[3] in d[q[2]]:raise ValueError('duplicate assessment')
            try:
                v=assessment(read(t,m),allow_incomplete=True)
                d[q[2]][q[3]]=v
                if not v.membership_valid: counts['assessment_membership_incomplete']+=1
            except (ValueError,UnicodeError) as err:
                # Any unknown assessment may be target or define t0. Do not ignore.
                problems['assessment_schema_invalid']+=1
                d[q[2]][q[3]]=None
    classes={c for c,p in people}
    targets={}
    for c in sorted(classes):
        aa=d.get(c,{})
        if not aa or any(a is None for a in aa.values()):
            problems['class_metadata_unresolved']+=1;continue
        lm=landmark(aa)
        if lm:
            relevant=[a for k,a in aa.items() if k==lm[2] or (a.kind=='homework' and a.start<lm[1])]
            if any(not a.membership_valid for a in relevant):
                counts['classes_relevant_membership_unresolved']+=1;continue
            targets[c]=lm
            if any(a.kind=='exam' and a.start<lm[1] for a in aa.values()):
                counts['classes_exam_before_landmark']+=1
    counts.update({'source_records':len(people),'source_recorded_ids':len({p for c,p in people}),
                   'source_classes':len(classes),'classes_with_target':len(targets)})
    counts['catalog_people_expected'],counts['catalog_classes_expected']=EXPECTED[sem]
    if (len({p for c,p in people}),len(classes))!=EXPECTED[sem]:
        problems['catalog_count_mismatch']+=1
    by_id=Counter(p for c,p in people)
    duplicates={p for p,n in by_id.items() if n>1}
    counts['multiclass_ids']=len(duplicates)
    return dict(semester=sem,file=file,sha256=digest,bytes=file.stat().st_size,
                people=people,duplicates=duplicates,assessments=d,targets=targets,counts=counts,problems=problems)

def cohort(s,excluded):
    people=s['people']; pp=s['problems']; cnt=s['counts']; ass=s['assessments']; target=s['targets']
    early=defaultdict(list); observed=defaultdict(set); grades={}; attempted=set(); unlinked_target=set()
    for t,m,n in walk(s['file'],s['semester']):
        # Only parse selected homework and target exam files; late grades and code states are not read.
        ex=EXEC.fullmatch(n); gr=GRADE.fullmatch(n)
        if ex:
            _,c,p,a,e=ex.groups()
            if c not in target or p in excluded:continue
            t0,L,k=target[c]
            meta=ass[c].get(a)
            if meta is None:
                pp['execution_assessment_unlinked']+=1;continue
            if not (a==k or meta.kind=='homework' and meta.start<L):continue
            try: ev=submissions(read(t,m))
            except (ValueError,UnicodeError):
                pp['execution_schema_unresolved']+=1;continue
            if int(e) not in meta.exercises:
                cnt['unlinked_relevant_execution_files']+=1
                if a==k and any(meta.start<=ts<=meta.end for ts,sc in ev):
                    cnt['unlinked_exam_submitted_files']+=1;unlinked_target.add((c,p))
                elif a!=k and any(meta.start<=ts<=meta.end and ts<L for ts,sc in ev):
                    cnt['unlinked_early_submitted_files']+=1
                continue
            if a==k:
                if any(meta.start<=ts<=meta.end for ts,sc in ev):attempted.add((c,p))
                continue
            if any(meta.start<=ts<=meta.end and ts<L for ts,sc in ev):
                observed[(c,p)].add((a,e))
            ts=task_signal(ev,meta,L)
            if ts is not None: early[(c,p)].append(ts)
            elif any(meta.start<=v<=meta.end and v<L for v,sc in ev):
                cnt['invalid_early_tasks']+=1
        elif gr:
            _,c,p,a=gr.groups()
            if c not in target or p in excluded or a!=target[c][2]:continue
            try:
                val=exam_grade(read(t,m))
                if val[1]!=ass[c][a].n_blocks:raise ValueError('exam block count mismatch')
                grades[c,p]=val
            except (ValueError,UnicodeError):cnt['target_grade_invalid_or_blank']+=1
    out=[]
    for c,p in sorted(people):
        if p in excluded:
            cnt['record_excluded_ambiguous_or_overlap']+=1;continue
        if c not in target:
            cnt['record_no_target']+=1;continue
        cnt['target_records']+=1
        key=(c,p)
        if observed[key]:cnt['any_early_submission']+=1
        if key in attempted:cnt['any_target_submission']+=1
        v=features(early[key])
        if v is None:
            cnt['early_below_three_valid_tasks']+=1;continue
        cnt['early_qualified']+=1
        if key in unlinked_target:
            cnt['early_qualified_exam_unlinked_unresolved']+=1;continue
        if key not in attempted:
            cnt['early_qualified_exam_unobserved']+=1;continue
        cnt['early_qualified_exam_submitted']+=1
        if key not in grades:
            cnt['early_qualified_exam_grade_unresolved']+=1;continue
        y,n=grades[key]
        cnt['model_ready']+=1
        out.append(dict(student=p,section=c,semester=s['semester'],n_tasks=len(early[key]),exam_score=y,**v))
    assert cnt['target_records']==cnt['early_below_three_valid_tasks']+cnt['early_qualified']
    assert cnt['early_qualified']==cnt['early_qualified_exam_unobserved']+cnt['early_qualified_exam_unlinked_unresolved']+cnt['early_qualified_exam_grade_unresolved']+cnt['model_ready']
    # Audit support only, not score–feature associations.
    sections=Counter(r['section'] for r in out)
    cnt['model_ready_classes']=len(sections)
    cnt['model_ready_max_class_size']=max(sections.values(),default=0)
    cnt['distinct_target_scores']=len({r['exam_score'] for r in out})
    return out

def main():
    p=argparse.ArgumentParser()
    p.add_argument('development',type=Path);p.add_argument('holdout',type=Path);p.add_argument('out',type=Path)
    a=p.parse_args();os.umask(0o077);a.out.mkdir(mode=0o700,parents=True,exist_ok=False)
    d,h=inspect(a.development,'2018-1'),inspect(a.holdout,'2019-1')
    overlap={p for c,p in d['people']} & {p for c,p in h['people']}
    d['counts']['raw_cross_semester_id_overlap']=len(overlap);h['counts']['raw_cross_semester_id_overlap']=len(overlap)
    da,ha=cohort(d,d['duplicates']),cohort(h,h['duplicates']|overlap)
    assert not ({r['student'] for r in da}&{r['student'] for r in ha})
    for s,rows,n in [(d,da,100),(h,ha,75)]:
        c=s['counts'];issues=s['problems']
        if len(rows)<n:issues['model_ready_guard_failed']+=1
        if c['model_ready_classes']<5:issues['class_support_guard_failed']+=1
        if 2*c['model_ready_max_class_size']>len(rows):issues['class_concentration_guard_failed']+=1
        if c['distinct_target_scores']<5:issues['score_support_guard_failed']+=1
        with (a.out/(s['semester']+'-PRIVATE-rows.csv')).open('w',newline='') as f:
            w=csv.DictWriter(f,fieldnames=['student','section','semester','n_tasks','exam_score']+F);w.writeheader();w.writerows(rows)
    summary={}
    for s in (d,h):
        summary[s['semester']]=dict(sha256=s['sha256'],bytes=s['bytes'],counts=dict(s['counts']),issues=dict(s['problems']))
    support_pass=not d['problems'] and not h['problems']
    summary.update(support_guard_pass=support_pass,source_independent_reconstruction='PENDING',
                   empirical_fit_admitted=False,score_outcome_association_fitted=False)
    (a.out/'blind-support.json').write_text(json.dumps(summary,indent=2,sort_keys=True)+'\n')
    print('Blind audit complete; support guard '+('PASS, independent correspondence pending' if support_pass else 'FAIL')+'; no model fit.')
if __name__=='__main__':main()
