"""Semantic mutation tests: each changed source compiles and a behavioral
witness must reject it (not an import or syntax failure)."""
from pathlib import Path
import tempfile,shutil,subprocess,sys,os
root=Path(__file__).resolve().parent
mutants={
"ESCALATE_WITHOUT_SIGNAL":("model.py",'if contract.escalate and public.prior_signal','if contract.escalate'),
"NEVER_ESCALATE":("model.py",'if contract.escalate and public.prior_signal','if False'),
"PRIVATE_WORLD_TO_CONTROLLER":("model.py",'c,escalated=choose(w.contracts[w.contract],w.contracts,Public(signal))','c,escalated=choose(w.contracts[w.contract],w.contracts,w)'),
"IGNORE_ATTRIBUTION":("model.py",'score_a=(1-c.credit)*a.score+c.credit*(a.base_output+a.own_gain+a.cooperation_sent)','score_a=a.score'),
"CREDIT_DESTROYED_OUTPUT":("model.py",'a.base_output+a.own_gain+a.cooperation_sent)','a.base_output+a.own_gain+a.cooperation_sent+a.harm_sent)'),
"BONUS_DOUBLE_COUNT":("model.py",'return replace(a,bonus=pa),replace(z,bonus=pb)','return replace(a,bonus=pa),replace(z,bonus=pa+pb)'),
"ALL_SIGNAL_TRUE_RATE":("model.py",'signal=mon.sensitivity if true else mon.false_signal','signal=mon.sensitivity'),
"IGNORE_REVIEW":("model.py",'upheld=mon.confirm_true if true else mon.confirm_false','upheld=ONE'),
"NO_MONITOR_COST":("model.py",'monitor_cost=mon.monitor_cost,credit_cost=c.credit_cost','monitor_cost=ZERO,credit_cost=c.credit_cost'),
"NO_REVIEW_COST":("model.py",'review_cost=mon.review_cost,process_cost=mon.process_cost','review_cost=ZERO,process_cost=mon.process_cost'),
"FREE_ATTRIBUTION":("model.py",'credit_cost=c.credit_cost,escalated=int(escalated)','credit_cost=ZERO,escalated=int(escalated)'),
"NO_PROCESS_COST":("model.py",'process_cost=mon.process_cost,','process_cost=ZERO,'),
"FALSE_IS_VERIFIED_TRUTH":("model.py",'ns=replace(s,base=ex,false_date=t,','ns=replace(s,base=replace(ex,core=replace(ex.core,last_verified=t)),false_date=t,'),
"FALSE_FINDING_NO_EXIT":("model.py",'ns=replace(s,base=ex,false_date=t,','ns=replace(s,base=n,false_date=t,'),
"PRIVATE_FALSE_PUBLIC":("model.py",'false_shared=t if tag=="shared" else s.false_shared','false_shared=t'),
"NO_FALSE_ACCESS_EFFECT":("model.py",'last_record=max(s.base.core.last_record,s.false_shared)','last_record=s.base.core.last_record'),
"OVERLAY_PERMANENT_TRUTH":("model.py",'record=t if n.core.last_record==t else s.base.core.last_record','record=n.core.last_record'),
"REVIEWS_HIDE_DISMISSED_SIGNAL":("model.py",'pr*signal*(1-upheld),n,r,v0,zdismiss,True','pr*signal*(1-upheld),n,r,v0,zdismiss,False'),
"DISMISSAL_CREATES_TRUE_RECORD":("model.py",'pr*signal*(1-upheld),n,r,v0,zdismiss,True','pr*signal*(1-upheld),replace(n,core=replace(n.core,last_verified=t)),r,v0,zdismiss,True'),
"DOUBLE_VERIFICATION":("model.py",'if n.core.last_verified==t:','if False:'),
"NO_ORDINARY_VICTIM_EXIT":("model.py",'risk=v.clamp(slot.harm_received*q.retention_sensitivity,ZERO,ONE)','risk=ZERO'),
"NO_FALSE_SANCTION_LOSS":("model.py",'false_worker_loss=q.discovery_loss,false_firm_cost=q.discovery_cost','false_worker_loss=ZERO,false_firm_cost=q.discovery_cost'),
"FALSE_SANCTION_NOT_EXPENSED":("model.py",'-o["process_cost"]-o["false_worker_loss"]','-o["process_cost"]'),
"MONITOR_COST_NOT_EXPENSED":("model.py",'-o["monitor_cost"]-o["review_cost"]','-o["review_cost"]'),
"NO_PURE_TIES":("decision.py",'u["net_U"]>=matrix[c,b][0]["net_U"]','u["net_U"]>matrix[c,b][0]["net_U"]'),
"BEST_CASE_PARTICIPATION":("decision.py",'if env.firm_low<firm_floor:','if env.firm_high<firm_floor:'),
"IGNORE_WORKER_RESERVATION":("decision.py",'if env.worker_low<worker_floor:','if False:'),
"IGNORE_HARM_SCREEN":("decision.py",'if require_harm_free and not env.harm_free:','if False:'),
"ARBITRARY_CONTRACT_TIE":("decision.py",'tuple(k for k in envs if k in eligible and eligible[k]==best)','tuple(k for k in envs if k in eligible and eligible[k]==best)[:1]'),
}
sources={k:(root/k).read_text() for k in ("model.py","decision.py")}
with tempfile.TemporaryDirectory() as td:
    p=Path(td);shutil.copytree(root/"inputs",p/"inputs");shutil.copy(root/"verify.py",p)
    for name,(file,a,b) in mutants.items():
        for k,s in sources.items():(p/k).write_text(s)
        s=sources[file]
        assert s.count(a)==1,(name,s.count(a))
        changed=s.replace(a,b);compile(changed,str(p/file),"exec");(p/file).write_text(changed)
        r=subprocess.run([sys.executable,"verify.py","--quick"],cwd=p,env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"},capture_output=True,text=True)
        if r.returncode==0 or not any(e in r.stderr for e in ("AssertionError","ValueError","TypeError")):
            raise AssertionError((name,r.returncode,r.stdout,r.stderr))
        print("PASS rejected",name,flush=True)
print(f"PASS {len(mutants)} compiled semantic mutants.",flush=True)
