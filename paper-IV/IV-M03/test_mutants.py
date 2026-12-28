"""Semantic mutants must compile, then fail a behavioral witness."""
from pathlib import Path
import tempfile,shutil,subprocess,sys,os
root=Path(__file__).resolve().parent
mutants={
"WORKER_CAPACITY_BYPASS":("self.worker_time>c.worker","False"),
"PROVIDER_CAPACITY_BYPASS":("self.provider_primary>c.provider","False"),
"DISCLOSURE_ALWAYS_REQUIRED":("p.dual and p.disclosure_required and not p.disclosed","p.dual and not p.disclosed"),
"PERMISSION_ALWAYS_REQUIRED":("p.dual and p.permission_required and not p.permission_granted","p.dual and not p.permission_granted"),
"ALL_DELEGATION_DECEPTIVE":("p.delegated and not p.delegation_allowed","p.delegated"),
"PERMISSION_MASKS_SHORTFALL":("bool(primary or personal or permission or disclosure or delegation)","bool(permission or disclosure or delegation)"),
"DOUBLE_PROVIDER_OUTPUT":("y=own_y+provider_y","y=own_y+2*provider_y"),
"FREE_PROVIDER_FOR_WORKER":("U=old.wage+sw-pw-effort","U=old.wage+sw-effort"),
"SECOND_WAGE_NOT_EXPENSED":("second_firm=sy-sw-sm","second_firm=sy-sm"),
"PROVIDER_COST_OMITTED":("provider=pw-pc","provider=pw"),
"PROVIDER_CREDITS_SKILL":("l=old.learn[legacy]*Q(p.own_primary,p.primary_required)","l=old.learn[legacy]*Q(p.own_primary+p.provider_primary,p.primary_required)"),
"COMPENSATION_FOLLOWS_ACTUAL_NOT_PROMISED":('sw=q["secondary_wage_per_required"]*p.secondary_required','sw=q["secondary_wage_per_required"]*p.own_secondary'),
"PREPAY_MENU_BYPASS":("s.core.cash>=prepay(p,w.capacity)","True"),
"PREPAY_CASH_NOT_DEBITED":("cash=cs.cash-prepay(p,w.capacity)+","cash=cs.cash+"),
"VERIFICATION_ON_COMPLIANCE":('dP=q["primary_bundle_verify"] if g.primary_departure else ZERO','dP=q["primary_bundle_verify"]'),
"SECONDARY_DISCOVERY_FIRES_PRIMARY":('add(prefix+"stay",weight*r*(1-l),True,cause=cause,shared=shared)','add(prefix+"stay",weight*r*(1-l),cause!="secondary",cause=cause,shared=shared)'),
"ORDINARY_EXIT_CREATES_RECORD":("last_record=t if shared else cs.last_record","last_record=t if shared or not stays else cs.last_record"),
"CONTINUE_AFTER_DISCOVERY":('and not s.core.last_verified and plan!="single"','and plan!="single"'),
"WORLD_ORACLE_LEAK":("a=policy(s,legal(s,w,t),t)","a=policy(s,w,t)"),
"HAZARD_DOUBLE_COUNT":("(1-d0)*(1-dP)*dS","(1-d0)*dS"),
}
s=(root/"model.py").read_text()
with tempfile.TemporaryDirectory() as d:
    p=Path(d);shutil.copytree(root/"inputs",p/"inputs");shutil.copy(root/"verify.py",p)
    for name,(a,b) in mutants.items():
        assert s.count(a)==1,(name,s.count(a))
        changed=s.replace(a,b)
        compile(changed,str(p/"model.py"),"exec")
        (p/"model.py").write_text(changed)
        r=subprocess.run([sys.executable,"verify.py","--quick"],cwd=p,capture_output=True,text=True,env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"})
        if r.returncode==0 or not any(e in r.stderr for e in ("AssertionError","ValueError","TypeError")):
            raise AssertionError((name,r.returncode,r.stdout,r.stderr))
        print("PASS rejected",name,flush=True)
print(f"PASS {len(mutants)} compiled semantic mutants.",flush=True)
