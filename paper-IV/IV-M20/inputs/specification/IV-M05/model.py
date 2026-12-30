"""IV-M05: announced finite employer contracts, costly imperfect signals and
bounded feedback. Exact arithmetic; no empirical/tactical interpretation."""
from collections import defaultdict
from dataclasses import dataclass,replace
from fractions import Fraction as Q
import csv,importlib.util,json,sys
from pathlib import Path
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location("frozen_iv_m04",HERE/"inputs/m04-reference/model.py")
v=importlib.util.module_from_spec(spec);sys.modules[spec.name]=v;spec.loader.exec_module(v)
m,b=v.m,v.b
ZERO,ONE=Q(0),Q(1)
BETA=v.BETA
MONEY=("monitor_cost","review_cost","credit_cost","process_cost","false_worker_loss","false_firm_cost")
COUNTS=("examined","true_signal","false_signal","true_dismissed","false_dismissed","true_upheld","false_upheld","escalated")
EXT=MONEY+COUNTS
Z=(ZERO,)*len(EXT)
IX={k:i for i,k in enumerate(EXT)}
TAIL=("ever_false_upheld","ever_false_shared","active_false_record","any_adverse","any_adverse_shared")
ACT=("net_U","net_firm","net_joint")
IND=v.INDIVIDUAL+EXT+TAIL+ACT
PAIR_ADDED=("net_worker","net_primary_firm","net_joint","monitor_cost","review_cost","credit_cost","process_cost",
            "false_worker_loss","false_firm_cost","true_signal","false_signal","true_dismissed","false_dismissed",
            "true_upheld","false_upheld","expected_false_victims","escalated_slots")
PAIR=v.PAIR+PAIR_ADDED

def e(**kw):
    if set(kw)-set(EXT):raise ValueError("invalid institution ledger")
    return tuple(Q(kw.get(k,0)) for k in EXT)
def add(a,c):return tuple(x+y for x,y in zip(a,c))
def mul(a,q):return tuple(x*q for x in a)
def time(a,t):return tuple(x*BETA**(t-1) if k in MONEY else x for k,x in zip(EXT,a))
def ev(a):return dict(zip(EXT,a))

@dataclass(frozen=True)
class Monitor:
    sensitivity:Q
    false_signal:Q
    confirm_true:Q
    confirm_false:Q
    monitor_cost:Q
    review_cost:Q
    process_cost:Q
    def __post_init__(self):
        if not all(ZERO<=x<=ONE for x in (self.sensitivity,self.false_signal,self.confirm_true,self.confirm_false)) or min(self.monitor_cost,self.review_cost,self.process_cost)<0:
            raise ValueError("invalid monitor")

@dataclass(frozen=True)
class Contract:
    name:str
    relative:Q
    credit:Q
    credit_cost:Q
    monitor:str
    escalate:str=""
    def __post_init__(self):
        if not ZERO<=self.relative<=ONE or not ZERO<=self.credit<=ONE or self.credit_cost<0:
            raise ValueError("invalid contract")
        if self.monitor=="legacy" and (self.credit or self.credit_cost or self.escalate):raise ValueError("legacy contract is frozen")

@dataclass(frozen=True)
class Public:
    prior_signal:bool=False

@dataclass(frozen=True)
class Person:
    base:m.State
    false_date:int=0
    false_shared:int=0
    def __post_init__(self):
        if not 0<=self.false_shared<=self.false_date:raise ValueError("invalid false record")
    def observed(self):
        return replace(self.base,core=replace(self.base.core,last_verified=max(self.base.core.last_verified,self.false_date),
                last_record=max(self.base.core.last_record,self.false_shared)))

@dataclass(frozen=True)
class World:
    base:v.World
    monitors:dict
    contracts:dict
    contract:str
    enabled:bool=True
    def __post_init__(self):
        if self.contract not in self.contracts:raise ValueError("unknown contract")
        for c in self.contracts.values():
            if c.monitor!="legacy" and c.monitor not in self.monitors:raise ValueError("unknown monitor")
            if c.escalate and (c.escalate not in self.contracts or self.contracts[c.escalate].escalate):
                raise ValueError("feedback must point to a fixed tier")
    @property
    def responsive(self):return self.enabled and bool(self.contracts[self.contract].escalate)

def load():
    ws,inst,ps,schemes=v.load()
    d=json.loads((HERE/"inputs/institutions.json").read_text())
    monitors={k:Monitor(**{n:Q(z) for n,z in p.items()}) for k,p in d["monitoring"].items()}
    contracts={k:Contract(k,Q(p["relative"]),Q(p["credit"]),Q(p["credit_cost"]),p["monitor"],p.get("escalate","")) for k,p in d["contracts"].items()}
    return ws,inst,ps,schemes,monitors,contracts

def choose(contract,catalogue,public):
    # This controller sees only the committed schedule and previous raw signal,
    # never actions, skills, true/false labels, or future shocks.
    if not isinstance(public,Public):raise ValueError("employer needs a public observation")
    if contract.escalate and public.prior_signal:return catalogue[contract.escalate],True
    return contract,False

def slots(w,c,ya,yb,sa,sb,xa,xb,active):
    # Inherited physical interaction/production authority.
    a,z=v.slot_pair(w.base,ya,yb,sa,sb,xa,xb,active)
    if not active:return a,z
    # Stylized attribution channel: measured own base contribution plus own
    # improvement and sent cooperation. No destruction credited. Credit is a
    # fixed mixing weight and the channel incurs a real cost, not free output.
    score_a=(1-c.credit)*a.score+c.credit*(a.base_output+a.own_gain+a.cooperation_sent)
    score_b=(1-c.credit)*z.score+c.credit*(z.base_output+z.own_gain+z.cooperation_sent)
    sch=replace(w.base.scheme,relative_weight=c.relative)
    pa,pb=v.bonuses(score_a,score_b,sch)
    return replace(a,bonus=pa),replace(z,bonus=pb)

def overlay_for_access(s):
    # Effective adverse public record changes access; inherited truth accounting
    # is restored after the kernel. Do NOT set inherited last_verified here.
    return replace(s.base,core=replace(s.base.core,last_record=max(s.base.core.last_record,s.false_shared)))

def restore_truth(s,n,t):
    # An inherited shared true finding at t supersedes old true record.
    record=t if n.core.last_record==t else s.base.core.last_record
    return replace(n,core=replace(n.core,last_record=record))

def monitored_rows(w,c,s,t,base_rows,slot,escalated):
    """Return local (label,p,Person,base ledger,M04 ledger,M05 ledger,observed flag).
    A raw signal is distinct from an upheld finding. Existing inherited
    verification preempts new review; monitoring cost is still paid."""
    if not w.enabled or c.monitor=="legacy":
        return tuple((l,p,replace(s,base=n),r,u,Z,False) for l,p,n,r,u in v.external_rows(s.base,t,base_rows,slot,w.base))
    if not slot.active:return tuple((l,p,replace(s,base=n),r,v.Z,Z,False) for l,p,n,r in base_rows)
    mon=w.monitors[c.monitor];q=w.base.params
    true=slot.action=="harm";signal=mon.sensitivity if true else mon.false_signal
    upheld=mon.confirm_true if true else mon.confirm_false
    zz=e(monitor_cost=mon.monitor_cost,credit_cost=c.credit_cost,escalated=int(escalated))
    zexam=add(zz,e(examined=1))
    v0=slot.ledger()
    risk=v.clamp(slot.harm_received*q.retention_sensitivity,ZERO,ONE)
    rows=[]
    def emit(l,p,n,r,u,z,flag):
        if p:rows.append((l,p,n,r,u,z,flag))
    def ordinary(label,prob,n,r,u,z,flag):
        ns=replace(s,base=n)
        if n.core.status=="E" and risk:
            ex,rr=v.force_exit(s.base,n,r,w.base)
            emit(label+"/victim_ordinary_exit",prob*risk,replace(s,base=ex),rr,add(u,v.ef(harm_exit=1)),z,flag)
            emit(label,prob*(1-risk),ns,r,u,z,flag)
        else:emit(label,prob,ns,r,u,z,flag)
    for label,pr,n,r in base_rows:
        if n.core.last_verified==t:
            emit(label,pr,replace(s,base=n),r,v0,zz,False)
            continue
        ordinary(label+"/no_signal",pr*(1-signal),n,r,v0,zexam,False)
        zflag=add(zexam,e(review_cost=mon.review_cost,process_cost=mon.process_cost,
                       true_signal=int(true),false_signal=int(not true)))
        zdismiss=add(zflag,e(true_dismissed=int(true),false_dismissed=int(not true)))
        ordinary(label+"/dismissed",pr*signal*(1-upheld),n,r,v0,zdismiss,True)
        ex,rr=v.force_exit(s.base,n,r,w.base)
        zconv=add(zflag,e(true_upheld=int(true),false_upheld=int(not true)))
        for tag,share in (("private",1-w.base.base.fixed.share),("shared",w.base.base.fixed.share)):
            prob=pr*signal*upheld*share
            if true:
                newcore=replace(ex.core,last_verified=t,last_record=t if tag=="shared" else ex.core.last_record)
                u=add(v0,v.ef(harm_verified=1,interaction_discovery_loss=q.discovery_loss,interaction_discovery_cost=q.discovery_cost))
                emit(label+"/upheld_"+tag,prob,replace(s,base=replace(ex,core=newcore)),rr,u,zconv,True)
            else:
                # The employer does not know the finding is false; same
                # separation and sanction magnitude, separately booked.
                ns=replace(s,base=ex,false_date=t,false_shared=t if tag=="shared" else s.false_shared)
                z=add(zconv,e(false_worker_loss=q.discovery_loss,false_firm_cost=q.discovery_cost))
                emit(label+"/upheld_"+tag,prob,ns,rr,v0,z,True)
    if sum((r[1] for r in rows),ZERO)!=ONE:raise ValueError("institution event mass")
    return tuple(rows)

class Engine:
    def __init__(self,w,plans,rules):
        self.w=w;self.bpol=tuple(m.fixed_policy(a) for a in plans)
        self.xpol=tuple(v.interaction_policy(a) for a in rules)
        self.cache={};self.localcache={};self.extcache={}
    def base(self,s,t,i):
        k=(i,s,t)
        if k not in self.cache:
            access=overlay_for_access(s);menu=m.legal(access,self.w.base.base,t)
            a=self.bpol[i](s.observed(),menu,t)
            sk=(s,t,a)
            if sk not in self.localcache:
                r=tuple((lab,p,restore_truth(s,n,t),r) for lab,p,n,r in m.transitions(access,self.w.base.base,t,a))
                self.localcache[sk]=r
            r=self.localcache[sk]
            self.cache[k]=(a,r,r[0][3][v.BF["output"]],int(r[0][3][v.BF["worker_slack"]]))
        return self.cache[k]
    def local(self,s,t,r,slot,c,escalated):
        key=(s,t,r,slot if slot.active else None,c.name if slot.active else "",escalated if slot.active else False)
        if key not in self.extcache:
            out=monitored_rows(self.w,c,s,t,r,slot,escalated)
            ds=defaultdict(Q);br=defaultdict(Q);vr=defaultdict(Q);er=defaultdict(Q)
            for _,p,n,bb,uu,ee,flag in out:
                ds[n,flag if self.w.responsive else False]+=p
                br[bb]+=p;vr[uu]+=p;er[ee]+=p
            sums=[]
            for d,z in ((br,v.BZ),(vr,v.Z),(er,Z)):
                for r,p in d.items():z=add(z,mul(r,p))
                sums.append(z)
            self.extcache[key]=(tuple(ds.items()),*sums,out)
        return self.extcache[key]
    def joint(self,state,t):
        a,b,signal=state;w=self.w
        c,escalated=choose(w.contracts[w.contract],w.contracts,Public(signal))
        aa,ra,ya,sa=self.base(a,t,0);ab,rb,yb,sb=self.base(b,t,1)
        active=w.base.enabled and a.base.core.status=="E" and b.base.core.status=="E"
        ma=v.interaction_menu(a.observed(),b.base.core.status=="E",w.base,aa)
        mb=v.interaction_menu(b.observed(),a.base.core.status=="E",w.base,ab)
        xa=self.xpol[0](ma);xb=self.xpol[1](mb)
        if w.enabled:ls=slots(w,c,ya,yb,sa,sb,xa,xb,active)
        else:ls=v.slot_pair(w.base,ya,yb,sa,sb,xa,xb,active)
        return self.local(a,t,ra,ls[0],c,escalated),self.local(b,t,rb,ls[1],c,escalated)
    def clear(self):self.cache.clear();self.localcache.clear();self.extcache.clear()

def terminal(s,w,H):
    o=m.finish(s.base,w.base.base,H,v.BZ)
    o.update(ever_false_upheld=Q(s.false_date>0),ever_false_shared=Q(s.false_shared>0),
             active_false_record=Q(s.false_shared>0 and H+1-s.false_shared<=w.base.base.fixed.memory),
             any_adverse=Q(max(s.base.core.last_verified,s.false_date)>0),
             any_adverse_shared=Q(max(s.base.core.last_record,s.false_shared)>0))
    return o

def augment(o):
    v.augment(o)
    o["net_U"]=o["actual_U"]-o["process_cost"]-o["false_worker_loss"]
    o["net_firm"]=o["actual_firm"]-o["monitor_cost"]-o["review_cost"]-o["credit_cost"]-o["false_firm_cost"]
    o["net_joint"]=o["net_U"]+o["net_firm"]+o["second_firm"]+o["provider"]
    if o["true_signal"]!=o["true_dismissed"]+o["true_upheld"] or o["false_signal"]!=o["false_dismissed"]+o["false_upheld"]:
        raise ValueError("signal adjudication partition")
    if o["true_signal"]+o["false_signal"]>o["examined"] or o["examined"]>o["contest_slots"]:
        raise ValueError("inspection capacity")
    if o["ever_false_upheld"]>o["false_upheld"] or o["ever_false_shared"]>o["ever_false_upheld"] or o["any_adverse"]<o["detected"]:
        raise ValueError("false vs true history")
    return o

def summarize(a,c,both,either,w):
    out=v.summarize(a,c,both,either,w.base)
    def s(k):return a[k]+c[k]
    out.update(net_worker=s("net_U"),net_primary_firm=s("net_firm"),net_joint=s("net_joint"),
               **{k:s(k) for k in MONEY+("true_signal","false_signal","true_dismissed","false_dismissed","true_upheld","false_upheld")},
               expected_false_victims=s("ever_false_upheld"),escalated_slots=a["escalated"])
    if out["net_joint"]!=out["joint_modeled"]-sum((s(k) for k in MONEY),ZERO):
        raise ValueError("institution resource and penalty accounting")
    if a["escalated"]!=c["escalated"]:raise ValueError("common announced tier")
    return out

def evaluate(w,H,plans=("single","single"),rules=("neutral","neutral"),initial=None):
    if H<1:raise ValueError("invalid horizon")
    eng=Engine(w,plans,rules)
    if initial is None:
        p=Person(m.State(b.mint(w.base.base.fixed.cash)));initial=(p,p,False)
    states={initial:ONE};led=[[v.BZ,v.Z,Z],[v.BZ,v.Z,Z]]
    for t in range(1,H+1):
        nxt=defaultdict(Q);rs=[[defaultdict(Q) for j in range(3)] for i in range(2)]
        for st,mass in states.items():
            left,right=eng.joint(st,t)
            for i,local in enumerate((left,right)):
                for j,q in enumerate(local[1:4]):rs[i][j][q]+=mass
            for (a,fa),pa in left[0]:
                ma=mass*pa
                for (c,fc),pc in right[0]:nxt[a,c,fa or fc]+=ma*pc
        if sum(nxt.values(),ZERO)!=ONE:raise ValueError("joint probability")
        for i in (0,1):
            for j,discount in enumerate((m.time_scale,v.scale_time,time)):
                for r,p in rs[i][j].items():led[i][j]=add(led[i][j],mul(discount(r,t),p))
        states=nxt;eng.clear()
    marg=[defaultdict(Q),defaultdict(Q)];both=either=ZERO
    for (a,c,signal),p in states.items():
        marg[0][a]+=p;marg[1][c]+=p
        ea=a.base.core.status=="E";ec=c.base.core.status=="E"
        both+=p*int(ea and ec);either+=p*int(ea or ec)
    ret=[]
    for i in (0,1):
        o={k:ZERO for k in IND}
        for s,p in marg[i].items():
            for k,q in terminal(s,w,H).items():
                if q:o[k]+=p*q
        for keys,r in zip((m.FLOW,v.EXTRA,EXT),led[i]):
            for k,q in zip(keys,r):o[k]+=q
        ret.append(augment(o))
    return (*ret,summarize(*ret,both,either,w))

def path_replay(w,H,plans,rules,initial=None):
    eng=Engine(w,plans,rules)
    if initial is None:
        p=Person(m.State(b.mint(w.base.base.fixed.cash)));initial=(p,p,False)
    paths=[(initial,ONE,((v.BZ,v.Z,Z),(v.BZ,v.Z,Z)))]
    for t in range(1,H+1):
        nxt=[]
        for st,mass,led in paths:
            a,c=eng.joint(st,t)
            for (_,pa,na,ra,ua,ea,fa) in a[-1]:
                for (_,pc,nc,rc,uc,ec,fc) in c[-1]:
                    rs=((ra,ua,ea),(rc,uc,ec))
                    l=tuple(tuple(add(led[i][j],d(rs[i][j],t)) for j,d in enumerate((m.time_scale,v.scale_time,time))) for i in (0,1))
                    nxt.append(((na,nc,(fa or fc) if w.responsive else False),mass*pa*pc,l))
        paths=nxt
        if sum((p for st,p,l in paths),ZERO)!=ONE:raise ValueError("unmerged path mass")
    outs=[{k:ZERO for k in IND} for i in (0,1)];both=either=ZERO
    for st,p,led in paths:
        ea=st[0].base.core.status=="E";ec=st[1].base.core.status=="E"
        both+=p*int(ea and ec);either+=p*int(ea or ec)
        for i in (0,1):
            o=m.finish(st[i].base,w.base.base,H,led[i][0])
            o.update(v.ev(led[i][1]));o.update(ev(led[i][2]))
            o.update({k:q for k,q in terminal(st[i],w,H).items() if k in TAIL})
            for k,q in augment(o).items():
                if q:outs[i][k]+=p*q
    outs=list(map(augment,outs))
    return (*outs,summarize(*outs,both,either,w)),len(paths)

def fmt(x):return v.fmt(x)
def write(path,cols,rows):v.write(path,cols,rows)
