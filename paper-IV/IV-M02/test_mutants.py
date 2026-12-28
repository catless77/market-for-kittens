"""Inject valid semantic changes against unrelated frozen R/M01 and exact witnesses."""
import pathlib, shutil, subprocess, sys, tempfile
ROOT=pathlib.Path(__file__).resolve().parent
src=(ROOT/"model.py").read_text()
mutants={
"ERASE_HIRE_DATE_TRUTH": ('bad=(s.claim!=s.hire_skill)','bad=(s.claim!=s.skill)'),
"FLAG_BECOMES_DISCOVERY": ('fw,flagged=1,**common','fw,flagged=1,last_verified=t,last_record=t,**common'),
"ORDINARY_EXIT_BECOMES_DISCOVERY": ('fw-w.separation_cost,w.wage,y,status="U",**common','fw-w.separation_cost,w.wage,y,status="U",last_verified=t,last_record=t,**common'),
"PRIVATE_WORK_RECORD_LEAK": ('status="U",last_verified=t,**common','status="U",last_verified=t,last_record=t,**common'),
"IGNORE_DURATION": ('w.rho**s.spell','ONE'),
"IGNORE_RECORD_HIRE_EFFECT": ('w.reputation if active_record(s,w,t) else ONE','ONE'),
"COOLDOWN_OFF_BY_ONE": ('t-s.last_record<=w.cooldown','t-s.last_record<w.cooldown'),
"RECORD_EXPIRY_OFF_BY_ONE": ('t-s.last_record<=w.memory','t-s.last_record<w.memory'),
"FORGET_MATCH_EXIT": ('if n.status!="E":n=replace(n,claim="-",hire_skill="-")','if False:n=replace(n,claim="-",hire_skill="-")'),
"FORGET_REENTRY": ('entries=s.entries+1','entries=0'),
"FORGET_VERIFIED_RETURN": ('after_verified_entry=int(s.after_verified_entry or s.last_verified>0)','after_verified_entry=0'),
"ERASE_EVER_DISTRESS": ('ever=int(s.ever or n.status=="X")','ever=int(n.status=="X")'),
"WORLD_ORACLE_LEAK": ('a=policy(s,legal(s,w,t),t)','a=policy(s,w,t)'),
"CONTINUE_DEVIATION_AFTER_CORRECTION": ('and not (name in ("combined_correct","combined_repair") and s.last_verified)','and True'),
"WAGE_DOUBLE_COUNT": ('fw=y-w.wage-w.monitor','fw=y-w.monitor')
}
for name,(old,new) in mutants.items():
    assert src.count(old)==1,(name,src.count(old))
    with tempfile.TemporaryDirectory() as d:
        p=pathlib.Path(d);(p/"model.py").write_text(src.replace(old,new))
        compile((p/"model.py").read_text(),str(p/"model.py"),"exec")
        shutil.copy(ROOT/"verify.py",p);shutil.copytree(ROOT/"inputs",p/"inputs")
        run=subprocess.run([sys.executable,"verify.py"],cwd=p,text=True,capture_output=True)
        if run.returncode==0 or not any(e in run.stderr for e in ("AssertionError","ValueError")):
            raise AssertionError(f"unrejected or non-diagnostic mutant {name}: {run.stderr}")
        print(f"PASS rejected {name}")
print(f"PASS {len(mutants)} semantic mutants.")
