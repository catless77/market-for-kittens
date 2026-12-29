"""Independent table audit from already-certified frontier and survival rows."""
import audit14 as u
from fractions import Fraction as Q
from collections import Counter
import json
R=u.R;read=u.read
def run():
    cfg=json.loads((u.H/'inputs/design.json').read_text())
    fields=['group','technology','objective','level'];rf=fields+['radius']
    prior=u.key(read(u.M13/'m13-results/frontier.csv'),fields)
    rows=u.key(read(R/'frontier.csv'),rf)
    got=u.key(read(R/'matched-loss.csv'),rf)
    expected={k for k in rows if k[3] in ('benchmark','pointwise99')}
    u.eq(set(got),expected,'exact matched loss roster')
    for k in expected:
        r=rows[k];z=got[k];p=prior[(*k[:3], 'benchmark' if k[3]=='benchmark' else cfg['matched_pointwise_welfare'])]
        u.eq(z['floor'],r['floor'],'new floor');u.eq(Q(r['floor']),Q(p['floor']),'identical absolute old floor')
        for n,val in [('pointwise_lower',p['lower']),('pointwise_upper',p['upper']),('robust_lower',r['lower']),('robust_upper',r['upper']),('verdict',r['verdict'])]:
            u.eq(z[n],val,'matched '+n)
        if r['verdict']=='EXCLUDED':u.eq(z['loss_lower'],'','no finite loss for infeasible problem');u.eq(z['strict_loss'],'','no finite comparison for infeasible problem')
        else:
            diff=Q(p['lower'])-Q(r['upper'])
            u.eq(Q(z['loss_lower']),max(Q(0),diff),'conservative lower loss')
            u.eq(int(z['strict_loss']),int(diff>0),'strict positive loss iff disjoint intervals')
        if r['lower']:
            u.eq(Q(z['loss_upper']),Q(p['upper'])-Q(r['lower']),'conservative upper loss')
            for d in map(Q,cfg['radii']):
                if d<Q(k[-1]):
                    v=rows[(*k[:-1],str(d))]
                    u.check(v['verdict']!='EXCLUDED' and Q(v['upper'])>=Q(r['lower']),'nested robust set consistency')
        else:u.eq(z['loss_upper'],'','no unsupported upper loss')
    sv=read(R/'survival.csv');summary=u.key(read(R/'survival-summary.csv'),['radius'])
    u.eq(set(summary),{(d,) for d in ['0',*cfg['radii']]},'radius roster')
    for (d,),r in summary.items():
        z=[v for v in sv if v['radius']==d];c=Counter(v['status'] for v in z)
        values=(len(z),c['PASS'],c['CC_NOT_UNIVERSAL'],c['OTHER_WEAK_PURE'],c['PARTICIPATION'])
        u.eq(tuple(int(r[n]) for n in ('total','passed','cc_not_universal','other_weak_pure','participation')),values,'fixed survival counts')
        u.eq(int(r['other']),values[0]-sum(values[1:]),'remaining survival failures')
    print(f'PASS {len(got)} independently audited matched-loss rows and four survival aggregates')
if __name__=='__main__':run()
