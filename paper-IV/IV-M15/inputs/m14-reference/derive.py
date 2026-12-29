"""Loss intervals relative to the same frozen pointwise objective and floor.
No relative-floor comparison is presented as an absolute welfare comparison."""
import model14 as x
from fractions import Fraction as Q
import experiment as e
from collections import Counter
def run():
    old={(r['group'],r['technology'],r['objective'],r['level']):r for r in e.PRIOR}
    res=x.read(e.R/'frontier.csv');rows=[]
    for r in res:
        if r['level'] not in ('benchmark','pointwise99'):continue
        gn,tn,obj,le,dd=(r[k] for k in ('group','technology','objective','level','radius'))
        prior=old[gn,tn,obj,'benchmark' if le=='benchmark' else x.cfg()['matched_pointwise_welfare']]
        assert Q(r['floor'])==Q(prior['floor'])
        lo,hi=Q(prior['lower']),Q(prior['upper']);newlo=Q(r['lower']) if r['lower'] else None;newhi=Q(r['upper'])
        if newlo is not None:assert hi>=newlo
        # The true supremum cannot improve over nested pointwise feasible sets.
        # If no feasible witness exists, do not claim a finite realized loss.
        rows.append(dict(group=gn,technology=tn,objective=obj,level=le,radius=dd,floor=r['floor'],pointwise_lower=lo,pointwise_upper=hi,robust_lower=r['lower'],robust_upper=newhi,loss_lower=max(Q(0),lo-newhi) if r['verdict']!='EXCLUDED' else '',loss_upper=hi-newlo if newlo is not None else '',strict_loss=int(lo>newhi) if r['verdict']!='EXCLUDED' else '',verdict=r['verdict']))
    e.write('matched-loss.csv',rows)
    surv=x.read(e.R/'survival.csv');stats=[]
    for dd in ['0',*x.cfg()['radii']]:
        rr=[r for r in surv if r['radius']==dd];n=Counter(r['status'] for r in rr)
        stats.append(dict(radius=dd,total=len(rr),passed=n['PASS'],cc_not_universal=n['CC_NOT_UNIVERSAL'],other_weak_pure=n['OTHER_WEAK_PURE'],participation=n['PARTICIPATION'],other=len(rr)-sum(n[k] for k in ('PASS','CC_NOT_UNIVERSAL','OTHER_WEAK_PURE','PARTICIPATION'))))
    e.write('survival-summary.csv',stats)
    re={(r['group'],r['technology'],r['objective'],r['level'],Q(r['radius'])):r for r in res}
    for r in rows:
        k=(r['group'],r['technology'],r['objective'],r['level']);d=Q(r['radius'])
        small=re[(*k,d)]
        for big in map(Q,x.cfg()['radii']):
            if big>d:
                b=re[(*k,big)]
                if b['lower']:assert small['verdict']!='EXCLUDED' and Q(small['upper'])>=Q(b['lower'])
    print('PASS matched loss and fixed witness survival summaries; nested robust intervals consistent',flush=True)
if __name__=='__main__':run()
