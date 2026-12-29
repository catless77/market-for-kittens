"""Finite precision menu and fixed-price conditional certificates.
Only re-solve where an inherited certified upper does not already close.
No assumption that gross-optimal welfare witnesses cover reliability cost.
"""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys,json
import econ15 as ec
from functools import lru_cache
H=Path(__file__).resolve().parent
REF=H/'inputs/m14-reference'
saved=sys.path[:];sys.path.insert(0,str(REF))
import model14 as m
sys.path[:]=saved
Z,O,B,T=m.Z,m.O,m.B,m.T
R=H/'m15-results';CFG=json.loads((H/'inputs/design.json').read_text())
TOL=Q(CFG['absolute_gap']);G=m.groups();TECH=m.techs();GAMES=m.setup();SCH=m.n.design()['schedules']
PRI14=m.read(REF/'m14-results/frontier.csv')
PRI13=m.read(REF/'inputs/m13-reference/m13-results/frontier.csv')
K14={(r['group'],r['technology'],r['objective'],r['radius']):r for r in PRI14 if r['level']=='benchmark'}
K13={(r['group'],r['technology'],r['objective'],r['level']):r for r in PRI13}
FIELDS=('schedule','pool','team_rate','rate_lo','rate_hi','q0','signing','firm','joint','worker','false_victims','all_cooperate')
def write(name,rows,fields=None):
    with (R/name).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=fields or list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
def original(gn,tn,obj,tier):
    name=tier['name'];d=Q(tier['radius'])
    if name=='off':return K13[gn,tn,obj,'zero_benchmark' if obj=='joint' else 'benchmark'],'M13'
    if name=='exact':return K13[gn,tn,obj,'benchmark'],'M13'
    return K14[gn,tn,obj,str(d)],'M14'
def actual(gn,tn,r,d):
    v=m.exact(GAMES[gn,r['schedule']],TECH[tn],Q(G[gn]['false_cap']),Q(r['pool']),Q(r['team_rate']),Q(r['q0']),d)
    if v:return dict(schedule=r['schedule'],**v)
def seeds(gn,tn,tier):
    d=Q(tier['radius']);out=[]
    for r in (PRI14 if d else PRI13):
        if (r['group'],r['technology'])!=(gn,tn) or not r['lower']:continue
        if d and Q(r['radius'])!=d:continue
        if tier['name']=='off' and Q(r['team_rate']):continue
        z=actual(gn,tn,r,d)
        if z:out.append(z)
    return out
@lru_cache(maxsize=1800)
def prep(gn,sch,h,pc):return m.prepare(GAMES[gn,sch],h,pc)
def gridfloor(v):return Q((v*10**9)//1,10**9)
def optimize(gn,tn,obj,tier,price,bank,prior):
    d=Q(tier['radius']);c=ec.cost(price,tier);cap=Q(G[gn]['false_cap']);tech=TECH[tn]
    upper=Q(prior['upper']);other='joint' if obj=='firm' else 'firm'
    ident=dict(group=gn,technology=tn,objective=obj,tier=tier['name'],price=price)
    best=max((r for r in bank if ec.admitted(r,c)),key=lambda r:r[obj],default=None)
    def inc():return best[obj] if best else c
    def accept(z):
        nonlocal best
        if z and ec.admitted(z,c) and (best is None or z[obj]>best[obj]):
            assert z[obj]<=upper,('inherited upper contradicted',ident)
            best=z;bank.append(z)
    pcs=ec.pieces(tier,m)
    def target():return gridfloor(inc()+TOL)
    def test(s,pc,l,h,thr,coop=False):
        f,j=ec.thresholds(obj,c,thr)
        return m.solve(prep(gn,s,h,pc),h,pc,m.n.fee(tech,l),f,j,cap,coop)
    def tryq(s,pc,q,thr):
        if not B<=q<=O:return
        st=test(s,pc,q,q,thr,True)
        if st is None:return
        p,t=m.g.centroid(st[0])
        b=actual(gn,tn,dict(schedule=s,pool=p,team_rate=t,q0=q),d)
        assert b and b[obj]>=thr and ec.admitted(b,c)
        accept(b)
    # First attempt at the exact inherited quality, trying all applicable
    # nominal pieces. This often restores participation without extra fees.
    if upper-inc()>TOL:
        q=Q(prior['q0']);s=prior['schedule']
        for pc in pcs:
            for thr in (Q(prior['lower']),max(c,upper-TOL)):
                tryq(s,pc,q,thr)
    leaves=[];ub=upper;basis='FROZEN_UPPER'
    if best is None or upper-inc()>TOL:
        # Full branch-and-bound of the conditional gross objective. All roots
        # are included even if a frozen unconditional upper is also available.
        basis='CONDITIONAL_COVER'
        order=sorted(SCH,key=lambda s:(s!=prior['schedule'],s!='low_burden',s))
        for sch in order:
            gs=GAMES[gn,sch];qh=m.qcap(gs,tech,c if obj=='firm' else Z,cap)
            for pc in pcs:
                key=dict(**ident,schedule=sch,piece=pc[0])
                if qh is None:
                    leaves.append(dict(**key,path='',q_lo='',q_hi='',threshold='',kind='NO_WELFARE_CAP'));continue
                stack=[('',B,qh)];tried=set();nodes=0
                while stack:
                    path,lo,hi=stack.pop();nodes+=1
                    # If the global frozen bound has already closed the gap
                    # it is a valid proof for every remaining quality cell.
                    if best and upper-inc()<=TOL:
                        leaves.append(dict(**key,path=path,q_lo=lo,q_hi=hi,threshold=upper,kind='FROZEN'));continue
                    thr=target() if best else c
                    if test(sch,pc,lo,hi,thr) is None:
                        leaves.append(dict(**key,path=path,q_lo=lo,q_hi=hi,threshold=thr,kind='BOUND'));continue
                    mid=(lo+hi)/2
                    qcap=m.qcap(gs,tech,c if obj=='firm' else thr,cap)
                    qts=[hi,mid,lo] if obj=='firm' else [lo,mid,hi]
                    if qcap is not None and lo<=qcap<=hi:qts.insert(0,qcap)
                    for q in qts:
                        if q not in tried:
                            tried.add(q);tryq(sch,pc,q,thr)
                    thr=target() if best else c
                    if test(sch,pc,lo,hi,thr) is None:
                        leaves.append(dict(**key,path=path,q_lo=lo,q_hi=hi,threshold=thr,kind='BOUND'));continue
                    if best and upper-inc()<=TOL:
                        leaves.append(dict(**key,path=path,q_lo=lo,q_hi=hi,threshold=upper,kind='FROZEN'));continue
                    if len(path)>=CFG['max_depth'] or nodes+len(stack)>=CFG['max_nodes_per_piece'] or lo==hi:
                        leaves.append(dict(**key,path=path,q_lo=lo,q_hi=hi,threshold=upper,kind='FROZEN'));continue
                    children=[(path+'0',lo,mid),(path+'1',mid,hi)]
                    if obj=='joint':children.reverse()
                    stack.extend(children)
        bound=max([inc(),*[r['threshold'] for r in leaves if r['threshold']!='']])
        ub=min(upper,bound)
    assert best is not None,('no feasible lower',ident)
    assert ub>=best[obj]
    out=dict(**ident,radius=d,weight=Q(tier['weight']),cost=c,source=original(gn,tn,obj,tier)[1],source_level=prior['level'],source_upper=upper,basis=basis,gross_lower=best[obj],gross_upper=ub,net_lower=ec.net(best[obj],c),net_upper=ec.net(ub,c),gap=ub-best[obj],verdict='GAP_CERTIFIED' if ub-best[obj]<=TOL else 'BOUNDED_GAP',leaves=len(leaves))
    out.update({k:best[k] for k in FIELDS})
    return out,leaves
def run():
    global R
    if len(sys.argv)>1 and sys.argv[1]=='--out':
        R=Path(sys.argv[2]);R.mkdir(parents=True,exist_ok=True);chosen=sys.argv[3:]
    else:chosen=sys.argv[1:]
    rr=[];proof=[]
    for gn in m.n.design()['groups']:
        for tn in TECH:
            if chosen and gn+':'+tn not in chosen:continue
            for tier in CFG['tiers']:
                bank=seeds(gn,tn,tier)
                for obj in ('firm','joint'):
                    prior,_=original(gn,tn,obj,tier)
                    for price in map(Q,CFG['prices']):
                        row,leaves=optimize(gn,tn,obj,tier,price,bank,prior)
                        rr.append(row);proof.extend(leaves)
                        print(gn,tn,tier['name'],obj,price,row['verdict'],float(row['net_lower']),float(row['net_upper']),len(leaves),flush=True)
            write('tier-frontier.csv',rr)
            write('conditional-cover.csv',proof,('group','technology','objective','tier','price','schedule','piece','path','q_lo','q_hi','threshold','kind'))
if __name__=='__main__':run()
