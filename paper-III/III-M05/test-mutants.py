#!/usr/bin/env python3
from pathlib import Path
import tempfile,shutil,subprocess,sys
ROOT=Path(__file__).resolve().parent
mutants=[
 ("drop_retention_regime",'groups[kern,float(r["screen"]),float(r["retention"])]','groups[kern,float(r["screen"]),1.]'),
 ("screen_factor","return h*self.screen,f","return h,f"),
 ("analytic_deadline","E=h*r*r+(1-h*r)*y","E=h*r+(1-h*r)*y"),
 ("split_stay_trigger",'fs=c.fs if a=="work" and label=="stay" and not s.stay else 0','fs=c.fs if a=="work" and not s.stay else 0'),
 ("repeat_work_fee",'fw=c.fw if a=="work" and not s.work else 0','fw=c.fw if a=="work" else 0'),
 ("late_only_rebate","release=c.rebate if t==c.release else 0","release=c.rebate if t==cfg.H+1 else 0"),
 ("double_rebate","rebate_rest=c.rebate-s.rebate","rebate_rest=c.rebate"),
 ("terminal_cash_as_reserve","B=int(s.minimum<cfg.reserve)","B=int(final<cfg.reserve)"),
 ("wrong_refund_incentive","c.refund*(1-a[\"J\"])","c.refund*a[\"J\"]"),
 ("ignore_quality","return (1-a[\"J\"])*v0+a[\"J\"]*v1","return ((1-a[\"J\"])*v0+a[\"J\"]*v1)/factor"),
 ("swap_resolution",'(1-fb.s0)*fb.vu+fb.s0*fb.vr','(1-fb.s1)*fb.vu+fb.s1*fb.vr'),
 ("vertex_false_uniform","counts[e]==len(rows)","counts[e]>0"),
]
source=(ROOT/"stress.py").read_text()
with tempfile.TemporaryDirectory() as d:
 p=Path(d)
 for f in ("verify.py","run.py"):shutil.copyfile(ROOT/f,p/f)
 for q in ("evidence","generated"):shutil.copytree(ROOT/q,p/q)
 for name,before,after in mutants:
  assert source.count(before)==1,(name,source.count(before))
  (p/"stress.py").write_text(source.replace(before,after,1))
  r=subprocess.run([sys.executable,"-B","verify.py"],cwd=p,text=True,capture_output=True)
  assert r.returncode!=0 and "AssertionError" in r.stderr,(name,r.stdout,r.stderr)
  print("PASS rejected: "+name,flush=True)
