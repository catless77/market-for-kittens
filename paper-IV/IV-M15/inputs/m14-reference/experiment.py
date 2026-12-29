"""Both-direction frontier over all 15 combinations. Exact actual witnesses,
full-domain upper certificates, explicit wider-gap results if limits reached.
"""
import model14 as x
from model14 import Q,Z,O,B,T
from pathlib import Path
from collections import defaultdict
from functools import lru_cache
import csv,sys
R=x.HERE/'m14-results'
M13=x.REF
CFG=x.cfg();TOL=Q(CFG['absolute_gap']);G=x.groups();TECH=x.techs()
GAMES=x.setup()
SCH=x.n.design()['schedules']
def write(name,rows):
    with open(R/name,'w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
@lru_cache(maxsize=1800)
def prep(gn,sch,q,piece):return x.prepare(GAMES[gn,sch],q,piece)
def thresholds(obj,floor,target):
    return (target,floor) if obj=='firm' else (floor,target)
def gridceil(v):return Q(-((-v*10**9)//1),10**9)
def gridfloor(v):return Q((v*10**9)//1,10**9)
FIELDS=('schedule','pool','team_rate','rate_lo','rate_hi','q0','signing','firm','joint','worker','false_victims','all_cooperate')
PRIOR=x.read(M13/'m13-results/frontier.csv')
def prior_bank(gn,tn,delta):
    cap=Q(G[gn]['false_cap']);tech=TECH[tn];bb=[]
    for r in PRIOR:
        if (r['group'],r['technology'])!=(gn,tn) or not r['lower']:continue
        z=x.exact(GAMES[gn,r['schedule']],tech,cap,Q(r['pool']),Q(r['team_rate']),Q(r['q0']),delta)
        if z:bb.append(dict(schedule=r['schedule'],**z))
    return bb
def survival(chosen):
    rows=[]
    for r in PRIOR:
        gn,tn=r['group'],r['technology']
        if chosen and gn+':'+tn not in chosen or not r['lower']:continue
        cap=Q(G[gn]['false_cap']);tech=TECH[tn]
        for delta in [Z,*map(Q,CFG['radii'])]:
            s=Q(r['team_rate'])
            status,w=x.evaluate(GAMES[gn,r['schedule']],tech,cap,Q(r['pool']),s,Q(r['q0']),delta,Q(r['signing']))
            if not delta:
                assert status=='PASS' and all(Q(r[k])==w[k] for k in ('firm','joint','worker','false_victims','all_cooperate'))
            rows.append(dict(group=gn,technology=tn,objective=r['objective'],level=r['level'],radius=delta,status=status,rate_lo=x.delivered(s,delta)[0],rate_hi=x.delivered(s,delta)[1],firm=w['firm'] if w else '',joint=w['joint'] if w else '',worker=w['worker'] if w else ''))
    write('survival.csv',rows)
def best_seed(rows,obj,floor):
    other='joint' if obj=='firm' else 'firm'
    return max((z for z in rows if z[other]>=floor),key=lambda z:z[obj],default=None)
def run_decision(gn,tn,obj,floor,level,bank,delta):
    cap=Q(G[gn]['false_cap']);tech=TECH[tn];key=dict(group=gn,technology=tn,objective=obj,level=level,floor=floor,radius=delta)
    best=best_seed(bank,obj,floor)
    if best:
        check=x.exact(GAMES[gn,best['schedule']],tech,cap,best['pool'],best['team_rate'],best['q0'],delta)
        assert check is not None and all(check[k]==best[k] for k in check)
        inc=best[obj]
    else:inc=Z
    leaves=[];coarse=0
    # Use a mathematical physical upper on either objective: nonnegative
    # transfers and fees mean each actual profile cannot exceed pre-bonus
    # margin. Add 1 to get a strictly impossible threshold.
    physical=max(z[2][0] if obj=='firm' else z[3] for sch in SCH for g in GAMES[gn,sch] for z in g.values())
    physical=gridceil(max(Z,physical)+1)
    def target():return gridfloor(inc+TOL)
    def test(s,pc,lo,hi,thr,coop=False):
        ft,jt=thresholds(obj,floor,thr)
        return x.solve(prep(gn,s,hi,pc),hi,pc,x.n.fee(tech,lo),ft,jt,cap,coop)
    def tryq(s,pc,q):
        nonlocal best,inc
        if not B<=q<=O:return
        # Find cooperative true feasible contract at fixed quality and target.
        # If target unattainable, the incumbent remains valid.
        lb=target() if best else Z
        st=test(s,pc,q,q,lb,True)
        if st is None:return
        if obj=='firm':
            # Tighten via exact fixed-q feasibility; retain best feasible cell.
            hi=physical;lo=lb
            while hi-lo>TOL/8:
                mid=gridfloor((lo+hi)/2)
                if mid==lo:break
                z=test(s,pc,q,q,mid,True)
                if z is not None:lo=mid;st=z
                else:hi=mid
        p,t=x.g.centroid(st[0])
        b=x.exact(GAMES[gn,s],tech,cap,p,t,q,delta)
        assert b is not None and b['joint' if obj=='firm' else 'firm']>=floor and b[obj]>=lb
        if best is None or b[obj]>inc:
            best=dict(schedule=s,**b);inc=b[obj]
    order=sorted(SCH,key=lambda s:(not best or s!=best['schedule'],s!='low_burden',s))
    for sch,pc in [(s,p) for s in order for p in x.pieces(delta)]:
        gs=GAMES[gn,sch]
        # Fixed floor on J is safe to use as root quality cap; on F-direction
        # (maximize J) use zero only, not an incumbent-dependent root.
        qmax=x.qcap(gs,tech,floor if obj=='firm' else Z,cap)
        if qmax is None:
            leaves.append(dict(**key,schedule=sch,piece=pc[0],path='',q_lo='',q_hi='',threshold='',kind='NO_WELFARE_CAP'))
            continue
        nodes=0;stack=[('',B,qmax)];tried=set()
        # At exact welfare ceiling q0 sometimes optimum lies at the endpoint.
        while stack:
            path,lo,hi=stack.pop();nodes+=1
            ub=target() if best else Z
            st=test(sch,pc,lo,hi,ub)
            if st is None:
                leaves.append(dict(**key,schedule=sch,piece=pc[0],path=path,q_lo=lo,q_hi=hi,threshold=ub,kind='BOUND'))
                continue
            qt=x.qcap(gs,tech,thresholds(obj,floor,ub)[1],cap)
            # If optimizing joint, try the current exact target's physical
            # quality cap, plus bin endpoints. If firm, high quality first.
            mid=(lo+hi)/2
            qts=[hi,mid,lo] if obj=='firm' else [lo,mid,hi]
            if qt is not None and lo<=qt<=hi:qts.insert(0,qt)
            for q in qts:
                if q not in tried:
                    tried.add(q);tryq(sch,pc,q)
            ub=target() if best else Z
            if test(sch,pc,lo,hi,ub) is None:
                leaves.append(dict(**key,schedule=sch,piece=pc[0],path=path,q_lo=lo,q_hi=hi,threshold=ub,kind='BOUND'))
                continue
            if len(path)>=CFG['max_depth'] or nodes+len(stack)>=CFG['max_nodes_per_piece'] or lo==hi:
                # A wider but independently checkable upper threshold (not an
                # unsupported estimate). Finish with explicit gap classification.
                l=ub;u=physical
                for _ in range(25):
                    if u-l<=TOL/4:break
                    tt=gridfloor((l+u)/2)
                    if tt==l:break
                    if test(sch,pc,lo,hi,tt) is None:u=tt
                    else:l=tt
                assert test(sch,pc,lo,hi,u) is None
                leaves.append(dict(**key,schedule=sch,piece=pc[0],path=path,q_lo=lo,q_hi=hi,threshold=u,kind='WIDE_BOUND'));coarse+=1;continue
            # Objective-specific order affects incumbent quality, not coverage.
            children=[(path+'0',lo,mid),(path+'1',mid,hi)]
            if obj=='joint':children.reverse()
            stack.extend(children)
    vals=[r['threshold'] for r in leaves if r['threshold']!='']
    if not best:
        # No feasible lower witness found: can still publish an independently
        # checked conditional objective ceiling, not a feasibility claim.
        status='EXCLUDED' if all(v==0 for v in vals) else 'NO_WITNESS_BOUND'
        ub=max([Z,*vals])
    else:
        ub=max([inc,*vals]);assert ub>=inc
        status='GAP_CERTIFIED' if ub-inc<=TOL else 'BOUNDED_GAP'
        bank.append(best)
    r=dict(**key,verdict=status,lower=inc if best else '',upper=ub,gap=ub-inc if best else '',leaves=len(leaves),wide_leaves=coarse)
    for k in FIELDS:r[k]=best[k] if best else ''
    print(gn,tn,delta,obj,level,status,'LB',round(float(inc),8),'UB',round(float(ub),8),'t',round(float(best['team_rate']),8) if best else '-','leaves',len(leaves),'wide',coarse,flush=True)
    return r,leaves
def run():
    global R
    if len(sys.argv)>1 and sys.argv[1]=='--out':
        R=Path(sys.argv[2]);R.mkdir(parents=True,exist_ok=True);chosen=sys.argv[3:]
    else:chosen=sys.argv[1:]
    rows=[];proof=[]
    prior={(r['group'],r['technology']):r for r in PRIOR if r['objective']=='firm' and r['level']==CFG['matched_pointwise_welfare']}
    survival(chosen)
    for gn in x.n.design()['groups']:
        for tn in TECH:
            if chosen and gn+':'+tn not in chosen:continue
            for delta in sorted(map(Q,CFG['radii']),reverse=True):
                bb=prior_bank(gn,tn,delta);bench={}
                def add(obj,floor,level):
                    r,l=run_decision(gn,tn,obj,floor,level,bb,delta)
                    rows.append(r);proof.extend(l);return r
                for obj in ('firm','joint'):bench[obj]=add(obj,Z,'benchmark')
                add('firm',Q(prior[gn,tn]['floor']),'pointwise99')
                if delta==Q(CFG['main_radius']):
                    for obj,other,ratios in [('joint','firm',CFG['retention_firm']),('firm','joint',CFG['retention_welfare'])]:
                        for a in map(Q,ratios):add(obj,a*bench[other]['upper'],str(a))
                write('frontier.csv',rows);write('quality-cover.csv',proof)
if __name__=='__main__':run()
