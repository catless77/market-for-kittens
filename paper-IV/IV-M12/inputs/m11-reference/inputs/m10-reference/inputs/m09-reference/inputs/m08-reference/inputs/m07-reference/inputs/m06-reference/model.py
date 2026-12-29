"""IV-M06: exact payoff moments for a frozen IV-M05 credited/reviewed kernel.
The new layer changes transfers, not physical transitions or cash tokens."""
from dataclasses import dataclass,replace
from fractions import Fraction as Q
from collections import defaultdict
from pathlib import Path
import importlib.util,sys,csv
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location("frozen_iv_m05",HERE/"inputs/m05-reference/model.py")
x=importlib.util.module_from_spec(spec);sys.modules[spec.name]=x;spec.loader.exec_module(x)
v,m,b=x.v,x.m,x.b
ZERO,ONE=Q(0),Q(1)
W,I,P,S,M,C=x.load()
ROLES=v.ACTIONS
CONTEXTS=tuple((w,3,i) for w in W for i in ("private_free","shared_record"))+tuple((w,5,"private_free") for w in W)+(("constructed_A",5,"shared_record"),)
POOL=S["relative"].pool
def world(ctx):
    w,H,i=ctx
    return x.World(v.World(W[w].inst(I[i]),P[w],S["relative"]),M,C,"credited_reviewed")
def add(a,c):return tuple(z+q for z,q in zip(a,c))
def mul(a,q):return tuple(z*q for z in a)

class MomentEngine(x.Engine):
    def joint_moments(self,state,t):
        a,b,signal=state;w=self.w
        c,escalated=x.choose(w.contracts[w.contract],w.contracts,x.Public(signal))
        aa,ra,ya,sa=self.base(a,t,0);ab,rb,yb,sb=self.base(b,t,1)
        active=w.base.enabled and a.base.core.status=="E" and b.base.core.status=="E"
        ma=v.interaction_menu(a.observed(),b.base.core.status=="E",w.base,aa)
        mb=v.interaction_menu(b.observed(),a.base.core.status=="E",w.base,ab)
        xa=self.xpol[0](ma);xb=self.xpol[1](mb)
        ls=x.slots(w,c,ya,yb,sa,sb,xa,xb,active)
        if active:
            raw=v.bonuses(ls[0].score,ls[1].score,replace(w.base.scheme,pool=ONE,relative_weight=ONE))
            credited=tuple(s.bonus/POOL for s in ls)
            moment=(ONE,*raw,*credited,ls[0].score+ls[1].score)
            if sum(raw)!=ONE or sum(credited)!=ONE or moment[-1]<0:raise ValueError("observable payout conservation")
        else:moment=(ZERO,)*6
        return self.local(a,t,ra,ls[0],c,escalated),self.local(b,t,rb,ls[1],c,escalated),moment

@dataclass(frozen=True)
class Moment:
    base:tuple # full IV-M05 inherited outcome
    exposure:Q
    raw_a:Q
    raw_b:Q
    credit_a:Q
    credit_b:Q
    team_output:Q
    def __post_init__(self):
        if self.raw_a+self.raw_b!=self.exposure or self.credit_a+self.credit_b!=self.exposure or min(self.exposure,self.raw_a,self.raw_b,self.credit_a,self.credit_b,self.team_output)<0:
            raise ValueError("expected payout conservation")
        if self.base[0]["bonus"]!=POOL*self.credit_a or self.base[1]["bonus"]!=POOL*self.credit_b:
            raise ValueError("credited predecessor bonus")
    def swap(self):return Moment((self.base[1],self.base[0],self.base[2]),self.exposure,self.raw_b,self.raw_a,self.credit_b,self.credit_a,self.team_output)

def evaluate_moments(w,H,rules=("neutral","neutral")):
    if w.contract!="credited_reviewed" or not w.enabled or w.base.scheme.pool!=POOL:raise ValueError("moment domain")
    eng=MomentEngine(w,("single","single"),rules)
    p=x.Person(m.State(b.mint(w.base.base.fixed.cash)));states={(p,p,False):ONE}
    led=[[v.BZ,v.Z,x.Z],[v.BZ,v.Z,x.Z]];moms=(ZERO,)*6
    for t in range(1,H+1):
        nxt=defaultdict(Q);rs=[[defaultdict(Q) for j in range(3)] for i in range(2)];ms=defaultdict(Q)
        for st,mass in states.items():
            left,right,u=eng.joint_moments(st,t);ms[u]+=mass
            for i,local in enumerate((left,right)):
                for j,q in enumerate(local[1:4]):rs[i][j][q]+=mass
            for (a,fa),pa in left[0]:
                ma=mass*pa
                for (c,fc),pc in right[0]:nxt[a,c,fa or fc]+=ma*pc
        if sum(nxt.values(),ZERO)!=ONE:raise ValueError("joint probability")
        for i in (0,1):
            for j,discount in enumerate((m.time_scale,v.scale_time,x.time)):
                for r,p in rs[i][j].items():led[i][j]=add(led[i][j],mul(discount(r,t),p))
        for u,p in ms.items():moms=add(moms,mul(u,p*v.BETA**(t-1)))
        states=nxt;eng.clear()
    marg=[defaultdict(Q),defaultdict(Q)];both=either=ZERO
    for (a,c,signal),p in states.items():
        marg[0][a]+=p;marg[1][c]+=p
        ea=a.base.core.status=="E";ec=c.base.core.status=="E"
        both+=p*int(ea and ec);either+=p*int(ea or ec)
    ret=[]
    for i in (0,1):
        o={k:ZERO for k in x.IND}
        for s,p in marg[i].items():
            for k,q in x.terminal(s,w,H).items():
                if q:o[k]+=p*q
        for keys,r in zip((m.FLOW,v.EXTRA,x.EXT),led[i]):
            for k,q in zip(keys,r):o[k]+=q
        ret.append(x.augment(o))
    return Moment((*ret,x.summarize(*ret,both,either,w)),*moms)

@dataclass(frozen=True)
class Aff:
    a:Q=ZERO
    b:Q=ZERO
    def at(self,p):return self.a+self.b*p
    def __add__(self,z):return Aff(self.a+z.a,self.b+z.b)
    def __sub__(self,z):return Aff(self.a-z.a,self.b-z.b)
    def __neg__(self):return Aff(-self.a,-self.b)
    def scale(self,k):return Aff(self.a*k,self.b*k)

@dataclass(frozen=True)
class GameProfile:
    a:Aff
    b:Aff
    firm:Aff
    joint:Aff
    harm:bool
    productive:bool
    false:Q
    cooperative:bool

def profile(moment,accuracy,cost_scale,team):
    if not ZERO<=accuracy<=ONE or cost_scale<0 or team<0:raise ValueError("invalid institution")
    a,b,p=moment.base
    raw_a=(1-accuracy)*moment.raw_a+accuracy*moment.credit_a
    raw_b=(1-accuracy)*moment.raw_b+accuracy*moment.credit_b
    team_total=team*moment.team_output
    ua=Aff(a["net_U"]-a["bonus"]+team_total/2,raw_a)
    ub=Aff(b["net_U"]-b["bonus"]+team_total/2,raw_b)
    f=Aff(p["net_primary_firm"]+p["bonus_pool_paid"]-(cost_scale-1)*(p["monitor_cost"]+p["review_cost"])-team_total,-moment.exposure)
    joint=ua+ub+f+Aff(p["secondary_firms"]+p["providers"])
    if joint.b or joint.a!=p["net_joint"]-(cost_scale-1)*(p["monitor_cost"]+p["review_cost"]):raise ValueError("transfer creates surplus")
    return GameProfile(ua,ub,f,joint,bool(a["harm_slots"]+b["harm_slots"]),
        bool(a["improve_slots"]+a["cooperate_slots"]+b["improve_slots"]+b["cooperate_slots"]),
        p["expected_false_victims"],bool(a["cooperate_slots"] and b["cooperate_slots"] and not(a["improve_slots"]+b["improve_slots"])))

def fallback(ctx):
    w=world(ctx)
    a,c,p=x.evaluate(replace(w,enabled=False,base=replace(w.base,enabled=False)),ctx[1])
    if a["net_U"]!=c["net_U"]:raise ValueError("symmetric outside option")
    return a["net_U"],p["net_primary_firm"],p["net_joint"]

def fmt(x0):return x.fmt(x0)
def write(path,cols,rows):x.write(path,cols,rows)
