"""Semantic tampering of actual sealed CSV evidence. Each independent auditor
must reject the perturbed row for its specific semantic reason."""
from pathlib import Path
import tempfile,subprocess,csv,sys
from fractions import Fraction as Q
from concurrent.futures import ThreadPoolExecutor
H=Path(__file__).resolve().parent;R=H/'m17-results'
def amend(rows,pred,chg):
    for r in rows:
        if pred(r):chg(r);return
    raise AssertionError('no target')
def set1(pred,field,val):return lambda rows:amend(rows,pred,lambda r:r.update({field:val}))
def remove(pred):
    def f(rows):
        for i,r in enumerate(rows):
            if pred(r):del rows[i];return
        raise AssertionError('no target')
    return f
ANY=lambda r:True
ADOPT=lambda r:r['verdict']=='ADOPT' and Q(r['verification_cost'])>0
MON=lambda r:r['basis']=='MONOTONE_EXCLUSION'
EX=lambda r:r['verdict']=='EXCLUDED'
# Remove one attempted tier from the first all-tier proof, determined from
# the unmodified policy evaluation rather than a hard-coded row index.
with (R/'policy.csv').open() as f:
    first=next(r for r in csv.DictReader(f) if r['basis']=='ALL_TIER_COVER')
keys=('group','technology','price','switch_cost','worker_floor','verification_cost')
target=lambda r:all(r[k]==first[k] for k in keys)
CASES=[
('missing policy row','policy.csv','run',lambda r:r.pop(0),'complete policy roster'),
('invented welfare gate','policy.csv','run',set1(ANY,'gate','0'),'policy gate'),
('verification omitted in joint','policy.csv','run',lambda rows:amend(rows,ADOPT,lambda r:r.update(joint_net=str(Q(r['joint_net'])+Q(r['verification_cost'])))),'net joint'),
('wrong monotonic source','policy.csv','run',lambda rows:amend(rows,MON,lambda r:r.update(origin_cost=r['verification_cost'])),'earlier direct actual proof'),
('weak tie requirement inflated','attempts.csv','run',lambda rows:amend(rows,ANY,lambda r:r.update(firm_weak=str(Q(r['firm_weak'])+Q(1,1000000)))),'attempt firm_weak'),
('invented actual transfer','attempts.csv','run',set1(lambda r:r['verdict']=='ACCEPTED','transfer','1'),'signed transfer and net participation'),
('missing entire tier attempt','attempts.csv','run',remove(target),'all five tiers tested'),
('missing continuous leaf','covers.csv','run',lambda r:r.pop(0),'cover cardinality'),
('false empty root endpoints','covers.csv','run',set1(lambda r:r['kind']=='NO_WELFARE_CAP','q_lo','0'),'empty root endpoints'),
('invented ungated rival surplus','ungated.csv','counter',set1(ANY,'rival_firm','1'),'raw best low rival firm'),
('misreported certification need','ungated.csv','counter',set1(lambda r:r['verdict']=='LOW_RIVAL_DOMINATES_ALL_GATED','verdict','LOW_RIVAL_BEATEN'),'even a tie impossible'),
('missing ungated leaf','ungated-covers.csv','counter',lambda r:r.pop(0),'cover cardinality'),
('invented continuous cost endpoint','cost-brackets.csv','derived',set1(ANY,'adopt_through','1'),'strong lower endpoint'),
('relabel prior compliant rival','previous-rivals.csv','derived',lambda rows:amend(rows,ANY,lambda r:r.update(passes_gate=str(1-int(r['passes_gate'])))),'previous rivals need not all be harmful'),
]
def one(case):
    name,file,mode,mutate,marker=case
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp)
        for f in R.glob('*.csv'):
            if f.name!=file:(tmp/f.name).symlink_to(f)
        with (R/file).open(newline='') as f:
            rd=csv.DictReader(f);fields=rd.fieldnames;rows=list(rd)
        mutate(rows)
        with (tmp/file).open('w',newline='') as f:
            w=csv.DictWriter(f,fieldnames=fields,lineterminator='\n');w.writeheader();w.writerows(rows)
        code='import audit17 as a; from pathlib import Path; import sys; a.R=Path(sys.argv[1]); '
        code+= {'run':'a.run()','counter':'import audit_counter17 as b; b.run_counter()','derived':'import audit_derived17 as b; b.run_derived()'}[mode]
        p=subprocess.run([sys.executable,'-c',code,str(tmp)],cwd=H,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        assert p.returncode!=0 and 'AssertionError' in p.stdout and marker in p.stdout,(name,p.returncode,p.stdout[-1500:])
        return 'REJECTED '+name+' : '+marker
if __name__=='__main__':
    with ThreadPoolExecutor(max_workers=4) as pool:
        for x in pool.map(one,CASES):print(x,flush=True)
    print('PASS',len(CASES),'semantic evidence tamper probes',flush=True)
