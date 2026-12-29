"""Known-rival challenge: match an admitted other-tier contract under the
same sharing rule. Exclusion proves no near-reference-welfare target-tier
contract can be a private maximizer; success beats this rival only."""
from pathlib import Path
from fractions import Fraction as Q
import sys,tempfile,subprocess
from concurrent.futures import ThreadPoolExecutor
import experiment16 as p
KEYS=('group','technology','price','switch_cost','tier','transfer_mode','worker_floor')
def read(path):return p.m.read(path)
def case(source,dest,caseid):
    p.R=dest;dest.mkdir(parents=True,exist_ok=True)
    ref={(r['group'],r['technology'],r['price'],r['switch_cost']):r for r in read(source/'reference.csv')}
    rv={tuple(r[k] for k in KEYS):r for r in read(source/'rival-witnesses.csv')}
    rows=[];proof=[];eps=Q(p.CFG['strict_employer_improvement'])
    for r in read(source/'alignment.csv'):
        if r['verdict']!='ACCEPTED' or r['group']+':'+r['technology']!=caseid:continue
        k=tuple(r[z] for z in KEYS);v=rv[k]
        if v['verdict']=='NO_ADMITTED_RIVAL_IN_BANK':continue
        f=Q(v['rival_firm']);base=ref[k[:4]]
        new={x:Q(base[x]) for x in ('joint_lower','joint_upper','worker_a_ref','worker_b_ref')}
        new.update(firm_lower=f-eps,firm_upper=f)
        g,t,ps,ts,n,mode,wfloor=k
        z,l=p.check_case(g,t,Q(ps),Q(ts),n,mode,wfloor,new)
        z.update(known_rival_tier=v['rival_tier'],known_rival_source=v['rival_source_objective'],known_rival_firm=f)
        rows.append(z);proof.extend(l)
        print(*k,z['verdict'],z['basis'],z['leaves'],flush=True)
    # Some case could have no accepted target; use canonical headers from
    # source alignment roster to preserve deterministic merge.
    fields=list(read(source/'alignment.csv')[0])+['known_rival_tier','known_rival_source','known_rival_firm']
    p.write('global-challenge.csv',rows,fields)
    p.write('global-cover.csv',proof,(*KEYS,'schedule','piece','path','q_lo','q_hi','kind'))
def run(source):
    combos=[g+':'+t for g in p.m.n.design()['groups'] for t in p.TECH]
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp)
        def one(spec):
            i,c=spec;path=tmp/('case-%02d'%i);path.mkdir()
            with (path/'run.log').open('w') as f:
                proc=subprocess.run([sys.executable,str(p.H/'challenge16.py'),'--case',str(source),str(path),c],stdout=f,stderr=subprocess.STDOUT)
            if proc.returncode:raise RuntimeError(c+'\n'+(path/'run.log').read_text()[-5000:])
            print('CHALLENGED',c,flush=True)
            return path
        with ThreadPoolExecutor(max_workers=5) as pool:paths=list(pool.map(one,enumerate(combos)))
        for name in ('global-challenge.csv','global-cover.csv'):
            with (source/name).open('wb') as out:
                for i,path in enumerate(paths):
                    with (path/name).open('rb') as f:
                        if i:f.readline()
                        out.write(f.read())
if __name__=='__main__':
    if len(sys.argv)>1 and sys.argv[1]=='--case':case(Path(sys.argv[2]),Path(sys.argv[3]),sys.argv[4])
    else:run(Path(sys.argv[1] if len(sys.argv)>1 else p.R).resolve())
