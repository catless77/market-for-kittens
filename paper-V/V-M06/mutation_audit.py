"""Source-level semantic mutants; original files never changed."""
from pathlib import Path
import tempfile,subprocess,sys,shutil,json
root=Path(__file__).parent
mutants=[
("force_no_individual_harm","lo,hi=max(ZERO,delta),min(p1,ONE-p0)","lo,hi=max(ZERO,delta),max(ZERO,delta)","test_response"),
("wrong_frechet_lower","lo=max(ZERO,p1+s-ONE)-min(p0,s)","lo=max(ZERO,p1+s-ONE)-max(ZERO,p0+s-ONE)","test_x_bounds"),
("assume_orientation","if mode.endswith(\"oriented\"):","if True:","test_x_bounds"),
("drop_measurement_cost","x-c*s-d,delta-x-c*(ONE-s)-d","x-c*s,delta-x-c*(ONE-s)","test_payoff_values"),
("non_strict_gain","int(emax>d)","int(emax>=d)","test_boundary_tie"),
("wrong_regret_comparator","max(max(v)-v[i] for v in endpoints)","min(max(v)-v[i] for v in endpoints)","test_absolute_fee_and_threshold"),
("late_as_offer_effect","w0,w0+itt)]","w0,w0+F(wb[\"late\"]))]","test_itt"),
("drop_offer_burden","(ZERO,delta-c,x-c*s-d","(ZERO,delta,x-c*s-d","test_payoff_values"),
("wrong_monotone_bound","min(delta,s)","min(p1,s)","test_x_bounds"),
("omit_fee_from_certificate","c*s+d+immediate","c*s+immediate","test_absolute_fee_and_threshold"),
]
source=(root/"bounds.py").read_text()
result=[]
for name,old,new,test in mutants:
    assert source.count(old)==1,(name,source.count(old))
    with tempfile.TemporaryDirectory() as d:
        p=Path(d)
        (p/"bounds.py").write_text(source.replace(old,new,1))
        for file in ("test_bounds.py","evidence.csv"):
            shutil.copyfile(root/file,p/file)
        compile((p/"bounds.py").read_text(),str(p/"bounds.py"),"exec")
        run=subprocess.run([sys.executable,"-m","unittest","-v",f"test_bounds.Tests.{test}"],cwd=p,capture_output=True,text=True)
        killed=run.returncode!=0 and (f"FAIL: {test}" in run.stderr or f"ERROR: {test}" in run.stderr)
        result.append(dict(mutant=name,anchor=old,replacement=new,test=test,killed=killed,exit=run.returncode,output=run.stderr))
        print("KILLED" if killed else "SURVIVED",name,test)
(root/"mutation-audit.json").write_text(json.dumps(result,indent=2)+"\n")
assert all(x["killed"] for x in result)
