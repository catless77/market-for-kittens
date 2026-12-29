"""Compile one single-site semantic mutant per subprocess."""
from pathlib import Path
import tempfile,subprocess,sys,os
D=Path(__file__).resolve().parent
mutants=[
 ("model11.py",'return (floor,target) if obj=="joint" else (target,floor)','return (target,floor) if obj=="joint" else (floor,target)',"swap fixed and optimized objective"),
 ("model11.py",'assert obj in ("firm","joint") and floor>=0 and target>=0','assert floor>=0 and target>=0',"accept unknown objective"),
 ("model11.py",'and floor>=0 and target>=0','and target>=0',"allow negative fixed floor"),
 ("model11.py",'and floor>=0 and target>=0','and floor>=0',"allow negative target"),
 ("model11.py",'return j if obj=="joint" else f','return f if obj=="joint" else j',"reverse optimized objective"),
 ("model11.py",'and (f if obj=="joint" else j)>=floor','',"ignore fixed-objective participation"),
 ("model11.py",'Z<=k<=CAP','k<=CAP',"allow negative signing"),
 ("model11.py",'Z<=k<=CAP','Z<=k',"ignore signing cap"),
 ("model11.py",'and f>=Z and j>=Z','and j>=Z',"allow negative firm margin"),
 ("model11.py",'and f>=Z and j>=Z','and f>=Z',"allow negative joint margin"),
 ("model11.py",'Q(x)*upper','Q(x)*anchor',"base retention floor on lower rather than upper"),
 ("model11.py",'all(0<=v<anchor for _,v in points)','all(0<=v<=upper for _,v in points)',"permit floor beyond proven feasible anchor"),
 ("model11.py",'points[0]==("0",Z)','True',"omit zero floor coverage"),
 ("model11.py",'points[i][1]<points[i+1][1]','points[i][1]<=points[i+1][1]',"duplicate threshold allowed"),
 ("model11.py",'assert 0<anchor<=upper','assert anchor>0',"allow anchor beyond global certificate"),
 ("model11.py",'and (screen=="productive" or int(r["all_cooperate"]))','',"ignore cooperative seed screen"),
 ("model11.py",'Q(r["joint_margin"]),obj,floor)','Q(r["joint_margin"]),obj,Z)',"seed may fail fixed floor"),
 ("model11.py",'return max(eligible,key=lambda z:(Q(z[obj+"_margin"]),Q(z[("joint" if obj=="firm" else "firm")+"_margin"])))','return min(eligible,key=lambda z:(Q(z[obj+"_margin"]),Q(z[("joint" if obj=="firm" else "firm")+"_margin"])))',"pick worse feasible seed"),
 ("model11.py",'lb=Q(hi["lower"]);ub=Q(lo["upper"])','lb=Q(lo["lower"]);ub=Q(hi["upper"])',"reverse monotone band endpoints"),
 ("model11.py",'assert Q(lo["floor"])<Q(hi["floor"])','pass',"ignore reversed floors"),
 ("model11.py",'assert lb<=ub','pass',"accept contradictory band"),
 ("model11.py",'ft,jt=demanded(obj,floor,target)','ft,jt=demanded(obj,Z,target)',"omit fixed floor in optimistic threshold"),
 ("model11.py",'target=m.grid_floor(incumbent+tol)','target=m.grid_floor(incumbent+2*tol)',"weaken requested proof gap"),
 ("audit11.py",'cap+[a.sub(f,(ft,Z,Z)) for f in firm]+[a.sub(j,(jt,Z,Z)) for j in joint]','cap+[a.sub(j,(jt,Z,Z)) for j in joint]',"auditor ignores firm floor"),
 ("audit11.py",'cap+[a.sub(f,(ft,Z,Z)) for f in firm]+[a.sub(j,(jt,Z,Z)) for j in joint]','cap+[a.sub(f,(ft,Z,Z)) for f in firm]',"auditor ignores joint floor"),
 ("audit11.py",'check(not pts or not a.inroot(z["row"],a.center(pts)),"exact simultaneous floor/target exclusion")','pass',"auditor accepts false threshold proof"),
 ("audit11.py",'check(b<=target,"residual valid upper bound")','pass',"auditor accepts too-small residual ceiling"),
 ("audit11.py",'any(f<=ft and j<=jt for f,j in prev)','any(f>=ft and j>=jt for f,j in prev)',"reverse proof subset implication")
]
for file,old,new,label in mutants:
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)
        for f in ("model11.py","audit11.py","verify.py"):
            code=(D/f).read_text()
            if f==file:
                assert old in code,label
                code=code.replace(old,new,1);compile(code,f,"exec")
            (p/f).write_text(code)
        (p/"inputs").symlink_to(D/"inputs",target_is_directory=True)
        run=subprocess.run([sys.executable,str(p/"verify.py")],text=True,capture_output=True,env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"})
        if run.returncode==0:raise AssertionError("surviving mutant: "+label)
        if "AssertionError" not in run.stderr:raise AssertionError((label,"non-semantic failure",run.stderr))
        print("PASS killed",label)
print("PASS",len(mutants),"compiled semantic mutants")
