"""Finite conditional stress bank and contract extension. No empirical inputs.
Quarter-token transfers; exact path identity and integer ledger. Double probabilities.
"""
import csv,math
from collections import defaultdict,Counter
from dataclasses import dataclass,replace
from pathlib import Path
from functools import lru_cache
ROOT=Path(__file__).resolve().parent
Q=4;TOL=1e-10
EFFORTS=("none","placement","retention","both")
CHOICES=EFFORTS+("decline",)
def read(p):
 with Path(p).open(newline="") as f:return list(csv.DictReader(f))
@dataclass(frozen=True)
class World:
 key:str
 # tuples ordered date 1..4 then basic/evidence; raw h/f retain
 kernel:tuple
 screen:float
 retention:float
 labels:tuple
 def hf(self,t,action):
  h,f,_=self.kernel[2*(min(t,4)-1)+(action=="evidence")]
  return h*self.screen,f
 def stay(self):
  return .70*self.retention
def bank():
 d=defaultdict(dict)
 for r in read(ROOT/"evidence/low-kernels.csv"):
  h,f,z,ret=(float(r[k]) for k in ("hire","flag","reject","retain"))
  assert min(h,f,z,ret)>=0 and max(h,f,z,ret)<=1 and abs(h+f+z-1)<1e-12 and ret==.70
  key=int(r["t"]),r["action"];assert key not in d[r["label"]];d[r["label"]][key]=(h,f,ret)
 assert len(d)==1082 and all(len(q)==8 for q in d.values())
 reg=read(ROOT/"evidence/regimes.csv");assert len(reg)==8
 # Training factor does not enter any action in this model. Never collapse
 # source labels for a probability weighting; grouping is computation only.
 groups=defaultdict(list)
 for label,rows in sorted(d.items()):
  kern=tuple(rows[t,a] for t in range(1,5) for a in ("basic","evidence"))
  for r in reg:
   groups[kern,float(r["screen"]),float(r["retention"])].append((label,r["regime"]))
 out=[]
 for i,((kern,s,rt),members) in enumerate(sorted(groups.items()),1):
  out.append(World(f"c{i:04d}",kern,s,rt,tuple(sorted(members))))
 assert sum(len(w.labels) for w in out)==8656 and len({p for w in out for p in w.labels})==8656
 return tuple(out)
WORLDS=bank()
def find(label,regime="r110"):
 return next(w for w in WORLDS if (label,regime) in w.labels)
@dataclass(frozen=True)
class Contract:
 name:str
 deposit:int
 fw:int
 fs:int
 refund:int=0
 rebate:int=0
 release:int=6 # after horizon for H5; any >H means terminal
 def __post_init__(self):
  assert all(type(v) is int and v>=0 for v in (self.deposit,self.fw,self.fs,self.refund,self.rebate))
  assert self.fw+self.fs<=4 and self.refund+self.rebate<=self.deposit
  assert type(self.release) is int and self.release>=1
@dataclass(frozen=True)
class Config:
 H:int=5
 cash:int=32
 reserve:int=4
 bridge:int=4
 p_lift:float=.15
 r_lift:float=.5
 pc:float=.04
 rc:float=.04
 overhead:float=.10
 def __post_init__(self):
  assert self.H in (3,5) and all(type(v) is int and v>=0 for v in (self.cash,self.reserve,self.bridge))
  assert self.bridge in (2,4)
  assert all(math.isfinite(x) and 0<=x<=1 for x in (self.p_lift,self.r_lift))
  assert all(math.isfinite(x) and x>=0 for x in (self.pc,self.rc,self.overhead))
@dataclass(frozen=True)
class Feedback:
 name:str
 q0:float=.25 # probability of adverse evaluation conditional on no hire
 q1:float=.25
 s0:float=1. # probability documented resolution conditional on adverse & no hire
 s1:float=0.
 vu:float=1.
 vr:float=1.
 L:float=0.
 pquality:float=0. # relative reduction in q due to placement effort
 rquality:float=0.
 def __post_init__(self):
  assert all(math.isfinite(z) and 0<=z<=1 for z in (self.q0,self.q1,self.s0,self.s1,self.vu,self.vr,self.pquality,self.rquality))
  assert math.isfinite(self.L) and self.L>=0
@dataclass(frozen=True)
class Node:
 cash:int
 minimum:int
 status:str="U"
 ready:bool=False
 first:int=0
 work:bool=False
 stay:bool=False
 fee_w:int=0
 fee_s:int=0
 rebate:int=0
 gross:int=0
 career:int=0
 D:bool=False
 util:float=0.
 path:tuple=()
def choose(s,t,policy):
 if s.status!="U":return {"E":"work","O":"outside","X":"distress"}[s.status]
 if policy=="ledger":
  a={1:"bridge",2:"build",3:"evidence",4:"bridge",5:"evidence"}[t]
 elif policy=="late_evidence":
  a={1:"bridge",2:"build",3:"bridge",4:"bridge",5:"evidence"}[t]
 elif policy=="basic":a="basic"
 elif policy=="bridge_basic":a="bridge" if t==1 or (t<5 and s.cash<8) else "basic"
 elif policy=="stop":a="stop"
 else:raise AssertionError(policy)
 if s.cash<4:return "default"
 if a=="evidence" and (not s.ready or s.cash<8):return "bridge"
 if a=="build" and s.ready:return "bridge"
 return a
def events(a,cfg):
 if a in ("basic","evidence"):
  cost=4 if a=="basic" else 8;u=-.02 if a=="basic" else -.17
  return (("hire",-cost,u,"E"),("flag",-cost,u-.45,"U"),("reject",-cost,u,"U"))
 return {"work":(("stay",4,1.,"E"),("separate",4,.82,"U")),
 "bridge":(("bridge",cfg.bridge,.12,"U"),),"build":(("ready",-4,-.08,"U"),),
 "stop":(("exit",-4,.08,"O"),),"outside":(("outside",4,.18,"O"),),
 "default":(("distress",0,-.55,"X"),),"distress":(("distress",0,-.22,"X"),)}[a]
def next_node(s,t,a,event,c,cfg):
 label,delta,u,z=event
 cash=s.cash+delta
 assert cash>=0
 fw=c.fw if a=="work" and not s.work else 0
 fs=c.fs if a=="work" and label=="stay" and not s.stay else 0
 net=cash-fw-fs;assert net>=0
 # Both fees may be due in same period, total bounded by that wage.
 low=min(s.minimum,cash,net)
 # Unconditional promised rebate: after action and fee, never erases low.
 release=c.rebate if t==c.release else 0
 return Node(net+release,low,z,s.ready or a=="build",s.first or (t if label=="hire" else 0),
  s.work or a=="work",s.stay or (a=="work" and label=="stay"),
  s.fee_w+fw,s.fee_s+fs,s.rebate+release,s.gross+delta,s.career+(z=="E"),
  s.D or z=="X",s.util+.85**(t-1)*u,s.path+((t,a,label),))
def terminal(s,c,cfg):
 J=int(bool(s.first));E=int(s.status=="E");K=int(s.path[-1][1:]==("work","stay"))
 r=c.refund*(1-J);rebate_rest=c.rebate-s.rebate
 assert rebate_rest>=0 and s.rebate in (0,c.rebate)
 final=s.cash+r+rebate_rest
 assert s.fee_w==c.fw*s.work and s.fee_s==c.fs*s.stay
 assert final==cfg.cash-c.deposit+s.gross-s.fee_w-s.fee_s+r+c.rebate
 term=-.30 if s.status=="X" else .10 if s.status=="O" else 1.15*E+.06*s.ready
 return dict(J=J,E=E,K=K,FRESH=E-K,C=s.career/cfg.H,T=(cfg.H+1-s.first)/cfg.H if J else 0.,
  U_career=s.util+.85**cfg.H*term,D=int(s.D),B=int(s.minimum<cfg.reserve),
  paid_work=int(s.work),ever_stay=int(s.stay),fee_paid=(s.fee_w+s.fee_s)/4,
  refund_paid=r/4,rebate_paid=c.rebate/4,final_cash=final/4,
  mentor_transfer=(c.deposit+s.fee_w+s.fee_s-r-c.rebate)/4)
@lru_cache(maxsize=None)
def tree(c,cfg,policy):
 assert c.deposit<=cfg.cash
 cash=cfg.cash-c.deposit
 nodes=(Node(cash,min(cfg.cash,cash)),)
 for t in range(1,cfg.H+1):
  nxt=[]
  for s in nodes:
   a=choose(s,t,policy)
   for ev in events(a,cfg):nxt.append(next_node(s,t,a,ev,c,cfg))
  nodes=tuple(nxt)
 assert len({s.path for s in nodes})==len(nodes)
 return tuple((s,terminal(s,c,cfg)) for s in nodes)
def probabilities(w,e,cfg):
 p={}
 for t in range(1,cfg.H+1):
  for a in ("basic","evidence"):
   h,f=w.hf(t,a)
   if e in ("placement","both"):h+=cfg.p_lift*(1-h-f)
   ps=(h,f,1-h-f)
   assert min(ps)>=-1e-15 and abs(sum(ps)-1)<1e-12
   for label,x in zip(("hire","flag","reject"),ps):p[t,a,label]=max(0.,x)
  r=w.stay()
  if e in ("retention","both"):r+=cfg.r_lift*(1-r)
  p[t,"work","stay"]=r;p[t,"work","separate"]=1-r
 return p
def evaluate(w,e,c,cfg,policy="ledger"):
 assert e in EFFORTS
 p=probabilities(w,e,cfg);out=defaultdict(float);mass=0.
 for s,a in tree(c,cfg,policy):
  q=math.prod(p.get(step,1.) for step in s.path);mass+=q
  for k,v in a.items():out[k]+=q*v
 assert abs(mass-1)<1e-12 and abs(out["E"]-out["K"]-out["FRESH"])<1e-12
 return dict(out)
@lru_cache(maxsize=None)
def analytic(w,e,p_lift,r_lift):
 # H5 ledger only, sufficient cash for all original planned actions.
 def hire(t):
  h,f=w.hf(t,"evidence")
  return h+p_lift*(1-h-f) if e in ("placement","both") else h
 h,y=hire(3),hire(5)
 r=w.stay()
 if e in ("retention","both"):r+=r_lift*(1-r)
 return dict(J=h+(1-h)*y,E=h*r*r+(1-h*r)*y,K=h*r*r,FRESH=(1-h*r)*y,
  paid_work=h,ever_stay=h*r)
def feedback_visible(a,e,fb):
 factor=(1-fb.pquality if e in ("placement","both") else 1)*(1-fb.rquality if e in ("retention","both") else 1)
 v0=fb.q0*factor*((1-fb.s0)*fb.vu+fb.s0*fb.vr)
 v1=fb.q1*factor*((1-fb.s1)*fb.vu+fb.s1*fb.vr)
 return (1-a["J"])*v0+a["J"]*v1
def profit(a,e,c,cfg,fb):
 transfer=(c.deposit-c.rebate-c.refund*(1-a["J"])+c.fw*a["paid_work"]+c.fs*a["ever_stay"])/4
 cost=cfg.overhead+(cfg.pc if e in ("placement","both") else 0)+(cfg.rc if e in ("retention","both") else 0)
 vis=feedback_visible(a,e,fb)
 return transfer-cost-fb.L*vis
def br(pay):
 top=max(pay.values())
 return tuple(e for e in CHOICES if pay[e]>=top-TOL)
def highcash(w,c,cfg,fb):
 assert cfg.H==5 and cfg.cash-c.deposit>=16 and cfg.bridge==4 and c.release>5
 metrics={e:analytic(w,e,cfg.p_lift,cfg.r_lift) for e in EFFORTS}
 pay={e:profit(a,e,c,cfg,fb) for e,a in metrics.items()};pay["decline"]=0.
 return metrics,pay,br(pay)
def scenario_summary(rows):
 # Exact extremes on the enumerated effective classes, valid for arbitrary
 # probability distributions on *these* labels. No estimate of frequencies.
 common=set(CHOICES);counts=Counter();label_counts=Counter()
 for w,metrics,pay,b in rows:
  common.intersection_update(b);counts["|".join(b)]+=1;label_counts["|".join(b)]+=len(w.labels)
 pair=[pay["placement"]-pay["none"] for w,metrics,pay,b in rows]
 def endpoint(key):
  w,met,pay,b=min(rows,key=lambda x:key(x))
  return w.key
 one=[e for e in CHOICES if counts[e]==len(rows)]
 return dict(classes=len(rows),labels=sum(len(w.labels) for w,_,_,_ in rows),
  uniform_unique=one[0] if one else "NONE",common_weak="|".join(e for e in CHOICES if e in common),
  vertex_choices=";".join(f"{k}:{n}" for k,n in sorted(counts.items())),
  vertex_label_counts=";".join(f"{k}:{n}" for k,n in sorted(label_counts.items())),
  min_placement_minus_none=min(pair),max_placement_minus_none=max(pair),
  min_witness=endpoint(lambda x:x[2]["placement"]-x[2]["none"]),
  max_witness=endpoint(lambda x:x[2]["none"]-x[2]["placement"]))
PUB_CASES=(
 ("neutral",{},dict(vr=1.,L=4.)),
 ("linked",{},dict(vr=.25,L=4.)),
 ("linked_L3",{},dict(vr=.25,L=3.)),
 ("partial_resolution",{},dict(vr=.25,L=4.,s0=.5)),
 ("resolution_independent",{},dict(vr=.25,L=4.,s0=.5,s1=.5)),
 ("quality_retention",{},dict(vr=.25,L=4.,rquality=.5)),
 ("quality_both",{},dict(vr=.25,L=4.,pquality=.5,rquality=.5)),
 ("outcome_correlated_evaluation",{},dict(vr=.25,L=4.,q0=.45,q1=.1)),
 ("reversed_resolution",{},dict(vr=.25,L=4.,s0=.25,s1=.75)),
 ("low_effort_effect",dict(p_lift=.02,r_lift=.15),dict(vr=.25,L=4.)),
 ("high_effort_cost",dict(pc=.12,rc=.08),dict(vr=.25,L=4.)),
)
