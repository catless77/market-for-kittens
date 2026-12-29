"""Compile one source mutation per test; require an assertion failure."""
from pathlib import Path
import tempfile,subprocess,sys,os
D=Path(__file__).resolve().parent
mutants=[
 ("return self.lo<self.hi or self.lo==self.hi and self.lc and self.hc","return self.lo<=self.hi","close excluded singleton"),
 ("self.lo==x and self.lc","self.lo==x","ignore open lower endpoint"),
 ("if b==0:return iv if a>=0 else None","if b==0:return iv","ignore constant infeasibility"),
 ("if r>iv.lo:iv=Interval","if r>=iv.lo:iv=Interval","close inherited lower boundary"),
 ("if b not in by or (a>by[b] if high else a<by[b])","if b not in by or (a<by[b] if high else a>by[b])","reverse equal-slope envelope"),
 ("if iv.lo<q<iv.hi:candidates.add(q)","if False:candidates.add(q)","skip objective kink"),
 ("attained=restrict(iv,(sub(l,(v,ZERO)) for l in ll))","attained=point(iv.lo)","false supremum attainment"),
 ("iv=restrict(Interval(base,ONE),[sub(wa,pay[c,b][0]) for c in m.ROLES]+[sub(wb,pay[a,c][1]) for c in m.ROLES])","iv=Interval(base,ONE)","ignore unilateral deviations"),
 ("ivs.append(point(r))","pass","omit singleton tie cell"),
 ("if any(not r for r in rr.values()):","if False:","ignore missing pure responses"),
 ("if any(z.harm for z in zs):","if False:","ignore harm"),
 ("if any(not z.prod for z in zs):","if False:","ignore nonproductive responses"),
 ("if any(z.error>cap for z in zs):","if any(z.error>=cap for z in zs):","reject exact false-victim cap"),
 ("if status!=\"SCREEN_PASS\":bad.add(status)","if status!=\"SCREEN_PASS\":bad={status}\n        else:bad=set()","ignore future quality failure"),
 ("const=max([const]+[val(l,iv.hi) for l in lines])","const=max([const]+[val(l,iv.lo)*0 for l in lines])","drop upper endpoint bound"),
 ("lower=prune([(const,ZERO),*lines],high=True)","lower=prune([(const,ZERO)],high=True)","drop variable lower endpoint bound"),
 ("fl[0]*z.d,-fl[1]*z.d","fl[0],-fl[1]","fee not per eligible slot"),
 ("p*z.d-z.ff","-p*z.d-z.ff","reverse pool expense"),
 ("scale(f,Q(1,2))","scale(f,Q(1))","charge only one transfer"),
 ("[(CAP,ZERO),*[scale","[(Q(1),ZERO),*[scale","ignore signing cap"),
 ("-2*k,min(val(l,q)","-k,min(val(l,q)","incorrect net employer surplus"),
 ("s1/2-Q(7,2)*s2,4*s2","-3*s2,4*s2","discontinuous fee curve")
]
for old,new,label in mutants:
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp);src=(D/"model9.py").read_text();assert old in src,label
        mutated=src.replace(old,new,1);compile(mutated,"model9.py","exec")
        (p/"model9.py").write_text(mutated)
        (p/"verify.py").write_text((D/"verify.py").read_text())
        (p/"inputs").symlink_to(D/"inputs",target_is_directory=True)
        run=subprocess.run([sys.executable,str(p/"verify.py")],text=True,capture_output=True,env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"})
        if run.returncode==0:raise AssertionError("surviving mutant: "+label)
        if "AssertionError" not in run.stderr:raise AssertionError((label,"non-semantic failure",run.stderr))
        print("PASS killed",label)
print("PASS",len(mutants),"compiled semantic mutants")
