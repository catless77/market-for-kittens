"""Compile new semantic mutants and require the independent witnesses to reject."""
from pathlib import Path
import tempfile,subprocess,sys,os
D=Path(__file__).parent
mutants=[
 ("kernel.py",'out={n:x.x.Monitor(**{k:Q(v) for k,v in m.items()}) for n,m in d["schedules"].items()}','out={n:x.M["reviewed"] for n in d["schedules"]}',"collapse monitor catalogue"),
 ("kernel.py",'return replace(w,monitors={**w.monitors,"reviewed":monitor})','return w',"ignore alternate monitor"),
 ("kernel.py",'(1-q)*a+q*ca','ca',"ignore A attribution"),
 ("kernel.py",'(1-q)*b+q*cb','cb',"ignore B attribution"),
 ("kernel.py",'team=t*v("team_output")','team=Q(0)',"drop team reward"),
 ("kernel.py",'v("worker_A_before_bonus")+team/2','v("worker_A_before_bonus")+team',"double A team reward"),
 ("kernel.py",'v("worker_B_before_bonus")+team/2','v("worker_B_before_bonus")+team',"double B team reward"),
 ("kernel.py",'-(c-1)*v("monitor_review_cost")-team','-team',"omit cost uncertainty"),
 ("kernel.py",'-(c-1)*v("monitor_review_cost")-team', '-(c-1)*v("monitor_review_cost")',"omit team payroll"),
 ("kernel.py",'-team,-d','-team,d',"wrong firm pool slope"),
 ("kernel.py",'v("joint_nominal")-(c-1)*v("monitor_review_cost")','v("joint_nominal")',"ignore joint cost"),
 ("kernel.py",'bool(int(z["harm"]))','False',"ignore harmful response flag"),
 ("kernel.py",'bool(int(z["productive"]))','False',"ignore productive response flag"),
 ("kernel.py",'v("expected_false_victims"),bool','Q(0),bool',"ignore false discipline"),
 ("kernel.py",'if a+b!=d or ca+cb!=d:','if ca+cb!=d:',"drop raw conservation"),
 ("experiment.py",'u[-1].hc or a.lc','True',"fill missing endpoint"),
 ("experiment.py",'u[-1].hi==a.lo and (u[-1].hc or a.lc)','u[-1].hi>=a.lo and False',"omit connected union"),
 ("experiment.py",'u[-1].hi>a.lo','u[-1].hi<a.lo',"fill gap"),
 ("experiment.py",'if individual<n:return "SOME_SCENARIO_NOT_ADMITTED"','if individual<=n:return "SOME_SCENARIO_NOT_ADMITTED"',"erase group-only failure distinction"),
 ("experiment.py",'if admitted:return "COMMON_FEASIBLE"','if False:return "COMMON_FEASIBLE"',"erase common success"),
 ("experiment.py",'sum((a.hi-a.lo for a in z),Q(0))','sum((a.hi for a in z),Q(0))',"incorrect union length")
]
for file,old,new,name in mutants:
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)
        for f in ("kernel.py","experiment.py","verify.py"):
            code=(D/f).read_text()
            if f==file:
                a=code.count(old)
                assert a==1,(name,a)
                code=code.replace(old,new,1);compile(code,f,"exec")
            (p/f).write_text(code)
        (p/"inputs").symlink_to(D/"inputs",target_is_directory=True)
        run=subprocess.run([sys.executable,str(p/"verify.py")],capture_output=True,text=True,env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"})
        if run.returncode==0:raise AssertionError("surviving mutant: "+name)
        if not any(t in run.stderr for t in ("AssertionError","ValueError")):raise AssertionError((name,"unexpected failure",run.stderr))
        print("PASS killed",name,flush=True)
print("PASS",len(mutants),"compiled semantic mutants")
