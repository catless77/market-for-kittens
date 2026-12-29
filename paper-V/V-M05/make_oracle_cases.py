"""Fixed boundary-case roster for an independent direct-state R oracle."""
from decision_model import *
from dataclasses import replace
from itertools import product
from pathlib import Path
import csv,sys,json

def main(out):
    base=Params();params=[]
    # 3 x 3 x 3 x 3 x 3 = 243, deterministic alternating dependence sign.
    for i,(h,pt,ps,b,r) in enumerate(product(range(3),(0.,.35,1.),(0.,.45,1.),(0,3,5),(0.,1.,2.))):
        params.append((f'boundary-{i:03d}',replace(base,H=h,p_T=pt,p_S=ps,B=b,reliability=r,w=(-.6 if i%2==0 else .6))))
    params.append(('reference',base))
    for k,v in json.loads((out/'witnesses.json').read_text()).items():
        params.append((k,Params(**{name:v[name] for name in asdict(base)})))
    rows=[]
    for name,p in params:
        s=Solver(p);n=Solver(p,no_info=True);b1=Solver(p,banned=('TRIAL',));b2=Solver(p,banned=('MENTOR',))
        q=s.q(EMPTY);row=dict(case=name,**asdict(p),**{f'Q_{a}':q.get(a) for a in ACTIONS},value=s.value(),classification=s.classification(),no_info=n.value(),no_trial=b1.value(),no_mentor=b2.value())
        rows.append(row)
        for z in (s,n,b1,b2):z.clear()
    with (out/'oracle-cases.csv').open('w',newline='') as f:w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
if __name__=='__main__':main(Path(sys.argv[1]))
