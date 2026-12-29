#!/usr/bin/env python3
"""Independent raw-tar replay, not an aggregation of primary output.
No primary parser imports. Compares every complete-case key and six features,
exam score, class and early task count. Emits only aggregate correspondence."""
import sys,tarfile,re,datetime as D,csv,json,math,hashlib
from pathlib import Path
from collections import defaultdict,Counter
from statistics import mean

def items(path,sem):
    # Independent tar API, explicit file members, no extraction to filesystem.
    with tarfile.open(path,'r|gz') as f:
        for member in f:
            if not member.isfile():continue
            bits=member.name.split('/')
            if sem not in bits:continue
            p=bits[bits.index(sem)+1:]
            if len(p)<3:continue
            yield p,f,member
def stamp(s):
    z=s.strip().replace(' ','T',1)
    # Strict source clock at second/minute precision; equivalent independent conversion.
    nums=[int(x) for x in re.findall(r'\d+',z)]
    assert len(nums) in (5,6)
    return D.datetime(*nums)
def read(f,m):return f.extractfile(m).read().decode('utf-8-sig')
def metadata(file,sem):
    a={};enroll=set()
    for p,f,m in items(file,sem):
        if p[1]=='users' and p[0].isdigit() and p[2].isdigit():
            enroll.add((p[0],p[2]))
        if len(p)!=3 or p[1] not in ('assessments','assignments') or not re.fullmatch(r'\d+\.data',p[2]):continue
        txt=read(f,m)
        fields=defaultdict(list);slots={}
        for ln in txt.splitlines():
            if not ln.startswith('---- ') or ':' not in ln:continue
            k,v=ln[5:].split(':',1);v=v.strip()
            fields[k].append(v)
            match=re.fullmatch(r'exercise\s+(\d+)',k)
            if match:
                ix=int(match[1]);assert ix not in slots
                slots[ix]=v
        def exact(k):
            assert len(fields[k])==1
            return fields[k][0]
        typ=exact('type').lower();assert typ in ('homework','exam')
        assert re.fullmatch(r'Python\s*3(?:\.\d+)?',exact('language'),re.I)
        lo,hi=stamp(exact('start')),stamp(exact('end'));assert lo<hi
        n=int(exact('total_exercises'))
        ids=[]
        good=n>0 and sorted(slots)==list(range(1,n+1))
        if good:
            for v in slots.values():
                if not re.fullmatch(r'\d+(?:\s+or\s+\d+)*',v):
                    good=False;break
                ids.extend(int(x) for x in v.split(' or '))
        good=good and len(ids)>0 and min(ids)>0 and len(set(ids))==len(ids)
        key=(p[0],p[2][:-5]);assert key not in a
        a[key]=(typ,lo,hi,n,set(ids) if good else None)
    lm={}
    for cl in {cl for cl,p in enroll}:
        vals={k[1]:v for k,v in a.items() if k[0]==cl}
        hw=[v[1] for v in vals.values() if v[0]=='homework']
        if not hw:continue
        L=min(hw)+D.timedelta(days=14)
        exams=[(v[1],j) for j,v in vals.items() if v[0]=='exam' and L+D.timedelta(days=7)<=v[1]<=L+D.timedelta(days=56)]
        if not exams:continue
        starts=min(x[0] for x in exams);chosen=[j for t,j in exams if t==starts]
        if len(chosen)!=1:continue
        target=chosen[0]
        if any(v[4] is None for j,v in vals.items() if j==target or (v[0]=='homework' and v[1]<L)):continue
        lm[cl]=(L,target)
    return a,enroll,lm
def events(txt):
    # Independent single regex delimiter split; no student code interpreted.
    # A missing grade is distinct from an explicitly zero grade.
    for b in re.split(r'(?m)^\s*\*(?:-\*){8,}[ \t]*\r?$',txt):
        lines=b.strip().splitlines()
        if not lines:continue
        m=re.fullmatch(r'== (TEST|SUBMITION|SUBMISSION) \(([^)]+)\)',lines[0].strip())
        assert m is not None
        if m[1]=='TEST':continue
        t=stamp(m[2]);score=None
        markers=[i for i,v in enumerate(lines) if v.strip()=='-- GRADE:']
        if markers==[len(lines)-2]:
            g=re.fullmatch(r'([0-9]+(?:[.,][0-9]+)?)%',lines[-1].strip())
            if g:
                p=float(g[1].replace(',','.'))
                if 0<=p<=100:score=p/100
        yield t,score
def grade(text,n):
    fields=defaultdict(list)
    for line in text.splitlines():
        if line.startswith('---- ') and ':' in line:
            k,v=line[5:].split(':',1);fields[k].append(v.strip())
    try:
        g=fields.get('grade (0-10)',[])+fields.get('final score  (0-10)',[])
        if len(g)!=1:return None
        x=float(g[0].replace(',','.'))
        keys=['number of exercises','correct','incorrect','blank']
        if any(len(fields[k])!=1 for k in keys):return None
        nn,c,i,b=[int(fields[k][0]) for k in keys]
        if not (math.isfinite(x) and 0<=x<=10 and nn==n and min(nn,c,i,b)>=0 and nn==c+i+b and c+i>0):return None
        return x/10
    except (ValueError,TypeError):return None
def reconstruction(file,sem,meta,enroll,lm,exclude):
    tasks=defaultdict(dict);seen=defaultdict(set);linked=set();unlinked=set();grades={};cnt=Counter()
    for p,f,m in items(file,sem):
        if len(p)!=5 or p[1]!='users':continue
        cl,u=p[0],p[2]
        if u in exclude or cl not in lm:continue
        L,targ=lm[cl];kind=p[3]
        if kind=='executions':
            match=re.fullmatch(r'(\d+)_(\d+)\.log',p[4])
            if not match:continue
            aid,ex=match[1],int(match[2]);typ,lo,hi,n,allowed=meta[cl,aid]
            if not (aid==targ or typ=='homework' and lo<L):continue
            ev=[(t,s) for t,s in events(read(f,m)) if lo<=t<=hi and (aid==targ or t<L)]
            if ex not in allowed:
                if aid==targ and ev:unlinked.add((cl,u))
                continue
            if aid==targ:
                if ev:linked.add((cl,u))
                continue
            if not ev:continue
            key=(cl,u);seen[key].add((aid,ex))
            by=defaultdict(set)
            for t,s in ev:by[t].add(s)
            if not all(len(v)==1 and None not in v for v in by.values()):
                cnt['invalid_early_tasks']+=1;continue
            times=sorted(by);v=[next(iter(by[t])) for t in times]
            assert (aid,ex) not in tasks[key]
            tasks[key][aid,ex]=(v[0],max(v)-v[0],times)
        elif kind=='grades' and p[4]==targ+'.log':
            g=grade(read(f,m),meta[cl,targ][3])
            if g is not None:grades[cl,u]=g
    rows={}
    for cl,u in enroll:
        if u in exclude:cnt['record_excluded_ambiguous_or_overlap']+=1;continue
        if cl not in lm:cnt['record_no_target']+=1;continue
        cnt['target_records']+=1
        key=(cl,u)
        if seen[key]:cnt['any_early_submission']+=1
        if key in linked:cnt['any_target_submission']+=1
        ts=list(tasks[key].values())
        if len(ts)<3:cnt['early_below_three_valid_tasks']+=1;continue
        cnt['early_qualified']+=1
        if key in unlinked:cnt['early_qualified_exam_unlinked_unresolved']+=1;continue
        if key not in linked:cnt['early_qualified_exam_unobserved']+=1;continue
        cnt['early_qualified_exam_submitted']+=1
        if key not in grades:cnt['early_qualified_exam_grade_unresolved']+=1;continue
        v=[t[0] for t in ts];times=[q for _,_,x in ts for q in x]
        rows[u]=(cl,len(ts),grades[key],math.log1p(len(ts)),math.log1p(len(times)),math.log1p(len(set(t.date() for t in times))),mean(v),sum(x==1 for x in v)/len(v),mean(x[1] for x in ts))
        cnt['model_ready']+=1
    return rows,cnt
def verify(d,h,out):
    inputs={'2018-1':d,'2019-1':h};z={sem:metadata(v,sem) for sem,v in inputs.items()}
    us={sem:Counter(u for c,u in en) for sem,(a,en,lm) in z.items()}
    overlap=set(us['2018-1'])&set(us['2019-1'])
    receipt=json.loads((out/'blind-support.json').read_text())
    res={}
    actual={}
    guards={}
    keys=['n_tasks','exam_score','log_tasks','log_submissions','log_days','mean_first','first_full','mean_improvement']
    for sem,(a,en,lm) in z.items():
        ex={u for u,n in us[sem].items() if n>1}
        if sem=='2019-1':ex|=overlap
        rows,cnt=reconstruction(inputs[sem],sem,a,en,lm,ex)
        expected=receipt[sem]['counts']
        count_checks={'source_records':len(en),'source_recorded_ids':len(us[sem]),
          'source_classes':len({c for c,u in en}),'classes_with_target':len(lm),
          'raw_cross_semester_id_overlap':len(overlap),
          'multiclass_ids':sum(n>1 for n in us[sem].values()),
          'model_ready_classes':len(set(x[0] for x in rows.values())),
          'model_ready_max_class_size':max(Counter(x[0] for x in rows.values()).values(),default=0),
          'distinct_target_scores':len(set(x[2] for x in rows.values()))}
        count_checks.update(cnt)
        for k,v in count_checks.items():assert expected.get(k,0)==v,(sem,k,v,expected.get(k,0))
        data=list(csv.DictReader(open(out/(sem+'-PRIVATE-rows.csv'))))
        assert len(data)==len(rows)==len(set(r['student'] for r in data))
        for r in data:
            u=r['student'];v=rows[u]
            assert r['semester']==sem and r['section']==v[0]
            assert all(math.isclose(float(r[k]),float(x),rel_tol=0,abs_tol=1e-12) for k,x in zip(keys,v[1:])), 'row correspondence failed'
        with inputs[sem].open('rb') as f: digest=hashlib.file_digest(f,'sha256').hexdigest()
        assert digest==receipt[sem]['sha256']
        ng=100 if sem=='2018-1' else 75
        guards[sem]=dict(n_ready=len(rows)>=ng,classes=count_checks['model_ready_classes']>=5,concentration=2*count_checks['model_ready_max_class_size']<=len(rows),score_levels=count_checks['distinct_target_scores']>=5)
        res[sem]={'independently_reconstructed_complete_rows':len(rows),'count_fields_compared':len(count_checks),'exact_keys_classes_and_numeric_fields_match':True}
        actual[sem]=set(rows)
    assert not actual['2018-1']&actual['2019-1']
    score_gate_pass=all(all(v.values()) for v in guards.values())
    assert score_gate_pass==receipt['support_guard_pass']
    res.update(result='PASS',recorded_id_overlap_in_model_rows=0,independent_raw_tar_reconstruction=True,independent_numeric_guards=guards,numeric_guard_pass=score_gate_pass)
    (out/'independent-verification.json').write_text(json.dumps(res,indent=2)+'\n')
    print('PASS: independently reconstructed raw archives, support and complete row identities/features/outcomes; no fit.')
if __name__=='__main__':verify(Path(sys.argv[1]),Path(sys.argv[2]),Path(sys.argv[3]))
