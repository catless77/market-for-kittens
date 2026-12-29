"""Secondary, post-grid stress of deterministic first strict TRIAL witness.
It is not the predeclared reference or a population distribution."""
from decision_model import *
from dataclasses import asdict,replace
from itertools import product
from pathlib import Path
import json,csv,sys
def main(out):
    w=json.loads((out/'witnesses.json').read_text())['first_strict_trial_info']
    p=Params(**{k:w[k] for k in asdict(Params())});s=Solver(p);n=Solver(p,no_info=True)
    assert s.action()=='TRIAL' and s.value()>n.value()+TOL
    policies={'witness_adaptive':s.action,'witness_no_info':n.action,'witness_one_trial':trial_stop_policy(s),
       'redirect':constant_policy('REDIRECT'),'direct_tech':constant_policy('DIRECT_TECH'),'direct_adj':constant_policy('DIRECT_ADJ')}
    rows=[]
    for o,c,m,r in product((.95,1.18,1.4),(.5,1.5),(-.15,.15),(.5,1.)):
        act=Solver(replace(p,o=o,cost_scale=c,market=m,reliability=r))
        for name,policy in policies.items():
            val=eval_policy(act,policy);opt=act.value();assert val<=opt+TOL
            rows.append(dict(**asdict(act.p),policy=name,value=val,oracle=opt,regret=max(0,opt-val)))
        act.clear()
    def write(name,items):
        with (out/name).open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=items[0]);w.writeheader();w.writerows(items)
    write('witness-policy-stress.csv',rows)
    summary=[]
    for name in policies:
        z=[r for r in rows if r['policy']==name]
        summary.append(dict(policy=name,n_scenarios=len(z),max_regret=max(r['regret'] for r in z),mean_regret=math.fsum(r['regret'] for r in z)/len(z),worst_value=min(r['value'] for r in z),mean_value=math.fsum(r['value'] for r in z)/len(z)))
    write('witness-policy-stress-summary.csv',summary)
    write('witness-stress-assumed.csv',[asdict(p)])
    print('PASS: secondary contingent-policy stress',len(rows))
if __name__=='__main__':main(Path(sys.argv[1]))
