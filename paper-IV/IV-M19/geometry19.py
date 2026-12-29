"""Referee-response geometry, frozen M18/M17 inputs. No changed model."""
from pathlib import Path
from fractions import Fraction as Q
from itertools import product
from functools import lru_cache
from collections import defaultdict
import csv,sys,json
H=Path(__file__).resolve().parent
OLD=H/'inputs/m18-reference'
FROZEN=OLD/'inputs/frozen'
M17=FROZEN/'IV-M17'
M16=M17/'inputs/m16-reference'
M15=M16/'inputs/m15-reference'
M14=M15/'inputs/m14-reference'
M13=M14/'inputs/m13-reference'
sys.path.insert(0,str(M17))
import audit17 as v
sys.path.pop(0)
a=v.a.a;u=v.a.u
Z,O,B,P,T,K=u.Z,u.O,u.B,u.P,u.T,u.K
GROUPS={g:v.GROUPS[g] for g in v.D9["groups"]};TECH=v.TECH;TIERS=v.TIERS;SCH=v.D9['schedules'];GAMES=v.CACHE
CFG=v.CFG;RADII=(Z,Q('1/1000'),Q('1/400'),Q('1/200'))
REFS={tuple(r[k] for k in v.REFKEY):r for r in v.read(M16/'m16-results/reference.csv')}
POL={tuple(r[k] for k in v.DK):r for r in v.read(M17/'m17-results/policy.csv')}
ATT={tuple(r[k] for k in v.AK):r for r in v.read(M17/'m17-results/attempts.csv') if r['verdict']=='ACCEPTED'}
def read(path):
    with path.open(newline='') as f:return list(csv.DictReader(f))
def index(rows,keys):
    out={}
    for r in rows:
        k=tuple(r[i] for i in keys)
        assert k not in out,('duplicate',k)
        out[k]=r
    return out
def write(dest,name,rows):
    dest.mkdir(exist_ok=True,parents=True)
    assert rows
    with (dest/name).open('w',newline='') as f:
        out=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');out.writeheader();out.writerows(rows)
def pcs(tier,d):
    return v.a.pieces(tier,d)
def cap(g):
    return Q(GROUPS[g]['false_cap'])
def bounds(g,s,t,j):
    return a.cap_quality(GAMES[g,s],TECH[t],j,cap(g))
@lru_cache(maxsize=6000)
def prep(g,s,h,pc):
    return u.prepare(GAMES[g,s],h,pc)
def simultaneous_empty(g,s,t,lo,hi,pc,f,j):
    return u.no_feasible(prep(g,s,hi,pc),hi,pc,a.fee(TECH[t],lo),f,j,cap(g))
def corner_empty(g,s,t,lo,hi,pc,j):
    """No financial participation at all. For a contract in this quality
    cell, hi and 1 are mandatory delivered qualities. For each, the
    clipped delivered-rate endpoints are mandatory. Undercharged quality
    fee at lo is optimistic. At each scenario/corner at least one safe,
    productive, nonharmful weak pure response must meet the joint floor.
    Ignore other ties and interior coverage (necessary relaxation).
    Keep a single p, nominal s across all corners/scenarios.
    """
    poly=u.domain(pc);_,_,_,rl,rh=pc;opts=[];fee=a.fee(TECH[t],lo)
    for game in GAMES[g,s]:
        good=[ab for ab,z in game.items() if a.allowed(z,fee,j,cap(g))]
        if not good:return True
        for q,r in product((hi,O),(rl,rh)):
            cs=[]
            for ab in good:
                ls=u.simplify([u.substitute(u.endpoint(line,q),r) for line in u.devs(game,ab)],poly)
                if ls is not None and a.intersect(poly,ls):cs.append(ls)
            if not cs:return True
            cs=tuple(sorted(set(cs)))
            if len(cs)==1:
                poly=a.intersect(poly,cs[0])
                if not poly:return True
            else:opts.append(cs)
    opts=sorted(set(opts),key=lambda cs:(len(cs),cs))
    def any_branch(i,poly):
        while i<len(opts):
            branches=list(dict.fromkeys(z for ls in opts[i] if (z:=a.intersect(poly,ls))))
            if not branches:return False
            if poly in branches:i+=1;continue
            if len(branches)==1:poly=branches[0];i+=1;continue
            return any(any_branch(i+1,p) for p in branches)
        return bool(poly)
    return not any_branch(0,poly)
def covers(g,t,tier,d,j,test,meta):
    rows=[]
    for sch,pc in product(SCH,pcs(tier,d)):
        base=dict(**meta,schedule=sch,piece=pc[0])
        root=bounds(g,sch,t,j)
        if root is None:
            rows.append(dict(**base,path='',q_lo='',q_hi='',kind='NO_WELFARE_CAP'));continue
        stack=[('',B,root)];nn=0
        while stack:
            path,lo,hi=stack.pop();nn+=1
            if test(sch,pc,lo,hi):
                rows.append(dict(**base,path=path,q_lo=lo,q_hi=hi,kind='EXCLUDED'));continue
            if len(path)>=20 or nn+len(stack)>=4096 or lo==hi:
                rows.append(dict(**base,path=path,q_lo=lo,q_hi=hi,kind='OPEN'));continue
            mid=(lo+hi)/2
            stack.extend([(path+'1',mid,hi),(path+'0',lo,mid)])
    return rows
def conflict_jobs():
    p13=index(read(M13/'m13-results/frontier.csv'),('group','technology','objective','level'))
    p14=index(read(M14/'m14-results/frontier.csv'),('group','technology','objective','level','radius'))
    for g,t,d in product(GROUPS,TECH,RADII):
        ws=[p13[g,t,o,'benchmark'] if d==Z else p14[g,t,o,'benchmark',str(d)] for o in ('firm','joint')]
        for ob,r in zip(('firm','joint'),ws):
            status,z=u.actual(GAMES[g,r['schedule']],TECH[t],cap(g),*[Q(r[k]) for k in ('pool','team_rate','q0')],d,Q(r['signing']))
            assert status=='PASS' and z[ob]==Q(r['lower']),('source benchmark not attained',g,t,d,ob)
        f,j=[Q(99,100)*Q(r['lower']) for r in ws]
        meta=dict(group=g,technology=t,radius=d,firm_threshold=f,joint_threshold=j,source='M13' if d==Z else 'M14')
        yield (g,t,d,f,j,meta)
def simultaneous(dest):
    decisions=[];leaves=[]
    for g,t,d,f,j,meta in conflict_jobs():
        ll=covers(g,t,'exact' if d==Z else 'coarse',d,j,lambda s,pc,lo,hi:simultaneous_empty(g,s,t,lo,hi,pc,f,j),meta)
        op=sum(x['kind']=='OPEN' for x in ll)
        decisions.append(dict(**meta,leaves=len(ll),open_leaves=op,verdict='OPEN' if op else 'EXCLUDED'))
        leaves.extend(ll)
        print('SIM',g,t,d,len(ll),op,flush=True)
    write(dest,'simultaneous99.csv',decisions);write(dest,'simultaneous99-cover.csv',leaves)
def physical_jobs():
    # One direct test for the first reservation-floor NO_ADOPT per physical context.
    # Any later NO_ADOPT with both regimes excluded has a greater expense and the same gate.
    roster=set(product(GROUPS,TECH,CFG['prices'],CFG['switch_costs'],CFG['worker_floors'],CFG['verification_costs']))
    assert set(POL)==roster
    for g,t,ps,ts in product(GROUPS,TECH,CFG['prices'],CFG['switch_costs']):
        k=(g,t,ps,ts)
        vv=[Q(s) for s in CFG['verification_costs'] if POL[(*k,'reservation',s)]['verdict']=='NO_ADOPT']
        if not vv:continue
        d=min(vv);ref=REFS[k];gate=Q(ref['joint_upper'])*v.A
        yield g,t,ps,ts,d,gate
def physical(dest):
    ds=[];leaves=[]
    for g,t,ps,ts,fee,gate in physical_jobs():
        for tier,z in TIERS.items():
            c=v.inside(tier,Q(ps),Q(ts));d=Q(z['radius']);j=gate+fee+c
            meta=dict(group=g,technology=t,price=ps,switch_cost=ts,verification_cost=fee,tier=tier,radius=d,tier_cost=c,gate=gate,welfare_threshold=j)
            ll=covers(g,t,tier,d,j,lambda s,pc,lo,hi:corner_empty(g,s,t,lo,hi,pc,j),meta)
            op=sum(x['kind']=='OPEN' for x in ll)
            ds.append(dict(**meta,leaves=len(ll),open_leaves=op,verdict='OPEN' if op else 'EXCLUDED'))
            leaves.extend(ll)
            print('PHYSICAL',g,t,ps,ts,fee,tier,len(ll),op,flush=True)
    write(dest,'physical.csv',ds);write(dest,'physical-cover.csv',leaves)
if __name__=='__main__':
    dest=Path(sys.argv[2]);{'simultaneous':simultaneous,'physical':physical}[sys.argv[1]](dest)
