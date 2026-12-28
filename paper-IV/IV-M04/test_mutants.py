"""Compiled semantic defects must be rejected by independent behavioral witnesses."""
from pathlib import Path
import tempfile,shutil,subprocess,sys,os
root=Path(__file__).resolve().parent
mutants={
"INTERACT_WITHOUT_COWORKER":('if not active and (xa!="neutral" or xb!="neutral")','if False'),
"RESIDUAL_TIME_BYPASS":('if x!="neutral" and s<1','if False'),
"MENU_IGNORES_BUNDLE_LOAD":('or w.base.capacity.worker-p.worker_time<1','or False'),
"MENU_IGNORES_CORRECTION":('if s.core.last_verified or w.base.capacity.worker-p.worker_time<1','if False or w.base.capacity.worker-p.worker_time<1'),
"ALL_PAY_RELATIVE":('s.relative_weight*clamp','clamp'),
"NO_RELATIVE_PAY":('s.relative_weight*clamp','ZERO*clamp'),
"UNCAPPED_SHARE":('clamp((y-z)/(2*s.score_scale),-Q(1,2),Q(1,2))','((y-z)/(2*s.score_scale))'),
"DOUBLE_PURSE":('return a,s.pool-a','return a,s.pool'),
"SINGLE_WORKER_BONUS":('if active else (ZERO,ZERO)','if True else (ZERO,ZERO)'),
"COOPERATION_CREDITED_TO_GIVER":('y=ya+aa+cb-hb;z=yb+ab+ca-ha','y=ya+aa+ca-hb;z=yb+ab+cb-ha'),
"HARM_CREATES_OWN_OUTPUT":('y=ya+aa+cb-hb;z=yb+ab+ca-ha','y=ya+aa+cb-hb+ha;z=yb+ab+ca-ha+hb'),
"NO_OUTPUT_LOSS":('y=ya+aa+cb-hb;z=yb+ab+ca-ha','y=ya+aa+cb;z=yb+ab+ca'),
"LOSS_UNBOUNDED":('min(p.harm,yb+ab+ca) if xa=="harm"','p.harm if xa=="harm"'),
"FREE_INTERACTION":('p.interaction_cost*int(xa!="neutral")','ZERO'),
"NO_HARM_VERIFICATION":('d=q.harm_verify if slot.action=="harm" else ZERO','d=ZERO'),
"DOUBLE_VERIFICATION":('if n.core.last_verified==t:','if False:'),
"NO_VICTIM_EXIT":('x=clamp(slot.harm_received*q.retention_sensitivity,ZERO,ONE)','x=ZERO'),
"PRIVATE_EVENT_BECOMES_PUBLIC":('last_record=t if tag=="shared" else ex.core.last_record','last_record=t'),
"VICTIM_ACCUSED":('emit(label+"/victim_ordinary_exit",rest*x,ex,rr,add(v,ef(harm_exit=1)))','emit(label+"/victim_ordinary_exit",rest*x,replace(ex,core=replace(ex.core,last_verified=t)),rr,add(v,ef(harm_exit=1)))'),
"FREE_ORDINARY_EXIT":('m.flow(U=-w.base.fixed.separation_loss,firm=-w.base.fixed.separation_cost)','m.flow()'),
"LEARNING_CREDIT_ON_EXIT":('skill=old.core.skill,','skill=n.core.skill,'),
"PROBABILITY_DOUBLE_COUNT":('rest=pr*(1-d)','rest=pr'),
"FIRM_BONUS_EXPENSE_OMITTED":('-o["bonus"]-o["interaction_discovery_cost"]','-o["interaction_discovery_cost"]'),
"POLICY_WORLD_ORACLE":('a=self.bpol[i](s,av,t)','a=self.bpol[i](s,self.w,t)'),
}
s=(root/"model.py").read_text()
with tempfile.TemporaryDirectory() as d:
    p=Path(d);shutil.copytree(root/"inputs",p/"inputs");shutil.copy(root/"verify.py",p)
    for name,(a,b) in mutants.items():
        # Actual payoff identity is implemented separately in path and
        # aggregate evaluators. Mutate both occurrences for that semantic defect.
        expected=2 if name=="FIRM_BONUS_EXPENSE_OMITTED" else 1
        assert s.count(a)==expected,(name,s.count(a))
        altered=s.replace(a,b);compile(altered,str(p/"model.py"),"exec")
        (p/"model.py").write_text(altered)
        r=subprocess.run([sys.executable,"verify.py","--quick"],cwd=p,env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"},capture_output=True,text=True)
        if r.returncode==0 or not any(e in r.stderr for e in ("AssertionError","ValueError","TypeError")):
            raise AssertionError((name,r.returncode,r.stdout,r.stderr))
        print("PASS rejected",name,flush=True)
print(f"PASS {len(mutants)} compiled semantic mutants.",flush=True)
