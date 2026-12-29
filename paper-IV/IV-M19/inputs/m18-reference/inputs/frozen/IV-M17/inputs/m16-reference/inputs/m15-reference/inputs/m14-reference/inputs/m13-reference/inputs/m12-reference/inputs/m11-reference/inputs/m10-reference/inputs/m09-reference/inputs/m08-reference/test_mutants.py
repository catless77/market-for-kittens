"""Compile behaviorally distinct M08 mutants; require semantic witness rejection."""
from pathlib import Path
import tempfile,subprocess,sys,os
D=Path(__file__).parent
mutants=[
 ("geometry.py","if u*v<0:","if False:","omit line intersection"),
 ("geometry.py","turn(a,b,p)>0 if strict","turn(a,b,p)>=0 if strict","admit excluded face boundary"),
 ("geometry.py","return a<p<b if strict else a<=p<=b","return a<=p<=b","admit excluded edge endpoint"),
 ("geometry.py","return sorted([(p,) for p in vertices])+sorted(es)+sorted(faces)","return sorted(es)+sorted(faces)","omit singleton cells"),
 ("geometry.py","return sorted([(p,) for p in vertices])+sorted(es)+sorted(faces)","return sorted([(p,) for p in vertices])+sorted(faces)","omit edge cells"),
 ("geometry.py","return sorted([(p,) for p in vertices])+sorted(es)+sorted(faces)","return sorted([(p,) for p in vertices])+sorted(es)","omit interior faces"),
 ("geometry.py","return inside(cell,p) and (not ratio or p[0]>0)","return inside(cell,p,strict=False) and (not ratio or p[0]>0)","close projected boundaries"),
 ("geometry.py","a==out[-1][1] and (lc or out[-1][3])","a==out[-1][1]","fill missing singleton"),
 ("geometry.py","a<out[-1][1]","a>out[-1][1]","fill positive gap"),
 ("model8.py","a,ca-a)","a,ca)","wrong A attribution slope"),
 ("model8.py","b,cb-b)","b,cb)","wrong B attribution slope"),
 ("model8.py","-t*v(\"team_output\"),-d","-t*v(\"team_output\"),d","reverse payroll"),
 ("model8.py","-fee*self.d","Q(0)","drop quality expense"),
 ("model8.py","Q(1,2)))","Q(1)))","charge one instead of two signing transfers"),
 ("model8.py","[(Q(0),cap,-Q(1))]","[ZERO]","ignore license capacity"),
 ("model8.py","if fixed_k is None:","if True:","ignore fixed signing transfer"),
 ("model8.py","if any(v.harm for v in z):","if False:","ignore harmful tied response"),
 ("model8.py","if any(not v.prod for v in z):","if False:","ignore nonproductive tied response"),
 ("model8.py","if any(v.error>error_cap for v in z):","if any(v.error>=error_cap for v in z):","exclude exact error cap"),
 ("experiment.py","attained=admitted(g.centroid([p for p in poly if p[1]==h]))","attained=True","false attainment of open fee supremum"),
 ("experiment.py","int(h==maxfee)","0","hide fee censoring")
]
for file,old,new,name in mutants:
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)
        for f in ("geometry.py","model8.py","experiment.py","audit.py","verify.py"):
            code=(D/f).read_text()
            if f==file:
                assert old in code,name
                code=code.replace(old,new,1);compile(code,f,"exec")
            (p/f).write_text(code)
        (p/"inputs").symlink_to(D/"inputs",target_is_directory=True)
        run=subprocess.run([sys.executable,str(p/"verify.py")],capture_output=True,text=True,env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"})
        if run.returncode==0:raise AssertionError("surviving mutant: "+name)
        if not any(t in run.stderr for t in ("AssertionError","ValueError","ZeroDivisionError")):raise AssertionError((name,"unexpected failure",run.stderr))
        print("PASS killed",name,flush=True)
print("PASS",len(mutants),"compiled semantic mutants")
