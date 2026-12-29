"""Small targeted semantic tests used both directly and by compiled mutants."""
from fractions import Fraction as Q
import copy
import model12 as x
import audit12 as a
Z=Q(0);O=Q(1);B=Q(3,4);CC=('cooperate','cooperate')
def run(m=x,au=a):
    count=0
    def ck(v,label):
        nonlocal count
        assert v,label;count+=1
    tech=m.tech();group=m.group();cap=Q(group['false_cap'])
    pair=m.families()['low_burden'];w=Q('0.07348937466')
    r=next(z for z in m.read(m.HERE/'m12-results/frontier.csv') if z['level']=='199/200' and z['menu']=='continuous')
    p,t,q,k,f,j=map(Q,(r['pool'],r['team_rate'],r['q0'],r['signing'],r['firm'],r['joint']))
    for q0 in map(Q,['3/4','4/5','7/8','9/10','1']):
        ff=m.n.fee(tech,q0)
        ck(m.fee_inverse(tech,ff)==q0,'exact progressive fee inverse')
        ck(au.inv(tech,ff)==q0,'independent fee inverse')
        ck(au.fee(tech,q0)==ff,'independent actual fee')
    ck(m.fee_inverse(tech,Q(-1)) is None,'negative fee capacity excluded')
    ck(au.inv(tech,Q(-1)) is None,'negative independent cap')
    ck(m.quality_cap(pair,w)==q,'welfare-derived cap')
    ck(m.quality_cap(m.families()['reviewed'],w) is None,'physical schedule excluded')
    raw=au.load();gs=au.games(raw,group,'low_burden')
    ck(au.cap_quality(gs,tech,w,cap)==q,'independent cap')
    for actor in ('a','b'):
        sc=next(iter(pair[0]));z,u=pair[0][sc][CC],pair[1][sc][CC]
        v=m.worker(z,u,actor,q)
        i=0 if actor=='a' else 1
        ck(v==au.at(gs[0][CC][i],q),'affine worker reward coefficient')
    z=pair[0][next(iter(pair[0]))][CC]
    ck(m.elig(z,m.n.fee(tech,q),w,cap),'eligible actual CC')
    for flag,b in [('prod',False),('harm',True),('error',O)]:
        zz=copy.copy(z);setattr(zz,flag,b)
        ck(not m.elig(zz,Z,w,cap),'reject '+flag)
    ck(not m.elig(z,Z,O,cap),'reject insufficient joint surplus')
    got=m.witness(pair,p,t,q,w)
    ck(got and got['firm']==f and got['joint']==j and got['signing']==k,'actual exact continuous contract')
    ck(got['worker']==Q(r['worker']) and got['all_cooperate']==1,'actual worker and response')
    ck(m.witness(pair,p,Q(1),q,w) is None,'outside team rate domain')
    ck(m.witness(pair,p,t,q,w+Q(1,100000)) is None,'strictly higher welfare rejects')
    g2=copy.deepcopy(pair)
    sc=next(iter(g2[0]));g2[0][sc][CC].harm=True
    ck(m.witness(g2,p,t,q,w) is None,'actual unsafe weak response rejected')
    actual=au.actual(gs,tech,cap,p,t,q,k)
    ck(actual['firm']==f and actual['joint']==j and actual['worker']==Q(r['worker']),'independent actual cash flows')
    bad=copy.deepcopy(gs);v=list(bad[0][CC]);v[8]=O;bad[0][CC]=tuple(v)
    denied=False
    try:au.actual(bad,tech,cap,p,t,q,k)
    except AssertionError:denied=True
    ck(denied,'independent unsafe actual profile rejected')
    candidate=m.feasible_candidate(pair,q,w)
    ck(candidate and candidate['firm']>Q('0.03497') and candidate['joint']>=w,'exact constructive candidate')
    # Closed singleton tie/endpoint must remain present, including q0=1.
    ck(au.interval(gs[0],CC,p,t,O)==(O,O),'singleton quality response retained')
    ck(not au.no_feasible(gs,tech,w,cap,B,q,(Z,Q(1,20)),f),'outer never excludes feasible actual contract')
    ck(bool(m.cut(m.constraints(pair,B,q,w),f)),'primary outer never excludes feasible actual contract')
    ck(bool(m.cut(m.constraints(pair,B,q,w),Q('0.037'))),'optimistic fee is at lower, not higher endpoint')
    ck(not au.no_feasible(gs,tech,w,cap,B,q,(Z,Q(1,20)),Q('0.037')),'independent fee optimism')
    ck(not m.cut(m.constraints(pair,q,q,w),Q('0.0352')),'optional scenario existence matters')
    ck(au.no_feasible(gs,tech,w,cap,q,q,(Z,Q(1,20)),Q('0.0352')),'independent optional disjunction matters')
    ck(not m.cut(m.constraints(pair,B,q,w,rate=(Z,Q(1,500))),Z),'low continuous rate menu excluded')
    ck(au.no_feasible(gs,tech,w,cap,B,q,(Z,Q(1,500)),Z),'independent low-rate exclusion')
    ck(bool(m.cut(m.constraints(pair,q,q,w),f)),'exact q outer retains witness')
    ck(not au.no_feasible(gs,tech,w,cap,q,q,(t,t),f),'fixed-rate witness remains feasible')
    ck(not m.cut(m.constraints(pair,B,q,w,rate=Q(1,1000)),Z),'fixed insufficient team rate rejected')
    # Basic independent exact clipping retains a singleton and excludes empty.
    box=((Z,Z),(O,Z),(O,O),(Z,O))
    ck(set(au.intersect(box,[(Z,-O,Z),(Z,Z,-O)]))=={(Z,Z)},'closed singleton clipping')
    ck(not au.intersect(box,[(-Q(2),O,Z)]),'infeasible halfspace')
    ck(not au.clip(box,(-Q(2),O,Z)),'direct empty clipping')
    print(f'PASS {count} targeted semantic assertions')
    return count
if __name__=='__main__':run()
