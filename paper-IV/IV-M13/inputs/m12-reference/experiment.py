"""Reproduce the continuous focused frontier with exact interval-cover proofs."""
import model12 as x
from model12 import Q,Z,O,B,T
import csv
R=x.HERE/'m12-results'
def write(name,rows):
    with open(R/name,'w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
def oldrows():
    return {r['level']:r for r in x.read(x.REF/'m11-results/frontier.csv') if r['group']==x.cfg()['group'] and r['technology']==x.cfg()['technology'] and r['direction']=='welfare_floor' and r['screen']=='cooperative'}
def seed(fam,r,w,rate):
    if rate is not None and Q(r['team_rate'])!=rate:return None
    b=x.witness(fam[r['schedule']],Q(r['pool']),Q(r['team_rate']),Q(r['q0']),w)
    assert b and b['firm']==Q(r['firm_margin']) and b['joint']==Q(r['joint_margin'])
    return dict(schedule=r['schedule'],**b)
def solve(fam,level,w,old,rate=None,feas=False):
    key=dict(level=level,menu='continuous' if rate is None else '..'.join(map(str,rate)) if isinstance(rate,tuple) else str(rate),welfare_floor=w)
    best=None if feas else seed(fam,old,w,rate)
    tol=Q(x.cfg()['absolute_firm_gap'])
    leaves=[];res=0
    def tryq(s,pair,q):
        nonlocal best
        if feas:return
        b=x.feasible_candidate(pair,q,w,best['firm'] if best else Z,rate=rate)
        if b and (best is None or b['firm']>best['firm']):
            best=dict(schedule=s,**b)
    for s,pair in fam.items():
        qcap=x.quality_cap(pair,w)
        if qcap is None:
            leaves.append(dict(**key,schedule=s,path='',q_lo='',q_hi='',threshold='',kind='NO_WELFARE_CAP'))
            continue
        tryq(s,pair,qcap)
        stack=[('',B,qcap)]
        while stack:
            path,lo,hi=stack.pop()
            target=Z if feas or best is None else x.m.grid_floor(best['firm']+tol)
            c=x.constraints(pair,lo,hi,w,rate=rate)
            if not x.cut(c,target):
                leaves.append(dict(**key,schedule=s,path=path,q_lo=lo,q_hi=hi,threshold=target,kind='EXCLUDED'))
                continue
            tryq(s,pair,hi)
            target=Z if feas or best is None else x.m.grid_floor(best['firm']+tol)
            if not x.cut(c,target):
                leaves.append(dict(**key,schedule=s,path=path,q_lo=lo,q_hi=hi,threshold=target,kind='EXCLUDED'))
                continue
            if len(path)>=x.cfg()['max_depth'] or lo==hi:
                leaves.append(dict(**key,schedule=s,path=path,q_lo=lo,q_hi=hi,threshold='',kind='RESIDUAL'));res+=1;continue
            mid=(lo+hi)/2
            # high first, usually most favorable feasible reward trade-off.
            stack.extend([(path+'0',lo,mid),(path+'1',mid,hi)])
    vals=[Q(z['threshold']) for z in leaves if z['kind']=='EXCLUDED']
    # Unresolved leaves need a valid conservative bound. Physical firm surplus
    # cannot exceed the largest pre-bonus firm margin (p,t,fee,k nonnegative).
    brut=max(z.f[0]-z.ff for pair in fam.values() for g in pair[0].values() for z in g.values())
    if res:vals.append(brut)
    status='EXCLUDED' if best is None and not res else 'BOUNDED_RESIDUAL' if res else 'GAP_CERTIFIED'
    value=best['firm'] if best else Z
    ub=max([value,*vals])
    if not best and not res:ub=Z
    assert (not best or ub>=value) and (res or not best or ub-value<=tol)
    row=dict(**key,verdict=status,lower=value if best else '',upper=ub if best or res else '',gap=ub-value if best else '',leaves=len(leaves),residuals=res)
    fields=['schedule','pool','team_rate','q0','signing','firm','joint','worker','false_victims','all_cooperate']
    row.update({f:best[f] if best else '' for f in fields})
    print(level,key['menu'],status,'LB',float(value),'UB',float(ub),'t',float(best['team_rate']) if best else '-','leaves',len(leaves),flush=True)
    return row,leaves
def run():
    fam=x.families();prior=oldrows();out=[];proof=[]
    for level in [*x.cfg()['welfare_ratios'],'anchor']:
        old=prior[level];w=Q(old['floor'])
        row,l=solve(fam,level,w,old);out.append(row);proof.extend(l)
    # Dense exploratory refinement at the old cliff: absolute floors are
    # fractions of the unchanged, re-certified M10 welfare upper bound.
    for i in range(9941,9950):
        ratio=Q(i,10000);level=str(ratio)
        w=ratio*Q(prior['anchor']['common_upper'])
        # The higher (99.5%) frozen feasible anchor seeds every refinement.
        row,l=solve(fam,level,w,prior['199/200']);out.append(row);proof.extend(l)
    # Exact upper on reoptimized welfare value, same M10 common upper.
    row,l=solve(fam,'M10_WELFARE_UPPER_EXCLUSION',Q(prior['anchor']['common_upper']),prior['anchor'],feas=True);out.append(row);proof.extend(l)
    # Fixed intermediate menus at the key M11 cliff and 99.9% stress floor.
    for level in ['199/200','999/1000']:
        for rate in map(Q,x.cfg()['intermediate_rates']):
            row,l=solve(fam,level,Q(prior[level]['floor']),prior[level],rate=rate);out.append(row);proof.extend(l)
    for label,level,maxrate in [('W995_LOW_RATE_EXCLUSION','199/200',Q(1,500)),('W999_LOW_RATE_EXCLUSION','999/1000',Q(21,500))]:
        row,l=solve(fam,label,Q(prior[level]['floor']),prior[level],rate=(Z,maxrate),feas=True);out.append(row);proof.extend(l)
    for i in [9948,9949]:
        level=str(Q(i,10000));w=Q(i,10000)*Q(prior['anchor']['common_upper'])
        # At 99.48 and 99.49%, the zero-rate counterfactual tests whether
        # any positive team reward is economically necessary.
        row,l=solve(fam,level,w,prior['199/200'],rate=Z);out.append(row);proof.extend(l)
    write('frontier.csv',out);write('quality-cover.csv',proof)
    continuous=sorted([z for z in out if z['menu']=='continuous' and z['verdict']=='GAP_CERTIFIED'],key=lambda z:z['welfare_floor'])
    bands=[]
    for lo,hi in zip(continuous,continuous[1:]):
        bands.append(dict(level_lo=lo['level'],level_hi=hi['level'],floor_lo=lo['welfare_floor'],floor_hi=hi['welfare_floor'],lower=hi['lower'],upper=lo['upper'],width=lo['upper']-hi['lower']))
    write('frontier-bands.csv',bands)
    oldbench=[z for z in x.read(x.REF/'inputs/m10-reference/m10-results/selection.csv') if z['group']==x.cfg()['group'] and z['technology']==x.cfg()['technology'] and z['screen']=='cooperative' and z['objective']=='firm'][0]
    fl,fu=Q(oldbench['lower']),Q(oldbench['upper']);cmp=[]
    for r in continuous:
        old=prior.get(r['level'])
        if old is None:continue
        ol,ou=Q(old['lower']),Q(old['upper'])
        l,u=r['lower'],r['upper']
        cmp.append(dict(level=r['level'],welfare_floor=r['welfare_floor'],old_lower=ol,old_upper=ou,new_lower=l,new_upper=u,old_firm_benchmark_lower=fl,old_firm_benchmark_upper=fu,old_share_lb=ol/fu,old_share_ub=ou/fl,new_share_lb=l/fu,new_share_ub=u/fl,gain_lb=max(Z,l-ou),gain_ub=u-ol))
    write('comparison.csv',cmp)
if __name__=='__main__':run()
