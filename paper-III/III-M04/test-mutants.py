#!/usr/bin/env python3
from pathlib import Path
import tempfile,shutil,subprocess,sys
ROOT=Path(__file__).resolve().parent
mutants=[
 ("screen_factor","h*=.65","h*=.75"),
 ("retention_regime","r=.70*.8","r=.70"),
 ("charge_on_hire",'(a=="work" and not s.work_seen) if contract.trigger=="first_work"','(label=="hire") if contract.trigger=="first_work"'),
 ("repeated_first_fee",'(a=="work" and not s.work_seen) if contract.trigger=="first_work"','(a=="work") if contract.trigger=="first_work"'),
 ("refund_after_separation",'refund=contract.refund if s.first_hire==0 else 0','refund=contract.refund if s.status!="E" else 0'),
 ("refund_cures_reserve",'int(s.minimum<cfg.reserve)','int(final<cfg.reserve)'),
 ("publication_selection",'resolved*cfg.resolved_visibility','resolved*cfg.unresolved_visibility'),
 ("effort_tie",'values[e]>=top-TOL','values[e]>top'),
 ("reserve_gate",'and a["max_B"]<=.10+TOL',''),
 ("cash_fallback",'if legal(s,"bridge"):return "bridge"','if legal(s,"stop"):return "stop"'),
]
original=(ROOT/"model.py").read_text()
with tempfile.TemporaryDirectory() as d:
    p=Path(d)
    shutil.copyfile(ROOT/"verify.py",p/"verify.py")
    for x in ("evidence","generated"):shutil.copytree(ROOT/x,p/x)
    for name,before,after in mutants:
        assert original.count(before)==1,(name,original.count(before))
        (p/"model.py").write_text(original.replace(before,after,1))
        r=subprocess.run([sys.executable,"-B","verify.py"],cwd=p,text=True,capture_output=True)
        assert r.returncode!=0 and "AssertionError" in r.stderr,(name,r.stdout,r.stderr)
        print("PASS rejected: "+name)
