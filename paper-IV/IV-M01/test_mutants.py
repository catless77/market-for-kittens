"""Inject valid, meaningful semantic changes, require reference checks to fail."""
import pathlib, shutil, subprocess, sys, tempfile
ROOT=pathlib.Path(__file__).resolve().parent
src=(ROOT/"model.py").read_text()
mutants={
"QUEUE_ASSESSMENT": ('26-15','26-14'),
"FLAG_PENALTY": ('q(world,"flag_loss") if event=="flag" else ZERO','ZERO if event=="flag" else q(world,"flag_loss")'),
"DETECTION_OMITTED": ('d = prob(q(world["sanction"][claim],action))','d = ZERO'),
"WAGE_DOUBLE_COUNT": ('output-wage-monitor','output-monitor'),
"LEARNING_OMITTED": ('l = ZERO if s.high else prob(q(a,"learn"))','l = ZERO'),
"RETENTION_OFF_BY_ONE": ('K = int(end and H>=2 and s.path[-1].startswith("stay"))','K = 0'),
"POSTHIRE_SANCTION_OMITTED": ('q(world,"detected_worker_loss") if detected else ZERO','ZERO'),
}
# First queue mutant is non-vacuous: 26-14 changes budget from 5 to 6.
for name,(old,new) in mutants.items():
    assert src.count(old)==1,name
    with tempfile.TemporaryDirectory() as d:
        p=pathlib.Path(d)
        (p/"model.py").write_text(src.replace(old,new))
        compile((p/"model.py").read_text(),str(p/"model.py"),"exec")
        shutil.copy(ROOT/"verify.py",p)
        shutil.copytree(ROOT/"inputs",p/"inputs")
        run=subprocess.run([sys.executable,"verify.py"],cwd=p,text=True,capture_output=True)
        if run.returncode==0 or "AssertionError" not in run.stderr:
            raise AssertionError(f"unrejected or non-diagnostic mutant {name}: {run.stderr}")
        print(f"PASS rejected {name}")
print(f"PASS {len(mutants)} semantic mutants.")
