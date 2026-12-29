"""Conservative, source-example-based CodeBench 1.81 parsing; qualification pending."""
from dataclasses import dataclass
from datetime import datetime, timedelta
from collections import defaultdict
import re, math
from statistics import mean

@dataclass(frozen=True)
class Assessment:
    kind: str
    start: datetime
    end: datetime
    exercises: frozenset[int]
    n_blocks: int
    membership_valid: bool

def dt(s):
    # Source wall clock; minute/second precision; no implicit timezone conversion.
    if not re.fullmatch(r'\d{4}-\d{1,2}-\d{1,2} \d{1,2}:\d{2}(?::\d{2})?',s.strip()):
        raise ValueError("unsupported date")
    return datetime.strptime(s.strip(), '%Y-%m-%d %H:%M:%S' if s.count(':')==2 else '%Y-%m-%d %H:%M')

def one(text, key):
    vals=re.findall(r'^---- '+re.escape(key)+r':[ \t]*([^\r\n]+)$',text,re.M)
    if len(vals)!=1: raise ValueError('missing or duplicate field: '+key)
    return vals[0].strip()

def assessment(text, *, allow_incomplete=False):
    kind=one(text,'type').lower()
    if kind not in ('homework','exam'): raise ValueError('unrecognized type')
    if not re.fullmatch(r'Python\s*3(?:\.\d+)?',one(text,'language'),re.I):
        raise ValueError('not verified Python 3')
    s,e=dt(one(text,'start')),dt(one(text,'end'))
    if e<=s: raise ValueError('nonpositive schedule interval')
    n=int(one(text,'total_exercises'))
    rows=re.findall(r'^---- exercise[ \t]+(\d+):[ \t]*([0-9]+(?:[ \t]+or[ \t]+[0-9]+)*)[ \t]*$',text,re.M)
    ex=[int(x) for _,v in rows for x in re.findall(r'\d+',v)]
    valid=(n>0 and len(rows)==n and sorted(int(i) for i,_ in rows)==list(range(1,n+1))
           and bool(ex) and min(ex)>0 and len(ex)==len(set(ex)))
    if not valid and not allow_incomplete: raise ValueError('invalid exercise roster')
    return Assessment(kind,s,e,frozenset(ex) if valid else frozenset(),n,valid)

def landmark(assessments):
    h=[a.start for a in assessments.values() if a.kind=='homework']
    if not h: return None
    t0=min(h); cutoff=t0+timedelta(days=14)
    eligible=sorted((a.start,k) for k,a in assessments.items()
        if a.kind=='exam' and cutoff+timedelta(days=7)<=a.start<=cutoff+timedelta(days=56))
    if not eligible or len(eligible)>1 and eligible[0][0]==eligible[1][0]:return None
    target=eligible[0][1]
    return t0,cutoff,target

def submissions(text):
    """Returns dated submissions only. A complete block must have one final grade.
    Reject malformed or unknown record syntax: no silent dropped lines or favorable
    grade selection. Raw code/test output remains private."""
    # The producer's documented block delimiter, length intentionally not assumed.
    # Require at least 8 repetitions and full-line delimiter.
    lines=text.splitlines()
    blocks=[]; block=[]
    for line in lines:
        if re.fullmatch(r'\*(?:-\*){8,}',line.strip()):
            if block: blocks.append(block);block=[]
        else:
            block.append(line)
    if block:
        # Some producers may omit a final separator; accept a full final block.
        if any(x.strip() for x in block): blocks.append(block)
    out=[]
    for b in blocks:
        while b and not b[0].strip(): b.pop(0)
        while b and not b[-1].strip(): b.pop()
        if not b:continue
        m=re.fullmatch(r'== (TEST|SUBMITION|SUBMISSION) \(([^)]+)\)',b[0].strip())
        if not m: raise ValueError('unrecognized execution block header')
        t=dt(m.group(2))
        if any(re.match(r'^== (TEST|SUBMITION|SUBMISSION) \(',x) for x in b[1:]):
            raise ValueError('nested record marker')
        if m.group(1)=='TEST': continue
        grades=[i for i,x in enumerate(b) if x.strip()=='-- GRADE:']
        score=None
        if grades==[len(b)-2]:
            g=re.fullmatch(r'([0-9]+(?:[.,][0-9]+)?)%',b[-1].strip())
            if g:
                v=float(g[1].replace(',','.'))
                if 0<=v<=100:score=v/100
        out.append((t,score))
    return out

def task_signal(events, a, cutoff):
    """Events outside the fixed early window cannot change features."""
    # Source seconds precision; canonical decision cutoff is exclusive.
    in_time=[(t,s) for t,s in events if a.start<=t<=a.end and t<cutoff]
    if not in_time: return None
    by=defaultdict(set)
    for t,s in in_time: by[t].add(s)
    if any(len(s)!=1 or None in s for s in by.values()): return None
    times=sorted(by); scores=[next(iter(by[t])) for t in times]
    return scores[0],max(scores)-scores[0],times

def features(tasks):
    if len(tasks)<3:return None
    first=[x[0] for x in tasks]
    times=[t for x in tasks for t in x[2]]
    return dict(log_tasks=math.log1p(len(tasks)), log_submissions=math.log1p(len(times)),
      log_days=math.log1p(len({t.date() for t in times})),
      mean_first=mean(first),first_full=mean(v==1 for v in first),
      mean_improvement=mean(x[1] for x in tasks))

def exam_grade(text):
    # Grade data are not final_grade.data, and must be coherent counts.
    headers=re.findall(r'^---- (?:grade \(0-10\)|final score  \(0-10\)):[ \t]*([^\r\n]+)$',text,re.M)
    if len(headers)!=1: raise ValueError('missing or duplicate grade header')
    score=float(headers[0].strip().replace(',','.'))
    n,c,i,b=(int(one(text,k)) for k in ('number of exercises','correct','incorrect','blank'))
    if not math.isfinite(score) or not 0<=score<=10 or min(n,c,i,b)<0 or n!=c+i+b or n<=0 or c+i<=0:
        raise ValueError('invalid or blank exam grade')
    return score/10,n
