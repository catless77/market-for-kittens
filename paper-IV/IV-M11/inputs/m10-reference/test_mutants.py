"""Compile one source mutant at a time; require behaviorally detected failure."""
from pathlib import Path
import tempfile,subprocess,sys,os
D=Path(__file__).resolve().parent
mutants=[
 ("model10.py","poly=g.intersect(TRI,lines)","poly=TRI","omit unilateral response constraints"),
 ("model10.py","marks.update(p[0] for p in poly)","pass","omit response polygon endpoint"),
 ("model10.py","if max(l,u)<q<min(r,v):marks.add(q)","if False:marks.add(q)","omit interior edge intersections"),
 ("model10.py","ycells.append((b,b))","pass","omit singleton tie slices"),
 ("model10.py","g.inside(p,sample,False)","g.inside(p,sample,True)","drop weak boundary responses"),
 ("model10.py","if row[\"status\"]!=\"SCREEN_PASS\":bad.add(row[\"status\"])","if row[\"status\"]!=\"SCREEN_PASS\":bad={row[\"status\"]}\n            else:bad=set()","ignore future unsafe quality"),
 ("model10.py","lower={ZERO,*future,*defs","lower={ZERO,*defs","drop later-cell participation"),
 ("model10.py","return (a+b*lo,-b*lo/r,b/r),(a+b*hi,-b*hi/r,b/r)","return (a+b*hi,-b*hi/r,b/r),(a+b*lo,-b*lo/r,b/r)","reverse optimistic/pessimistic fee"),
 ("model10.py","if r==0:return ZERO,ZERO","if r==0:return (O,Z,Z),(O,Z,Z)","charge origin investment unnecessarily"),
 ("model10.py","scale(fee,z.d)","fee","ignore per-slot cost incidence"),
 ("model10.py","sub(x,scale(l,2))","sub(x,l)","charge one signing transfer"),
 ("model10.py","caps=[sub((CAP,Z,Z),l) for l in lower]","caps=[]","omit signing cap"),
 ("model10.py","([] if obj==\"firm\" else firm)","[]","ignore firm participation for joint objective"),
 ("model10.py","q if q and g.inside(root,g.centroid(q)) else ()","q","accept excluded response boundary"),
 ("model10.py","fee*z.d-2*k","fee*z.d-k","undercharge exact signing"),
 ("model10.py","fee*z.d-2*k","fee-2*k","incorrect exact fee incidence"),
 ("model10.py","return a,b\ndef grid_floor","return a,a\ndef grid_floor","duplicate split child"),
 ("model10.py","tuple((1023*a+b)/1024 for a,b in zip(v,center))","v","return excluded witness"),
 ("model10.py","return Q(v*10**9//1,10**9)","return Q(v*10**9//1+1,10**9)","round threshold upward"),
 ("model10.py","cap+[sub(l,(ft,Z,Z)) for l in firm]+[sub(l,(jt,Z,Z)) for l in joint]","cap+[sub(l,(jt,Z,Z)) for l in joint]","ignore dual firm threshold"),
 ("model10.py","cap+[sub(l,(ft,Z,Z)) for l in firm]+[sub(l,(jt,Z,Z)) for l in joint]","cap+[sub(l,(ft,Z,Z)) for l in firm]","ignore dual joint threshold"),
 ("audit.py","check(not pts or not inroot(z[\"row\"],center(pts)),\"leaf exact relaxed threshold exclusion\")","pass","auditor accepts false upper bound"),
 ("audit.py","check(any(p[0].startswith(path+\"0\") for p in by) and any(p[0].startswith(path+\"1\") for p in by),\"both split descendants covered\")","if not any(p[0].startswith(path+\"0\") for p in by) or not any(p[0].startswith(path+\"1\") for p in by):return nodes","auditor accepts missing proof subtree"),
 ("audit.py","check(not pts or not inroot(z[\"row\"],center(pts)),\"simultaneous threshold exclusion\")","pass","auditor accepts false dual exclusion")
]
for file,old,new,label in mutants:
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)
        for f in ("model10.py","audit.py","verify.py"):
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
