"""Both-direction frontier over all 15 combinations. Exact actual witnesses,
full-domain upper certificates, explicit wider-gap results if limits reached.
"""
import model13 as x
from model13 import Q,Z,O,B,T
from pathlib import Path
from collections import defaultdict
from functools import lru_cache
import csv,sys
R=x.HERE/'m13-results'
M12=x.REF;M11=M12/'inputs/m11-reference';M10=M11/'inputs/m10-reference'
CFG=x.cfg();TOL=Q(CFG['absolute_gap']);G=x.groups();TECH=x.techs()
GAMES=x.setup()
SCH=x.n.design()['schedules']
def write(name,rows):
    with open(R/name,'w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
@lru_cache(maxsize=1800)
def prep(gn,sch,q):return x.prepare(GAMES[gn,sch],q)
def thresholds(obj,floor,target):
    return (target,floor) if obj=='firm' else (floor,target)
def gridceil(v):return Q(-((-v*10**9)//1),10**9)
def gridfloor(v):return Q((v*10**9)//1,10**9)
def asw(r,is_new=False):
    if is_new:
        return {k:(r[k] if k=='schedule' else Q(r[k])) for k in ('schedule','pool','team_rate','q0','signing','firm','joint','worker','false_victims','all_cooperate')}
    return {k:(r[k] if k=='schedule' else Q(r[{'firm':'firm_margin','joint':'joint_margin','worker':'worker_margin'}.get(k,k)])) for k in ('schedule','pool','team_rate','q0','signing','firm','joint','worker','false_victims','all_cooperate')}
def seeds():
    out=defaultdict(list)
    for r in x.read(M10/'m10-results/selection.csv')+x.read(M11/'m11-results/frontier.csv'):
        if r['all_cooperate']=='1':out[r['group'],r['technology']].append(asw(r))
    for r in x.read(M12/'m12-results/frontier.csv'):
        if r['verdict']=='GAP_CERTIFIED':
            out['H3_all_cost_uncertain','convex'].append(asw(r,True))
    # No new witness relies on predecessor margin claims without actual evaluation.
    return out
def best_seed(rows,obj,floor):
    other='joint' if obj=='firm' else 'firm'
    return max((z for z in rows if z[other]>=floor),key=lambda z:z[obj],default=None)
def run_decision(gn,tn,obj,floor,level,bank,rate=None):
    cap=Q(G[gn]['false_cap']);tech=TECH[tn];key=dict(group=gn,technology=tn,objective=obj,level=level,floor=floor,menu='zero' if rate==Z else 'continuous')
    best=best_seed(bank if rate is None else [z for z in bank if z['team_rate']==rate],obj,floor)
    if best:
        check=x.exact(GAMES[gn,best['schedule']],tech,cap,best['pool'],best['team_rate'],best['q0'])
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
    def test(s,lo,hi,thr,coop=False):
        ft,jt=thresholds(obj,floor,thr)
        return x.solve(prep(gn,s,hi),hi,x.n.fee(tech,lo),ft,jt,cap,coop,rate=rate)
    def tryq(s,q):
        nonlocal best,inc
        if not B<=q<=O:return
        # Find cooperative true feasible contract at fixed quality and target.
        # If target unattainable, the incumbent remains valid.
        lb=target() if best else Z
        st=test(s,q,q,lb,True)
        if st is None:return
        if obj=='firm':
            # Tighten via exact fixed-q feasibility; retain best feasible cell.
            hi=physical;lo=lb
            while hi-lo>TOL/8:
                mid=gridfloor((lo+hi)/2)
                if mid==lo:break
                z=test(s,q,q,mid,True)
                if z is not None:lo=mid;st=z
                else:hi=mid
        p,t=x.g.centroid(st[0])
        b=x.exact(GAMES[gn,s],tech,cap,p,t,q)
        assert b is not None and b['joint' if obj=='firm' else 'firm']>=floor and b[obj]>=lb
        if best is None or b[obj]>inc:
            best=dict(schedule=s,**b);inc=b[obj]
    order=sorted(SCH,key=lambda s:(not best or s!=best['schedule'],s!='low_burden',s))
    for sch in order:
        gs=GAMES[gn,sch]
        # Fixed floor on J is safe to use as root quality cap; on F-direction
        # (maximize J) use zero only, not an incumbent-dependent root.
        qmax=x.qcap(gs,tech,floor if obj=='firm' else Z,cap)
        if qmax is None:
            leaves.append(dict(**key,schedule=sch,path='',q_lo='',q_hi='',threshold='',kind='NO_WELFARE_CAP'))
            continue
        nodes=0;stack=[('',B,qmax)];tried=set()
        # At exact welfare ceiling q0 sometimes optimum lies at the endpoint.
        while stack:
            path,lo,hi=stack.pop();nodes+=1
            ub=target() if best else Z
            st=test(sch,lo,hi,ub)
            if st is None:
                leaves.append(dict(**key,schedule=sch,path=path,q_lo=lo,q_hi=hi,threshold=ub,kind='BOUND'))
                continue
            qt=x.qcap(gs,tech,thresholds(obj,floor,ub)[1],cap)
            # If optimizing joint, try the current exact target's physical
            # quality cap, plus bin endpoints. If firm, high quality first.
            mid=(lo+hi)/2
            qts=[hi,mid,lo] if obj=='firm' else [lo,mid,hi]
            if qt is not None and lo<=qt<=hi:qts.insert(0,qt)
            for q in qts:
                if q not in tried:
                    tried.add(q);tryq(sch,q)
            ub=target() if best else Z
            if test(sch,lo,hi,ub) is None:
                leaves.append(dict(**key,schedule=sch,path=path,q_lo=lo,q_hi=hi,threshold=ub,kind='BOUND'))
                continue
            if len(path)>=CFG['max_depth'] or nodes+len(stack)>=CFG['max_nodes_per_schedule'] or lo==hi:
                # A wider but independently checkable upper threshold (not an
                # unsupported estimate). Finish with explicit gap classification.
                l=ub;u=physical
                for _ in range(25):
                    if u-l<=TOL/4:break
                    tt=gridfloor((l+u)/2)
                    if tt==l:break
                    if test(sch,lo,hi,tt) is None:u=tt
                    else:l=tt
                assert test(sch,lo,hi,u) is None
                leaves.append(dict(**key,schedule=sch,path=path,q_lo=lo,q_hi=hi,threshold=u,kind='WIDE_BOUND'));coarse+=1;continue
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
    for k in ('schedule','pool','team_rate','q0','signing','firm','joint','worker','false_victims','all_cooperate'):r[k]=best[k] if best else ''
    print(gn,tn,obj,level,status,'LB',round(float(inc),8),'UB',round(float(ub),8),'t',round(float(best['team_rate']),8) if best else '-','leaves',len(leaves),'wide',coarse,flush=True)
    return r,leaves
def run():
    bank=seeds();rows=[];proof=[]
    prior={(r['group'],r['technology']):r for r in x.read(M11/'m11-results/frontier.csv') if r['screen']=='cooperative' and r['direction']=='welfare_floor' and r['level']=='99/100'}
    chosen=sys.argv[1:] # optional diagnostic case selection, never qualification
    for gn in x.n.design()['groups']:
        for tn in TECH:
            if chosen and gn+':'+tn not in chosen:continue
            bb=bank[gn,tn];bench={}
            for obj in ('firm','joint'):
                r,l=run_decision(gn,tn,obj,Z,'benchmark',bb);rows.append(r);proof.extend(l);bench[obj]=r
            # Benchmark upper is valid in full productive screen; using it
            # gives conservative ratios in both screens. Need actual seed;
            # absence is explicit, never quietly replace the target.
            for obj,other,ratios in [('joint','firm',CFG['retention_firm']),('firm','joint',CFG['retention_welfare'])]:
                for a in map(Q,ratios):
                    floor=a*bench[other]['upper']
                    r,l=run_decision(gn,tn,obj,floor,str(a),bb);rows.append(r);proof.extend(l)
            # Compare at the exact same absolute old 99% welfare floor,
            # and compute a full zero-team-rate welfare benchmark.
            r,l=run_decision(gn,tn,'firm',Q(prior[gn,tn]['floor']),'old99',bb);rows.append(r);proof.extend(l)
            r,l=run_decision(gn,tn,'joint',Z,'zero_benchmark',bb,rate=Z);rows.append(r);proof.extend(l)
            # Persist after each combo so interrupted diagnostics are visible.
            write('frontier.csv',rows);write('quality-cover.csv',proof)
if __name__=='__main__':run()
