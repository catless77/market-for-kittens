"""Ungated counterfactual at zero verification expense. The bank includes
both source objectives in every tier. A low-welfare bank witness is a valid
outside option for unrestricted signed sharing with identical actor floors.
Challenge ALL tiers to match it while satisfying the fixed welfare gate."""
from experiment17 import *
from concurrent.futures import ThreadPoolExecutor
import tempfile,subprocess
CK=(*KEYS,'tier')
CF=(*KEYS,'rival_tier','rival_objective','rival_firm','rival_joint','rival_transfer','rival_worker_a','rival_worker_b','gate','verdict','basis','challenge_tier','challenge_firm','challenge_joint')
TF=(*CK,'basis','verdict','cost','radius','transfer_lower','worker_a_floor','worker_b_floor','firm_weak','joint_weak','firm_strong','joint_strong','leaves','open_leaves','source_upper',*p.FIELDS)
LF=(*CK,'schedule','piece','path','q_lo','q_hi','kind')
def run_case(dest,caseid):
    g,t=caseid.split(':');dest.mkdir(parents=True,exist_ok=True)
    policies={key(x):x for x in read(R/'policy.csv') if x['verification_cost']=='0'}
    rows=[];ats=[];leaves=[]
    for ps in CFG['prices']:
      for ts in CFG['switch_costs']:
        ref=REFS[g,t,ps,ts];gate=ALPHA*Q(ref['joint_upper'])
        for w in CFG['worker_floors']:
          k=(g,t,ps,ts,w);wa,wb=floors(ref,w);pr=Q(ps);tau=Q(ts)
          best=None
          for n in p.NAMES:
              for obj in ('firm','joint'):
                  x=p.exact(g,t,n,p.P[g,t,obj,n,pr],p.cost(n,pr,tau),-p.K,wa,wb)
                  if x and x['joint']<gate and (best is None or x['firm']>best[2]['firm']):best=(n,obj,x)
          z=dict(zip(KEYS,k));z.update(gate=gate,rival_tier='',rival_objective='',rival_firm='',rival_joint='',rival_transfer='',rival_worker_a='',rival_worker_b='',challenge_tier='',challenge_firm='',challenge_joint='')
          if best is None:
              z.update(verdict='NO_LOW_RIVAL_IN_BANK',basis='FINITE_BANK')
          else:
              n,obj,x=best
              z.update(rival_tier=n,rival_objective=obj,**{'rival_'+f:x[f] for f in ('firm','joint','transfer','worker_a','worker_b')})
              f=x['firm'];known=policies[k]
              if known['verdict']=='ADOPT' and Q(known['firm_net'])>=f+EPS:
                  z.update(verdict='LOW_RIVAL_BEATEN',basis='POLICY_WITNESS',challenge_tier=known['tier'],challenge_firm=known['firm_net'],challenge_joint=known['joint_net'])
              else:
                  fake=dict(firm_lower=f-EPS,firm_upper=f,joint_lower=Q(ref['joint_upper']),joint_upper=Q(ref['joint_upper']),worker_a_ref=Q(ref['worker_a_ref']),worker_b_ref=Q(ref['worker_b_ref']))
                  verdicts={}
                  for tier in sorted(p.NAMES,key=lambda n:(n not in ref['joint_possible_tiers'].split('|'),p.NAMES.index(n))):
                      ans,ll=p.check_case(g,t,pr,tau,tier,'surplus',w,fake)
                      row=dict(zip(CK,(*k,tier)))
                      for fld in TF[len(CK):]:row[fld]=ans[fld]
                      ats.append(row);verdicts[tier]=ans['verdict']
                      for q in ll:leaves.append(dict(zip(LF,(*k,tier,*[q[fld] for fld in ('schedule','piece','path','q_lo','q_hi','kind')]))))
                      if ans['verdict']=='ACCEPTED':
                          z.update(challenge_tier=tier,challenge_firm=ans['firm'],challenge_joint=ans['joint']);break
                  verdict=classify(verdicts,p.NAMES)
                  z.update(verdict={'ADOPT':'LOW_RIVAL_BEATEN','NO_ADOPT':'LOW_RIVAL_DOMINATES_ALL_GATED','UNRESOLVED':'UNRESOLVED'}[verdict],basis='CONTINUOUS_CHALLENGE')
          rows.append(z);print(*k,z['verdict'],z['basis'],flush=True)
    write(dest,'ungated.csv',rows,CF);write(dest,'ungated-attempts.csv',ats,TF);write(dest,'ungated-covers.csv',leaves,LF)
def run(dest):
    combos=[g+':'+t for g in p.m.n.design()['groups'] for t in p.TECH]
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp)
        def one(spec):
            i,c=spec;path=tmp/('case-%02d'%i);path.mkdir()
            with (path/'run.log').open('w') as f:
                proc=subprocess.run([sys.executable,str(H/'counter17.py'),'--case',str(dest),str(path),c],stdout=f,stderr=subprocess.STDOUT)
            if proc.returncode:raise RuntimeError(c+'\n'+(path/'run.log').read_text()[-5000:])
            print('COUNTERFACTUAL',c,flush=True);return path
        with ThreadPoolExecutor(max_workers=5) as pool:paths=list(pool.map(one,enumerate(combos)))
        for name in ('ungated.csv','ungated-attempts.csv','ungated-covers.csv'):
            with (dest/name).open('wb') as out:
                for i,path in enumerate(paths):
                    with (path/name).open('rb') as f:
                        if i:f.readline()
                        out.write(f.read())
if __name__=='__main__':
    if sys.argv[1]=='--case':
        # The imported experiment17 R is deliberately replaced with the
        # exact experiment output being reproduced.
        R=Path(sys.argv[2]);run_case(Path(sys.argv[3]),sys.argv[4])
    else:run(Path(sys.argv[1]).resolve())
