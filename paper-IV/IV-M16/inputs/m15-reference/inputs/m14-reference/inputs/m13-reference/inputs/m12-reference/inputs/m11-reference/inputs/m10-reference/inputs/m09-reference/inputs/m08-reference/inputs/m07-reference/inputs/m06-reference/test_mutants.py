"""Mutation cases must compile and be rejected by executable semantic witnesses."""
from pathlib import Path
import tempfile,subprocess,sys,os
D=Path(__file__).parent
mutants=[
 ("model.py","(1-accuracy)*moment.raw_a+accuracy*moment.credit_a","moment.credit_a","ignore A attribution"),
 ("model.py","(1-accuracy)*moment.raw_b+accuracy*moment.credit_b","moment.credit_b","ignore B attribution"),
 ("model.py","team*moment.team_output","ZERO","discard team reward"),
 ("model.py",'a["net_U"]-a["bonus"]+team_total/2','a["net_U"]-a["bonus"]+team_total',"double A reward"),
 ("model.py","-team_total,-moment.exposure",",-moment.exposure","omit team payroll"),
 ("model.py","(cost_scale-1)*(p[\"monitor_cost\"]+p[\"review_cost\"])-team_total","ZERO-team_total","omit cost shock"),
 ("model.py","else:moment=(ZERO,)*6","else:moment=(ZERO,)*5+(ONE,)","reward solo output"),
 ("model.py","ls[0].score+ls[1].score","ls[0].score","omit B physical output"),
 ("model.py","self.raw_a+self.raw_b!=self.exposure or ","","omit raw moment conservation"),
 ("model.py",'if self.base[0]["bonus"]!=POOL*self.credit_a or self.base[1]["bonus"]!=POOL*self.credit_b:',"if False:","omit credited predecessor check"),
 ("regions.py","if line.b>0:","if line.b<0:","reverse slope direction"),
 ("regions.py","self.lo==self.hi and self.lc and self.hc","self.lo==self.hi","admit open singleton"),
 ("regions.py","return self.lo if self.lc else (self.lo+self.hi)/2","return self.lo","open boundary witness"),
 ("regions.py","yield Interval(z,z)","if z in (ZERO,MAX_POOL):yield Interval(z,z)","drop internal ties"),
 ("regions.py","all(game[a,b].b.at(p)>=game[a,c].b.at(p) for c in ROLES)","True","ignore B deviations"),
 ("regions.py","all(game[a,b].a.at(p)>=game[c,b].a.at(p) for c in ROLES)","all(game[a,b].a.at(p)>game[c,b].a.at(p) for c in ROLES if c!=a)","drop weak A ties"),
 ("regions.py","upper=set(upper)|{Aff(TRANSFER_CAP)}","upper=set(upper)","omit signing cap"),
 ("regions.py","lower=set(lower)|{Aff()}","lower=set(lower)","admit negative signing transfer"),
 ("regions.py","for k in r:","for k in r[:1]:","ignore tied responses"),
 ("regions.py","for name,g,ur,fr in scenarios:","for name,g,ur,fr in scenarios[:1]:","ignore other scenarios"),
 ("regions.py","if not r:status=\"UNRESOLVED_NO_PURE\";continue","if not r:continue","omit no-pure guard"),
 ("regions.py","if any(z.harm for _,_,z,_,_ in allz)","if False","ignore harm"),
 ("regions.py","elif require_productive and any(not z.productive for _,_,z,_,_ in allz)","elif False","ignore productivity"),
 ("regions.py","elif any(z.false>false_cap for _,_,z,_,_ in allz)","elif False","ignore error cap"),
 ("regions.py","z.false>false_cap","z.false>=false_cap","reject equality at error cap"),
 ("regions.py","(z.firm-Aff(fr)).scale(Q(1,2))","(z.firm-Aff(fr))","charge just one transfer"),
 ("regions.py","lower.extend((Aff(ur)-z.a,Aff(ur)-z.b))","lower.append(Aff(ur)-z.a)","ignore B participation"),
]
for filename,old,new,name in mutants:
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)
        for f in ("model.py","regions.py","verify.py"):
            code=(D/f).read_text()
            if f==filename:
                assert old in code,name
                code=code.replace(old,new,1)
                compile(code,f,"exec")
            (p/f).write_text(code)
        (p/"inputs").symlink_to(D/"inputs",target_is_directory=True)
        run=subprocess.run([sys.executable,str(p/"verify.py")],capture_output=True,text=True,env={**os.environ,"PYTHONDONTWRITEBYTECODE":"1"})
        if run.returncode==0:raise AssertionError("surviving mutant: "+name)
        if not any(t in run.stderr for t in ("AssertionError","ValueError","ZeroDivisionError")):raise AssertionError((name,"unexpected failure",run.stderr))
        print("PASS killed",name,flush=True)
print("PASS",len(mutants),"compiled semantic mutants")
