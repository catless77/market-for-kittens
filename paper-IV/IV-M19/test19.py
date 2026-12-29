"""Semantic mutation tests: each corrupted object must fail at its intended gate."""
from copy import deepcopy
from audit19 import *
import audit_register19 as ar
from configure_claims19 import spec
D=H/'m19-results'
def rows(n):return read(D/(n+'.csv'))
def mutate(rs,i,**kw):
    z=list(rs);z[i]=dict(z[i],**kw);return z
def reject(label,fn,fragment):
    try:fn()
    except AssertionError as e:
        assert fragment in str(e),(label,fragment,str(e))
    else:raise AssertionError('survived '+label)
    print('KILLED',label,flush=True)
s,sl=rows('simultaneous99'),rows('simultaneous99-cover')
p,pl=rows('physical'),rows('physical-cover')
e,a,l,i=map(rows,('exclusion-mechanisms','adoption-diagnostics','eligible-inferior','incumbent-utility'))
assert check_cover(s,sl,'sim',False)==(60,643)
assert check_cover(p,pl,'phys',False)==(450,3960)
mechanisms(e,p,a,l,i)
reject('entire radius missing',lambda:check_cover([x for x in s if x['radius']!='1/1000'],[x for x in sl if x['radius']!='1/1000'],'sim',False),'complete sim decision roster')
reject('missing cover leaf',lambda:check_cover(s,sl[1:],'sim',False),'cover count')
k=next(j for j,x in enumerate(sl) if x['kind']=='EXCLUDED')
reject('open leaf disguised as complete cover',lambda:check_cover(s,mutate(sl,k,kind='OPEN'),'sim',False),'no open or unknown leaves')
reject('closed endpoint altered',lambda:check_cover(s,mutate(sl,k,q_lo='-1'),'sim',False),'exact closed endpoints')
reject('wrong simultaneous reference',lambda:check_cover(mutate(s,0,firm_threshold='1'),sl,'sim',False),'sim threshold provenance')
key=tuple(s[0][q] for q in SKEY);first=next(x for x in sl if tuple(x[q] for q in SKEY)==key);kept=[x for x in sl if not (tuple(x[q] for q in SKEY)==key and x['schedule']==first['schedule'] and x['piece']==first['piece'])]
reject('whole rate-piece erased with adjusted count',lambda:check_cover(mutate(s,0,leaves=str(int(s[0]['leaves'])-(len(sl)-len(kept)))),kept,'sim',False),'complete schedule/rate-piece roster')
reject('missing physical tier',lambda:check_cover(p[1:],[x for x in pl if tuple(x[q] for q in PKEY)!=tuple(p[0][q] for q in PKEY)],'phys',False),'complete phys decision roster')
reject('welfare gate weakened',lambda:check_cover(mutate(p,0,welfare_threshold='0'),pl,'phys',False),'physical threshold provenance')
reject('unclosed tier decision',lambda:check_cover(mutate(p,0,open_leaves='1'),pl,'phys',False),'non-exclusion/open decision')
k=next(j for j,x in enumerate(e) if x['mechanism']=='WELFARE_INFEASIBLE')
reject('reversed cost monotonicity',lambda:mechanisms(mutate(e,k,proof_origin_cost='1'),p,a,l,i),'monotone origin direction')
k=next(j for j,x in enumerate(e) if x['mechanism']=='ADOPT')
reject('nonqualifying adoption relabeled physical',lambda:mechanisms(mutate(e,k,mechanism='WELFARE_INFEASIBLE'),p,a,l,i),'impossible welfare original exclusion')
reject('positive signing transfer',lambda:mechanisms(e,p,mutate(a,0,transfer='1'),l,i),'worker funding necessary')
reject('worker floor witness fabricated',lambda:mechanisms(e,p,mutate(a,0,worker_a='1'),l,i),'both selected floors bind')
reject('eligible offer misses welfare gate',lambda:mechanisms(e,p,a,mutate(l,0,joint_net='0'),i),'eligible but inferior witness')
reject('incumbent absolute minimum decline',lambda:mechanisms(e,p,a,l,mutate(i,0,new_min_a='-1')),'absolute minimum level')
sp,reg,tex,paper=ar.load()
assert sp==spec()
ar.check_editorial(H,sp,reg,tex,paper)
reject('incorrect registered display',lambda:ar.check_editorial(H,sp,mutate(reg,0,display='99'),tex,paper),'register display')
reject('missing manuscript claim',lambda:ar.check_editorial(H,sp,reg,tex,paper.replace(r'\claim{C19}','')),'manuscript claim roster')
reject('unknown manuscript metric',lambda:ar.check_editorial(H,sp,reg,tex,paper+r'\M{bogus}'),'unknown manuscript metric')
print('PASS 18 semantic mutants killed')
