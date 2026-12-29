"""Off-cost sensitivity and robust acceptance/exclusion of reference welfare tiers."""
from pathlib import Path
from fractions import Fraction as Q
import sys,csv,json
from functools import lru_cache
import model16 as e
m=e.m; Z=e.Z;O=e.O;B=e.B;T=e.T;K=e.K
H=e.H;REF=e.M15;R=H/'m16-results';CFG=e.cfg()
M15CFG=json.loads((REF/'inputs/design.json').read_text())
NAMES=[z['name'] for z in M15CFG['tiers']];TIERS={z['name']:z for z in M15CFG['tiers']}
G=m.groups();TECH=m.techs();GAMES=m.setup();SCH=m.n.design()['schedules']
PRI=m.read(REF/'m15-results/tier-frontier.csv')
P={(r['group'],r['technology'],r['objective'],r['tier'],Q(r['price'])):r for r in PRI}
FIELDS=('schedule','pool','team_rate','rate_lo','rate_hi','q0','transfer','pre_firm','pre_joint','pre_worker_a','pre_worker_b','firm','joint','worker_a','worker_b','false_victims')
def write(name,rows,fields=None):
    with (R/name).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=fields or list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
def cost(name,price,tau):return tau if name=='off' else price*Q(TIERS[name]['weight'])
def radius(name):return Q(TIERS[name]['radius'])
@lru_cache(maxsize=6000)
def cached(g,t,name,sch,p,s,q,c,hmin,wa,wb,h):
    if name=='off':assert s==Z
    return e.evaluate(GAMES[g,sch],TECH[t],Q(G[g]['false_cap']),p,s,q,radius(name),hmin,wa,wb,c,h)
def exact(g,t,name,r,c,hmin,wa,wb,h=None):
    v=cached(g,t,name,r['schedule'],Q(r['pool']),Q(r['team_rate']),Q(r['q0']),c,hmin,wa,wb,h)
    return dict(schedule=r['schedule'],**v) if v else None
def refcase(g,t,price,tau):
    # All frozen benchmark witnesses re-evaluated at the sensitivity cost.
    lows={};ups={};actual={}
    for obj in ('firm','joint'):
        for name in NAMES:
            row=P[g,t,obj,name,price];c=cost(name,price,tau)
            v=exact(g,t,name,row,c,Z,Z,Z,Q(row['signing']))
            assert v is not None,('no-share sensitivity source infeasible',g,t,obj,name,price,tau)
            assert v[obj]==Q(row['gross_lower'])-c
            lows[obj,name]=v[obj];ups[obj,name]=Q(row['gross_upper'])-c;actual[obj,name]=v
    result=dict(group=g,technology=t,price=price,switch_cost=tau)
    for obj in ('firm','joint'):
        winner=max(NAMES,key=lambda n:lows[obj,n]);L=lows[obj,winner];U=max(ups[obj,n] for n in NAMES)
        possible=[n for n in NAMES if ups[obj,n]>=L]
        result.update({obj+'_lower':L,obj+'_upper':U,obj+'_witness_tier':winner,obj+'_possible_tiers':'|'.join(possible),obj+'_unique_tier':possible[0] if len(possible)==1 else ''})
    w=actual['firm',result['firm_witness_tier']]
    result.update(worker_a_ref=w['worker_a'],worker_b_ref=w['worker_b'])
    return result
@lru_cache(maxsize=3200)
def prep(g,s,h,pc):return m.prepare(GAMES[g,s],h,pc)
@lru_cache(maxsize=1000)
def seedrows(g,t,name):
    # Every old selected witness within this tier is available for
    # reoptimization of transfer alone; preserve deterministic ordering.
    out=[];seen=set()
    for r in PRI:
        if (r['group'],r['technology'],r['tier'])!=(g,t,name):continue
        k=tuple(r[z] for z in ('schedule','pool','team_rate','q0'))
        if k not in seen:out.append(r);seen.add(k)
    return sorted(out,key=lambda r:Q(r['joint']),reverse=True)
def thresholds(ref,worker_floor):
    eps=Q(CFG['strict_employer_improvement']);a=Q(CFG['welfare_retention'])
    wa,wb=(Z,Z) if worker_floor=='reservation' else (ref['worker_a_ref'],ref['worker_b_ref'])
    fw=ref['firm_lower']+eps;fs=ref['firm_upper']+eps
    jw=max(a*ref['joint_lower'],fw+wa+wb);js=max(a*ref['joint_upper'],fs+wa+wb)
    return fw,jw,fs,js,wa,wb
def check_case(g,t,p,tau,name,mode,wfloor,ref):
    fw,jw,fs,js,wa,wb=thresholds(ref,wfloor)
    c=cost(name,p,tau);d=radius(name);hmin=e.lower_transfer(mode,c)
    key=dict(group=g,technology=t,price=p,switch_cost=tau,tier=name,transfer_mode=mode,worker_floor=wfloor)
    row=dict(**key,cost=c,radius=d,transfer_lower=hmin,worker_a_floor=wa,worker_b_floor=wb,firm_weak=fw,joint_weak=jw,firm_strong=fs,joint_strong=js)
    src=Q(P[g,t,'firm',name,p]['source_upper'])
    # For bill-only, h>=-c/2; a feasible net contract with h<0 maps to
    # a gross no-sharing contract with h=0 and nonnegative margins.
    # This proves a necessary gross firm cap, not assuming a fixed contract.
    if mode=='bill_only' and src<fw:
        row.update(verdict='EXCLUDED',basis='GROSS_CAP',leaves=0,open_leaves=0,source_upper=src,**{z:'' for z in FIELDS})
        return row,[]
    row['source_upper']=src
    def accepted(v):
        return v is not None and v['firm']>=fs and v['joint']>=js
    def found(v,basis):
        return dict(**row,verdict='ACCEPTED',basis=basis,leaves=0,open_leaves=0,**v),[]
    for z in (P[g,t,'joint',name,p],*seedrows(g,t,name)):
        v=exact(g,t,name,z,c,hmin,wa,wb)
        if accepted(v):return found(v,'REOPTIMIZED_TRANSFER')
    pcs=e.pieces(name,d);cap=Q(G[g]['false_cap']);tech=TECH[t]
    def trial(s,pc,q):
        if not B<=q<=O:return None
        st=e.solve(prep(g,s,q,pc),q,pc,m.n.fee(tech,q),fs,js,cap,hmin,wa,wb,c,True)
        if st is None:return None
        pool,nom=m.g.centroid(st[0])
        b=exact(g,t,name,dict(schedule=s,pool=pool,team_rate=nom,q0=q),c,hmin,wa,wb)
        assert accepted(b),('lower cell not admitted',key)
        return b
    best=P[g,t,'joint',name,p];order=sorted(SCH,key=lambda s:(s!=best['schedule'],s!='low_burden',s))
    # Try inherited best quality first at its actual schedule and each piece.
    for pc in pcs:
        v=trial(best['schedule'],pc,Q(best['q0']))
        if v:return found(v,'COOPERATIVE_CELL')
    leaves=[];opened=0
    for s in order:
        gs=GAMES[g,s];qh=m.qcap(gs,tech,jw+c,cap)
        qstrong=m.qcap(gs,tech,js+c,cap)
        for pc in pcs:
            base=dict(**key,schedule=s,piece=pc[0])
            if qh is None:
                leaves.append(dict(**base,path='',q_lo='',q_hi='',kind='NO_WELFARE_CAP'));continue
            stack=[('',B,qh)];tried=set();nodes=0
            while stack:
                path,lo,hi=stack.pop();nodes+=1
                st=e.solve(prep(g,s,hi,pc),hi,pc,m.n.fee(tech,lo),fw,jw,cap,hmin,wa,wb,c)
                if st is None:
                    leaves.append(dict(**base,path=path,q_lo=lo,q_hi=hi,kind='EXCLUDED'));continue
                mid=(lo+hi)/2
                qts=[lo,mid,hi]
                if qstrong is not None and lo<=qstrong<=hi:qts.insert(0,qstrong)
                for q in qts:
                    if q not in tried:
                        tried.add(q)
                        v=trial(s,pc,q)
                        if v:return found(v,'COOPERATIVE_CELL')
                if len(path)>=CFG['max_depth'] or nodes+len(stack)>=CFG['max_nodes_per_piece'] or lo==hi:
                    leaves.append(dict(**base,path=path,q_lo=lo,q_hi=hi,kind='OPEN'));opened+=1;continue
                stack.extend([(path+'1',mid,hi),(path+'0',lo,mid)])
    return dict(**row,verdict='UNRESOLVED' if opened else 'EXCLUDED',basis='WEAK_COVER',leaves=len(leaves),open_leaves=opened,**{z:'' for z in FIELDS}),leaves
def run():
    global R
    if len(sys.argv)>1 and sys.argv[1]=='--out':R=Path(sys.argv[2]);R.mkdir(parents=True,exist_ok=True);chosen=sys.argv[3:]
    else:chosen=sys.argv[1:]
    rr=[];ans=[];cover=[]
    prices=list(map(Q,M15CFG['prices']));taus=list(map(Q,CFG['switch_costs']))
    for g in m.n.design()['groups']:
        for t in TECH:
            if chosen and g+':'+t not in chosen:continue
            for price in prices:
                for tau in taus:
                    r=refcase(g,t,price,tau);rr.append(r)
                    if str(price) not in CFG['alignment_prices'] or str(tau) not in CFG['alignment_switch_costs']:continue
                    for name in r['joint_possible_tiers'].split('|'):
                        for mode in CFG['transfer_modes']:
                            for w in CFG['worker_floors']:
                                z,leaves=check_case(g,t,price,tau,name,mode,w,r);ans.append(z);cover.extend(leaves)
                                print(g,t,price,tau,name,mode,w,z['verdict'],z['basis'],z['leaves'],flush=True)
            write('reference.csv',rr);write('alignment.csv',ans)
            write('quality-cover.csv',cover,('group','technology','price','switch_cost','tier','transfer_mode','worker_floor','schedule','piece','path','q_lo','q_hi','kind'))
if __name__=='__main__':run()
