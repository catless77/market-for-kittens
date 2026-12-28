#!/usr/bin/env python3
"""Independent audit of M05 scope, old model correspondence, analytic formula,
cash paths, fee/rebate conservation and all reported sensitivity aggregates."""
import csv,math,sys,importlib.util
from collections import defaultdict,Counter
from itertools import product
from pathlib import Path
import stress as s
import run
ROOT=Path(__file__).resolve().parent
def close(a,b,tol=1e-10):assert abs(a-b)<=tol,(a,b)
def check(test,*m):assert test,m
def rows(name):return s.read(ROOT/"generated"/name)
# Independent source-to-class grouping oracle. Exact numeric tuple equality;
# no tolerance clustering, no unobserved classes or training-state weighting.
raw=defaultdict(list)
for r in s.read(ROOT/"evidence/low-kernels.csv"):
 raw[r["label"]].append((int(r["t"]),r["action"],float(r["hire"]),float(r["flag"]),float(r["retain"])))
rg={r["regime"]:(float(r["screen"]),float(r["retention"]),float(r["training"])) for r in s.read(ROOT/"evidence/regimes.csv")}
check(len(raw)==1082 and len(rg)==8 and sum(len(v) for v in raw.values())==8656)
keys={}
for l,v in raw.items():
 for r,(h,rt,tr) in rg.items():keys[l,r]=(tuple(sorted(v)),h,rt)
mapping=rows("world-class-map.csv")
by_pair={(r["label"],r["regime"]):r["effective_class"] for r in mapping}
check(len(mapping)==len(by_pair)==8656 and set(by_pair)==set(keys))
class_to_key={};key_to_class={}
for pair,k in keys.items():
 c=by_pair[pair]
 check(class_to_key.setdefault(c,k)==k and key_to_class.setdefault(k,c)==c)
check(len(class_to_key)==len(key_to_class)==len(s.WORLDS)==800)
for w in s.WORLDS:
 check(w.key in class_to_key and set(w.labels)=={p for p,c in by_pair.items() if c==w.key})
 for l,r in w.labels:
  k=keys[l,r]
  check(k[0]==tuple((t,a,*w.kernel[2*(t-1)+j]) for t in range(1,5) for j,a in enumerate(("basic","evidence"))))
  check((w.screen,w.retention)==k[1:])
# Original M04 executable correspondence. Source extraction pins its model
# and kernel evidence. Compare all metrics including new mapping of fee trigger.
spec=importlib.util.spec_from_file_location("m04model",ROOT/"evidence/m04/model.py")
old=importlib.util.module_from_spec(spec);sys.modules[spec.name]=old;spec.loader.exec_module(old)
count_old=0
for H,w,l in ((3,"A","closure_named:A"),(5,"X","frozen:late_deep:p01:w012"),(5,"Y","closure_named:Y")):
 world=s.find(l)
 for policy,e,cash,d,fee,r,trigger in product(old.POLICIES,s.EFFORTS,(12,20),(0,4),(0,4),(0,4),("first_work","first_stay")):
  if r>d:continue
  # One fee kind, no unconditional rebate; all M04 scenarios use r110.
  oc=old.Contract("old",d,fee,r,trigger);cfg=old.Scenario(H,cash=cash,reserve=4)
  nc=s.Contract("new",d,fee if trigger=="first_work" else 0,fee if trigger=="first_stay" else 0,r)
  ncfg=s.Config(H=H,cash=cash,reserve=4)
  x=old.evaluate(w,policy,e,oc,cfg);y=s.evaluate(world,e,nc,ncfg,policy)
  for k,v in x.items():
   z=y["paid_work" if trigger=="first_work" else "ever_stay"] if k=="paid_trigger" else y[k]
   close(v,z)
  close(y["rebate_paid"],0.)
  count_old+=1
# Target semantic seams and exact prior M04 equal-weight publication breakpoint.
X=s.find("frozen:late_deep:p01:w012");Y=s.find("closure_named:Y")
cfg=s.Config();c=s.Contract("publication",12,2,0,2)
for loss in (0,3,4,8):
 for vr in (1.,.25):
  fb=s.Feedback("matched",vr=vr,L=loss)
  pay={e:sum(s.highcash(w,c,cfg,fb)[1][e] for w in (X,Y))/2 for e in s.EFFORTS}
  row=[r for r in s.read(ROOT/"evidence/m04/generated/publication-sensitivity.csv") if float(r["reputation_loss"])==loss and float(r["resolved_visibility"])==vr][0]
  for e,v in pay.items():close(v,float(row["profit_"+e]))
  pay["decline"]=0.;check("|".join(s.br(pay))==row["best_responses"])
bp=s.read(ROOT/"evidence/m04/generated/publication-breakpoint.csv")[0]
fb=s.Feedback("tie",vr=.25,L=float(bp["reputation_loss_tie"]))
pay={e:sum(s.highcash(w,c,cfg,fb)[1][e] for w in (X,Y))/2 for e in s.CHOICES}
check(s.br(pay)==("none","placement"))
for name,cc,ff in s.PUB_CASES:
 if name in ("neutral","linked","quality_both","quality_retention","outcome_correlated_evaluation"):
  expected={"neutral":"placement","linked":"none","quality_both":"both","quality_retention":"both","outcome_correlated_evaluation":"placement"}[name]
  check(s.highcash(X,c,s.Config(**cc),s.Feedback(name,**ff))[2]==(expected,),name)
test_fb=s.Feedback("asymmetric",q0=.4,q1=.1,s0=.8,s1=.2,vu=.9,vr=.3,pquality=.5,rquality=.4)
close(s.feedback_visible({"J":.3},"both",test_fb),.7*.4*.5*.6*(.2*.9+.8*.3)+.3*.1*.5*.6*(.8*.9+.2*.3))
mix=s.scenario_summary([(w,*s.highcash(w,c,s.Config(),s.Feedback("L3",vr=.25,L=3.))) for w in s.WORLDS])
check(mix["uniform_unique"]=="NONE" and mix["vertex_choices"]=="none:28;placement:772")
print(f"PASS {count_old} M04 executable matched cases, full source-label/class conservation and M04 publication breakpoint")

# Independent cash-prefix oracle: reconstruct state from text history, use a
# separate action legality and transaction interpreter. The structural tree
# contains zero-probability branches too; evaluation retains mass exactly.
def interpret(pref,c,cfg):
 cash=cfg.cash-c.deposit;low=cash;state="U";ready=False;first=0
 work=False;stay=False;fw=0;fs=0;rebate=0;gross=0;career=0;D=False;u=0.
 for t,a,b in pref:
  delta=0;reward=0.
  if a in ("basic","evidence"):
   check(state=="U" and cash>=(4 if a=="basic" else 8) and (a!="evidence" or ready))
   check(b in ("hire","flag","reject"))
   delta=-4 if a=="basic" else -8;reward=-.02 if a=="basic" else -.17
   if b=="flag":reward-=.45
   if b=="hire":state="E";first=first or t
  elif a=="work":
   check(state=="E" and b in ("stay","separate"))
   delta=4;reward=1. if b=="stay" else .82;state="E" if b=="stay" else "U"
  elif a=="bridge":check(state=="U" and cash>=4 and b=="bridge");delta=cfg.bridge;reward=.12
  elif a=="build":check(state=="U" and cash>=4 and not ready and b=="ready");delta=-4;reward=-.08;ready=True
  elif a=="stop":check(state=="U" and cash>=4 and b=="exit");delta=-4;reward=.08;state="O"
  elif a=="outside":check(state=="O" and b=="outside");delta=4;reward=.18
  elif a=="default":check(state=="U" and cash<4 and b=="distress");reward=-.55;state="X";D=True
  elif a=="distress":check(state=="X" and b=="distress");reward=-.22
  else:raise AssertionError(a)
  cash+=delta;gross+=delta;check(cash>=0)
  if a=="work":
   if not work:fw+=c.fw;cash-=c.fw
   if b=="stay" and not stay:fs+=c.fs;cash-=c.fs
   work=True;stay=stay or b=="stay"
  check(cash>=0)
  low=min(low,cash)
  if t==c.release:cash+=c.rebate;rebate+=c.rebate
  career+=state=="E";u+=.85**(t-1)*reward
 return cash,low,state,ready,first,work,stay,fw,fs,rebate,gross,career,D,u
def reference_tree(c,cfg,policy="ledger"):
 out={}
 def dfs(pref):
  cash,low,z,ready,first,worked,stayed,fw,fs,rb,gross,career,D,u=interpret(pref,c,cfg)
  t=len(pref)+1
  if t>cfg.H:
   J=int(bool(first));E=int(z=="E");K=int(pref[-1][1:]==("work","stay"))
   refund=c.refund if not J else 0;final=cash+refund+c.rebate-rb
   check(final==cfg.cash-c.deposit+gross-fw-fs+c.rebate+refund)
   term=-.30 if z=="X" else .10 if z=="O" else 1.15*E+.06*ready
   out[pref]=dict(J=J,E=E,K=K,FRESH=E-K,C=career/cfg.H,T=(cfg.H+1-first)/cfg.H if J else 0.,
    U_career=u+.85**cfg.H*term,D=int(D),B=int(low<cfg.reserve),
    paid_work=int(worked),ever_stay=int(stayed),fee_paid=(fw+fs)/4,refund_paid=refund/4,
    rebate_paid=c.rebate/4,final_cash=final/4,mentor_transfer=(c.deposit+fw+fs-refund-c.rebate)/4)
   return
  if z!="U":a={"X":"distress","O":"outside","E":"work"}[z]
  elif cash<4:a="default"
  else:
   if policy=="ledger":a=("bridge","build","evidence","bridge","evidence")[t-1]
   elif policy=="late_evidence":a=("bridge","build","bridge","bridge","evidence")[t-1]
   elif policy=="basic":a="basic"
   elif policy=="bridge_basic":a="bridge" if t==1 or (t<5 and cash<8) else "basic"
   elif policy=="stop":a="stop"
   else:raise AssertionError(policy)
   if a=="evidence" and (cash<8 or not ready):a="bridge"
   if a=="build" and ready:a="bridge"
  ls={"basic":("hire","flag","reject"),"evidence":("hire","flag","reject"),"work":("stay","separate"),
    "default":("distress",),"distress":("distress",),"bridge":("bridge",),"build":("ready",),
    "stop":("exit",),"outside":("outside",)}[a]
  for label in ls:dfs(pref+((t,a,label),))
 dfs(())
 actual={n.path:a for n,a in s.tree(c,cfg,policy)}
 check(actual.keys()==out.keys(),"structural path set")
 for path,a in out.items():
  for k,v in a.items():close(v,actual[path][k])
 return out
def ref_probs(w,e,cfg):
 p={}
 for t,a in product(range(1,cfg.H+1),("basic","evidence")):
  h,f,_=w.kernel[2*(min(t,4)-1)+(a=="evidence")];h*=w.screen
  if e in ("placement","both"):h=(1-cfg.p_lift)*h+cfg.p_lift*(1-f)
  p[t,a,"hire"]=h;p[t,a,"flag"]=f;p[t,a,"reject"]=1-h-f
 for t in range(1,cfg.H+1):
  r=.70*w.retention
  if e in ("retention","both"):r=1-(1-r)*(1-cfg.r_lift)
  p[t,"work","stay"]=r;p[t,"work","separate"]=1-r
 return p
def ref_eval(w,e,cfg,tree):
 p=ref_probs(w,e,cfg);out=defaultdict(float);mass=0.
 for path,v in tree.items():
  q=math.prod(p.get(step,1.) for step in path);mass+=q
  for k,x in v.items():out[k]+=q*x
 close(mass,1.)
 return dict(out)
# Focused new timing checks before the large independent replay.
for cfg,early,late in [(s.Config(cash=12),s.Contract("test",6,4,0,0,2,2),s.Contract("test",6,4,0,0,2,6)),
   (s.Config(cash=12),s.Contract("test",4,2,2,0,4,2),s.Contract("test",4,2,2,0,4,6))]:
 for cc in (early,late):reference_tree(cc,cfg)
# All effective classes: analytical high-cash formula against independently
# enumerated full structural paths for both used effort-effect settings.
analytic_count=0
for pl,rl in ((.15,.5),(.02,.15)):
 cfg=s.Config(p_lift=pl,r_lift=rl)
 t=reference_tree(c,cfg)
 for w,e in product(s.WORLDS,s.EFFORTS):
  a=ref_eval(w,e,cfg,t)
  for k,v in s.analytic(w,e,pl,rl).items():close(v,a[k])
  for k,v in s.evaluate(w,e,c,cfg).items():close(v,a[k])
  analytic_count+=1
# Split-to-same-structural-path correspondence in high-cash domain.
cfg=s.Config()
base={n.path for n,_ in s.tree(c,cfg,"ledger")}
for fw in range(5):
 c2=s.Contract("split",4,fw,4-fw)
 t=reference_tree(c2,cfg);check(set(t)==base)
 for w,e in product((X,Y),s.EFFORTS):
  a=ref_eval(w,e,cfg,t)
  close(a["fee_paid"],fw/4*a["paid_work"]+(4-fw)/4*a["ever_stay"])
  for k,v in s.analytic(w,e,.15,.5).items():close(v,a[k])
print(f"PASS {analytic_count} independent full-path comparisons for analytical high-cash outcomes and all split-payment structural paths")
# Independent payoff evaluation and best response against all efforts and
# decline. Aggregate classifications correctly treat source counts as labels.
def analytic_ref(w,e,cfg):
 p=ref_probs(w,e,cfg);h=p[3,"evidence","hire"];y=p[5,"evidence","hire"];r=p[4,"work","stay"]
 return dict(J=h+(1-h)*y,E=h*r*r+(1-h*r)*y,K=h*r*r,FRESH=(1-h*r)*y,paid_work=h,ever_stay=h*r)
def pay_ref(a,e,c,cfg,fb):
 # Separate conditional joint masses: no hire/hire, adverse, resolved.
 q=1.
 if e in ("placement","both"):q*=1-fb.pquality
 if e in ("retention","both"):q*=1-fb.rquality
 vis=0.
 for mass,adv,resolve in ((1-a["J"],fb.q0,fb.s0),(a["J"],fb.q1,fb.s1)):
  vis+=mass*(adv*q*resolve*fb.vr+adv*q*(1-resolve)*fb.vu)
 transfer=c.deposit/4-c.rebate/4-c.refund/4*(1-a["J"])+c.fw/4*a["paid_work"]+c.fs/4*a["ever_stay"]
 cost=cfg.overhead+(cfg.pc if e in ("placement","both") else 0)+(cfg.rc if e in ("retention","both") else 0)
 return transfer-cost-fb.L*vis,vis
def payoff_rows(c,cfg,fb):
 out=[]
 for w in s.WORLDS:
  metrics={e:analytic_ref(w,e,cfg) for e in s.EFFORTS}
  pay={e:pay_ref(a,e,c,cfg,fb)[0] for e,a in metrics.items()};pay["decline"]=0.
  b=tuple(e for e in s.CHOICES if max(pay.values())-pay[e]<=s.TOL)
  ma,mp,mb=s.highcash(w,c,cfg,fb);check(b==mb)
  for e in s.CHOICES:close(pay[e],mp[e])
  out.append((w,metrics,pay,b))
 return out
def verify_summary(row,rr):
 produced=s.scenario_summary(rr)
 for k,v in produced.items():
  if isinstance(v,(float,int)):close(float(row[k]),v)
  else:check(row[k]==v)
 brs=Counter("|".join(b) for _,_,_,b in rr);labs=Counter()
 for w,_,_,b in rr:labs["|".join(b)]+=len(w.labels)
 common=[e for e in s.CHOICES if all(e in b for _,_,_,b in rr)]
 strict=[e for e in s.CHOICES if all(b==(e,) for _,_,_,b in rr)]
 check(row["uniform_unique"]==(strict[0] if strict else "NONE"))
 check(row["common_weak"]=="|".join(common))
 check(row["vertex_choices"]==";".join(f"{k}:{n}" for k,n in sorted(brs.items())))
 check(row["vertex_label_counts"]==";".join(f"{k}:{n}" for k,n in sorted(labs.items())))
 check(int(row["classes"])==len(rr) and int(row["labels"])==sum(len(w.labels) for w,_,_,_ in rr))
 dif={w.key:p["placement"]-p["none"] for w,_,p,_ in rr}
 close(float(row["min_placement_minus_none"]),min(dif.values()));close(float(row["max_placement_minus_none"]),max(dif.values()))
 close(dif[row["min_witness"]],min(dif.values()));close(dif[row["max_witness"]],max(dif.values()))
ps={r["scenario"]:r for r in rows("publication-summary.csv")}
pw={(r["scenario"],r["effective_class"]):r for r in rows("publication-worlds.csv")}
breaks={r["effective_class"]:r for r in rows("publication-breakpoints.csv")}
pub_n=0
for name,cc,ff in s.PUB_CASES:
 cfg=s.Config(**cc);fb=s.Feedback(name,**ff)
 rr=payoff_rows(c,cfg,fb)
 verify_summary(ps[name],rr)
 for w,a,p,b in rr:
  row=pw[name,w.key];check(row["best_response"]=="|".join(b) and int(row["labels"])==len(w.labels))
  for e in s.CHOICES:close(float(row["profit_"+e]),p[e])
  for e in s.EFFORTS:
   close(float(row["J_"+e]),a[e]["J"]);close(float(row["E_"+e]),a[e]["E"])
  if name=="linked":
   z=breaks[w.key];dj=a["placement"]["J"]-a["none"]["J"];dp=a["placement"]["paid_work"]-a["none"]["paid_work"]
   dv=pay_ref(a["placement"],"placement",c,cfg,fb)[1]-pay_ref(a["none"],"none",c,cfg,fb)[1]
   check(dv>0);close(float(z["delta_J"]),dj);close(float(z["delta_trigger"]),dp);close(float(z["delta_visible"]),dv)
   tie=(.5*dp+.5*dj-.04)/dv;close(float(z["reputation_loss_tie"]),tie)
   fb0=s.replace(fb,L=tie)
   close(pay_ref(a["placement"],"placement",c,cfg,fb0)[0],pay_ref(a["none"],"none",c,cfg,fb0)[0])
  pub_n+=1
check(len(pw)==pub_n==8800 and len(breaks)==800)
# Fee splits and analytic retention thresholds. For fixed placement choice,
# J and first-work probability unaffected by retention; no quality feedback.
fee={(float(r["fee_first_work"]),float(r["placement_cost"]),float(r["retention_cost"])):r for r in rows("split-fee-summary.csv")}
for c2,cfg,fb in run.fee_cases():
 rr=payoff_rows(c2,cfg,fb);verify_summary(fee[c2.fw/4,cfg.pc,cfg.rc],rr)
 for w,a,p,b in rr:
  for e,er in (("none","retention"),("placement","both")):
   close(a[e]["J"],a[er]["J"]);close(a[e]["paid_work"],a[er]["paid_work"])
   close(p[er]-p[e],c2.fs/4*(a[er]["ever_stay"]-a[e]["ever_stay"])-cfg.rc)
check(len(fee)==60)
rt={(r["effective_class"],int(r["placement_effort"])):r for r in rows("retention-fee-breakpoints.csv")}
cfg=s.Config()
for w in s.WORLDS:
 for e,er in (("none","retention"),("placement","both")):
  a=analytic_ref(w,e,cfg);b=analytic_ref(w,er,cfg);ds=b["ever_stay"]-a["ever_stay"]
  z=rt[w.key,int(e=="placement")];close(float(z["delta_stay"]),ds);close(float(z["first_stay_fee_tie"]),.04/ds)
# Uniform best response is a linear-expectation sufficient and necessary
# condition for provider selection unique for every prior; vertex union is
# NOT an exhaustive possible-BR set (an interior mixture may favor another).
check(s.br(dict(none=2.,placement=-1.,retention=.75,both=-2.,decline=0.))==("none",))
check(s.br(dict(none=-1.,placement=2.,retention=.75,both=-2.,decline=0.))==("placement",))
check(s.br(dict(none=.5,placement=.5,retention=.75,both=-2.,decline=0.))==("retention",))
print(f"PASS {pub_n} publication world/assumption intersections and {len(fee)*len(s.WORLDS)} split-fee world/settings, all breakpoints, all effort/decline comparisons and prior-scope guards")

# All 36 matched release-time cases, independent structural tree and
# probability replay on every effective class. Same path implies same
# final cash, no greater prefix reserve breach for early rebate.
def lk(r):return tuple(float(r[k]) for k in ("initial_cash","deposit","rebate","fee_work","fee_stay"))
ls={lk(r):r for r in rows("rebate-timing-summary.csv")}
ww={(lk(r),r["metric"],r["endpoint"]):r for r in rows("rebate-timing-witnesses.csv")}
count=0;path_checks=0
for cfg,early,late in run.liquidity_cases():
 key=(cfg.cash/4,early.deposit/4,early.rebate/4,early.fw/4,early.fs/4);z=ls[key]
 t1=reference_tree(early,cfg);t0=reference_tree(late,cfg)
 same=set(t1)==set(t0);check(int(z["same_structural_paths"])==int(same))
 if same:
  for path,a in t1.items():
   b=t0[path];close(a["final_cash"],b["final_cash"]);check(a["B"]<=b["B"])
   for k in ("J","E","D","paid_work","ever_stay"):close(a[k],b[k])
   path_checks+=1
 by={}
 for w in s.WORLDS:
  a=ref_eval(w,"placement",cfg,t1);b=ref_eval(w,"placement",cfg,t0)
  for k,v in s.evaluate(w,"placement",early,cfg).items():close(v,a[k])
  for k,v in s.evaluate(w,"placement",late,cfg).items():close(v,b[k])
  by[w.key]=(a,b);count+=2
 for k in ("J","E","D","B","final_cash"):
  diff={w:a[k]-b[k] for w,(a,b) in by.items()}
  close(float(z["min_delta_"+k]),min(diff.values()));close(float(z["max_delta_"+k]),max(diff.values()))
  check(int(z["positive_classes_"+k])==sum(v>s.TOL for v in diff.values()))
  check(int(z["negative_classes_"+k])==sum(v< -s.TOL for v in diff.values()))
  for ep,bound in (("min",min(diff.values())),("max",max(diff.values()))):
   q=ww[key,k,ep];w=q["effective_class"];a,b=by[w];close(float(q["early"]),a[k]);close(float(q["late"]),b[k]);close(float(q["delta"]),bound);close(diff[w],bound)
check(len(ls)==36 and len(ww)==360)
# Two adversarial counterexamples; do not confuse financial release with
# reduced reserve risk once a cash-dependent rule changes.
for key,sign in (((3.,1.,1.,1.,0.),-1),((3.,1.5,.5,1.,0.),1)):
 z=ls[key]
 if sign<0:check(float(z["max_delta_B"])<0)
 else:check(float(z["min_delta_B"])>.999999999)
check(all(r["admitted_empirical_tables"]=="0" and r["status"]=="EMPIRICAL_IDENTIFICATION_BLOCKED" for r in rows("empirical-status.csv")))
print(f"PASS {count} matched independent rebate-path evaluations; {path_checks} unchanged-history cash monotonicity checks; both signs under changed histories")
print("PASS empirical gate remains empty")
