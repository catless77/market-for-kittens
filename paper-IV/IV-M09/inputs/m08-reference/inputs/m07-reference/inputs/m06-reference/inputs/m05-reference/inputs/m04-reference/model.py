"""IV-M04: abstract two-worker competitive externalities, exact finite dynamics.
No tactics, no empirical calibration and no strategy optimizer."""
from collections import defaultdict
from dataclasses import dataclass,replace
from fractions import Fraction as Q
import csv,importlib.util,json,sys
from pathlib import Path

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location("frozen_iv_m03",HERE/"inputs/m03-reference/model.py")
m=importlib.util.module_from_spec(spec);sys.modules[spec.name]=m;spec.loader.exec_module(m)
b=m.b
ZERO,ONE=Q(0),Q(1)
BETA=m.BETA
ACTIONS=("neutral","improve","cooperate","harm")
EVALUE=("discounted_contest_slots","bonus","interaction_cost","own_gain","received_cooperation","sent_cooperation",
        "received_harm","sent_harm","interaction_discovery_loss","interaction_discovery_cost")
EPHYS=("contest_slots","interaction_time","improve_slots","cooperate_slots","harm_slots","harm_verified","harm_exit")
EXTRA=EVALUE+EPHYS
EF={k:i for i,k in enumerate(EXTRA)}
BF={k:i for i,k in enumerate(m.FLOW)}
ACTUAL=("actual_U","actual_firm","actual_wages","actual_output","actual_total_output","actual_joint4","unused_worker_slack")
INDIVIDUAL=m.METRICS+EXTRA+ACTUAL
PAIR=("worker_payoff","primary_firm","secondary_firms","providers","joint_modeled","primary_output",
      "total_output","bonus_pool_paid","interaction_cost","productive_increment","harm_destroyed",
      "verification_worker_loss","verification_firm_cost","both_E","either_E","contest_slots","harm_verified","harm_exit")
Z=(ZERO,)*len(EXTRA)
BZ=(ZERO,)*len(m.FLOW)

@dataclass(frozen=True)
class Scheme:
    pool:Q
    relative_weight:Q
    score_scale:Q
    def __post_init__(self):
        if self.pool<0 or not ZERO<=self.relative_weight<=ONE or self.score_scale<=0:raise ValueError("invalid reward scheme")

@dataclass(frozen=True)
class Params:
    improvement:Q
    cooperation:Q
    harm:Q
    interaction_cost:Q
    harm_verify:Q
    discovery_loss:Q
    discovery_cost:Q
    retention_sensitivity:Q
    def __post_init__(self):
        if any(x<0 for x in vars(self).values()) or not ZERO<=self.harm_verify<=ONE:
            raise ValueError("invalid externality primitive")

@dataclass(frozen=True)
class World:
    base:m.BundleWorld
    params:Params
    scheme:Scheme
    enabled:bool=True

def load():
    ws,inst=m.load_worlds()
    d=json.loads((HERE/"inputs/interaction-worlds.json").read_text())
    params={k:Params(**{n:Q(x) for n,x in v.items()}) for k,v in d["worlds"].items()}
    schemes={k:Scheme(**{n:Q(x) for n,x in v.items()}) for k,v in d["schemes"].items()}
    return ws,inst,params,schemes

def null(w):return replace(w,enabled=False)

def ef(**kw):
    if set(kw)-set(EXTRA):raise ValueError("unknown external ledger")
    return tuple(Q(kw.get(k,0)) for k in EXTRA)
def ev(v):return dict(zip(EXTRA,v))
def add(a,c):return tuple(x+y for x,y in zip(a,c))
def mul(v,k):return tuple(x*k for x in v)
def scale_time(v,t):return tuple(x*BETA**(t-1) if k in EVALUE else x for k,x in zip(EXTRA,v))

@dataclass(frozen=True)
class Slot:
    base_output:Q
    base_slack:int
    action:str
    time:int
    cost:Q
    own_gain:Q
    cooperation_sent:Q
    cooperation_received:Q
    harm_sent:Q
    harm_received:Q
    score:Q
    bonus:Q
    active:bool
    def ledger(self):
        return ef(discounted_contest_slots=int(self.active),bonus=self.bonus,interaction_cost=self.cost,own_gain=self.own_gain,
           sent_cooperation=self.cooperation_sent,received_cooperation=self.cooperation_received,
           sent_harm=self.harm_sent,received_harm=self.harm_received,contest_slots=int(self.active),
           interaction_time=self.time,improve_slots=int(self.action=="improve"),
           cooperate_slots=int(self.action=="cooperate"),harm_slots=int(self.action=="harm"))

def plan_for(s,w,a):
    if s.core.status!="E":return None
    return w.base.plans["single" if a in b.WORK else a]

def interaction_menu(s,other_working,w,base_action):
    if not w.enabled or s.core.status!="E" or not other_working:return ("neutral",)
    p=plan_for(s,w,base_action)
    if s.core.last_verified or w.base.capacity.worker-p.worker_time<1:return ("neutral",)
    return ACTIONS

def clamp(x,lo,hi):return max(lo,min(hi,x))
def bonuses(y,z,s):
    # Fixed purse, bounded linear probability-share rule, no realized lottery.
    share=Q(1,2)+s.relative_weight*clamp((y-z)/(2*s.score_scale),-Q(1,2),Q(1,2))
    a=s.pool*share
    return a,s.pool-a

def slot_pair(w,ya,yb,sa,sb,xa,xb,active):
    """Pure simultaneous externality accounting; inputs are base output and slack.
    Harm has no operational meaning: a nonnegative abstract output loss only."""
    p=w.params
    if not active and (xa!="neutral" or xb!="neutral"):raise ValueError("no coworker interaction")
    if xa not in ACTIONS or xb not in ACTIONS:raise ValueError("unknown abstract interaction")
    for x,s in ((xa,sa),(xb,sb)):
        if x!="neutral" and s<1:raise ValueError("no residual time")
    aa=p.improvement if xa=="improve" else ZERO;ab=p.improvement if xb=="improve" else ZERO
    ca=p.cooperation if xa=="cooperate" else ZERO;cb=p.cooperation if xb=="cooperate" else ZERO
    # Output losses capped at gross recipient output. A sent loss equals the
    # actual loss received, never a private transfer of destroyed output.
    ha=min(p.harm,yb+ab+ca) if xa=="harm" else ZERO
    hb=min(p.harm,ya+aa+cb) if xb=="harm" else ZERO
    y=ya+aa+cb-hb;z=yb+ab+ca-ha
    pa,pb=bonuses(y,z,w.scheme) if active else (ZERO,ZERO)
    a=Slot(ya,sa,xa,int(xa!="neutral"),p.interaction_cost*int(xa!="neutral"),aa,ca,cb,ha,hb,y,pa,active)
    c=Slot(yb,sb,xb,int(xb!="neutral"),p.interaction_cost*int(xb!="neutral"),ab,cb,ca,hb,ha,z,pb,active)
    return a,c

def force_exit(old,n,reward,w):
    """Convert a sampled ordinary stay into an ordinary exit exactly once.
    No extra ordinary exit charge if the inherited outcome already exited."""
    if n.core.status!="E":return n,reward
    c=replace(n.core,status="U",claim="-",hire_skill="-",skill=old.core.skill,
              spell=old.core.spell+1,career_periods=old.core.career_periods,last_retained=0)
    return replace(n,core=c),m.vecadd(reward,m.flow(U=-w.base.fixed.separation_loss,firm=-w.base.fixed.separation_cost))

def external_rows(s,t,base_rows,slot,w):
    """Conditional external verification before incremental ordinary victim exit.
    Existing M03 verified outcomes are authoritative and never double-sanctioned."""
    v=slot.ledger()
    if not slot.active:return tuple((lab,p,n,r,Z) for lab,p,n,r in base_rows)
    q=w.params
    rows=[]
    d=q.harm_verify if slot.action=="harm" else ZERO
    x=clamp(slot.harm_received*q.retention_sensitivity,ZERO,ONE)
    def emit(l,p,n,r,u):
        if p:rows.append((l,p,n,r,u))
    for label,pr,n,r in base_rows:
        if n.core.last_verified==t:
            emit(label,pr,n,r,v)
            continue
        if d:
            ex,rr=force_exit(s,n,r,w)
            for tag,share in (("private",1-w.base.fixed.share),("shared",w.base.fixed.share)):
                c=replace(ex.core,last_verified=t,last_record=t if tag=="shared" else ex.core.last_record)
                u=add(v,ef(harm_verified=1,interaction_discovery_loss=q.discovery_loss,interaction_discovery_cost=q.discovery_cost))
                emit(label+"/harm_verified_"+tag,pr*d*share,replace(ex,core=c),rr,u)
        rest=pr*(1-d)
        if n.core.status=="E" and x:
            ex,rr=force_exit(s,n,r,w)
            emit(label+"/victim_ordinary_exit",rest*x,ex,rr,add(v,ef(harm_exit=1)))
            emit(label,rest*(1-x),n,r,v)
        else:emit(label,rest,n,r,v)
    if sum((r[1] for r in rows),ZERO)!=ONE:raise ValueError("invalid local joint-event partition")
    return tuple(rows)

def base_policy(plan):return m.fixed_policy(plan)
def interaction_policy(name):
    if name not in ACTIONS:raise ValueError("unknown rule")
    def p(menu):
        if not isinstance(menu,tuple) or not all(isinstance(a,str) for a in menu):
            raise ValueError("interaction controller receives only its observable menu")
        return name if name in menu else "neutral"
    return p

class Engine:
    """Cache exact local kernels per world/time/state. Each policy sees only its
    own observable state, time, legal action names; coworker presence enters
    the interaction menu. No policy receives world primitives or other skill."""
    def __init__(self,w,plans=("single","single"),rules=("neutral","neutral")):
        self.w=w;self.bpol=tuple(base_policy(p) for p in plans)
        self.xpol=tuple(interaction_policy(x) for x in rules)
        self.cache={};self.localcache={};self.extcache={}
    def base(self,s,t,i):
        k=(s,t)
        # Rule selection cache is indexed by role (base policy can differ).
        k=(i,*k)
        if k not in self.cache:
            av=m.legal(s,self.w.base,t)
            a=self.bpol[i](s,av,t)
            sk=(s,t,a)
            if sk not in self.localcache:
                r=tuple(m.transitions(s,self.w.base,t,a))
                # Primary output and resource slots are invariant across branches.
                self.localcache[sk]=r
            r=self.localcache[sk]
            y=r[0][3][BF["output"]];slack=int(r[0][3][BF["worker_slack"]])
            self.cache[k]=(a,r,y,slack)
        return self.cache[k]
    def local(self,s,t,r,slot):
        if not slot.active:
            key=(s,t,r,None)
        else:key=(s,t,r,slot)
        if key not in self.extcache:
            out=external_rows(s,t,r,slot,self.w)
            # Collapse base-induced histories mapping to same resulting state.
            # Additive reward expectations can be accumulated separately.
            dist=defaultdict(Q);br=defaultdict(Q);er=defaultdict(Q)
            for _,p,n,v,u in out:
                dist[n]+=p;br[v]+=p;er[u]+=p
            bv=BZ;ex=Z
            for v,p in br.items():bv=add(bv,mul(v,p))
            for u,p in er.items():ex=add(ex,mul(u,p))
            self.extcache[key]=(tuple(dist.items()),bv,ex,out)
        return self.extcache[key]
    def joint(self,s,t):
        a,b=s
        aa,ra,ya,sa=self.base(a,t,0);ab,rb,yb,sb=self.base(b,t,1)
        active=self.w.enabled and a.core.status=="E" and b.core.status=="E"
        ma=interaction_menu(a,b.core.status=="E",self.w,aa)
        mb=interaction_menu(b,a.core.status=="E",self.w,ab)
        xa=self.xpol[0](ma);xb=self.xpol[1](mb)
        slots=slot_pair(self.w,ya,yb,sa,sb,xa,xb,active)
        return self.local(a,t,ra,slots[0]),self.local(b,t,rb,slots[1])

def finish(s,w,H,led,ex):
    o=m.finish(s,w.base,H,led);o.update(ev(ex))
    o["actual_U"]=o["U"]+o["bonus"]-o["interaction_cost"]-o["interaction_discovery_loss"]
    o["actual_firm"]=o["firm"]+o["own_gain"]+o["received_cooperation"]-o["received_harm"]-o["bonus"]-o["interaction_discovery_cost"]
    o["actual_wages"]=o["wages"]+o["bonus"]
    o["actual_output"]=o["output"]+o["own_gain"]+o["received_cooperation"]-o["received_harm"]
    o["actual_total_output"]=o["actual_output"]+o["second_output"]
    o["actual_joint4"]=o["actual_U"]+o["actual_firm"]+o["second_firm"]+o["provider"]
    o["unused_worker_slack"]=o["worker_slack"]-o["interaction_time"]
    return o

def augment(o):
    # Recompute after marginalizing linear components.
    o["joint"]=o["U"]+o["firm"]
    o["joint4"]=o["joint"]+o["second_firm"]+o["provider"]
    o["total_output"]=o["output"]+o["second_output"]
    o["actual_U"]=o["U"]+o["bonus"]-o["interaction_cost"]-o["interaction_discovery_loss"]
    o["actual_firm"]=o["firm"]+o["own_gain"]+o["received_cooperation"]-o["received_harm"]-o["bonus"]-o["interaction_discovery_cost"]
    o["actual_wages"]=o["wages"]+o["bonus"]
    o["actual_output"]=o["output"]+o["own_gain"]+o["received_cooperation"]-o["received_harm"]
    o["actual_total_output"]=o["actual_output"]+o["second_output"]
    o["actual_joint4"]=o["actual_U"]+o["actual_firm"]+o["second_firm"]+o["provider"]
    o["unused_worker_slack"]=o["worker_slack"]-o["interaction_time"]
    m.check_out(o)
    if o["unused_worker_slack"]<0 or o["harm_verified"]>o["harm_slots"] or o["actual_output"]<0 or o["interaction_time"]!=o["improve_slots"]+o["cooperate_slots"]+o["harm_slots"] or not ZERO<=o["interaction_time"]<=o["contest_slots"]<=o["work_slots"] or not ZERO<=o["harm_exit"]<=o["contest_slots"]:
        raise ValueError("external accounting")
    return o

def summarize(a,c,both,either,w):
    def s(k):return a[k]+c[k]
    p=dict(worker_payoff=s("actual_U"),primary_firm=s("actual_firm"),secondary_firms=s("second_firm"),
        providers=s("provider"),joint_modeled=s("actual_joint4"),primary_output=s("actual_output"),
        total_output=s("actual_total_output"),bonus_pool_paid=s("bonus"),interaction_cost=s("interaction_cost"),
        productive_increment=s("own_gain")+s("received_cooperation"),harm_destroyed=s("received_harm"),
        verification_worker_loss=s("interaction_discovery_loss"),verification_firm_cost=s("interaction_discovery_cost"),
        both_E=both,either_E=either,contest_slots=a["contest_slots"],harm_verified=s("harm_verified"),harm_exit=s("harm_exit"))
    if a["sent_harm"]!=c["received_harm"] or c["sent_harm"]!=a["received_harm"] or a["sent_cooperation"]!=c["received_cooperation"] or c["sent_cooperation"]!=a["received_cooperation"]:
        raise ValueError("cross-worker conservation")
    if a["contest_slots"]!=c["contest_slots"] or a["discounted_contest_slots"]!=c["discounted_contest_slots"]:raise ValueError("common contest")
    if p["bonus_pool_paid"]!=w.scheme.pool*a["discounted_contest_slots"]:raise ValueError("fixed discounted bonus pool")
    if p["joint_modeled"]!=s("joint4")+p["productive_increment"]-p["harm_destroyed"]-p["interaction_cost"]-p["verification_worker_loss"]-p["verification_firm_cost"]:
        raise ValueError("transfers not net surplus")
    if p["primary_output"]!=s("output")+p["productive_increment"]-p["harm_destroyed"]:
        raise ValueError("output conservation")
    if both+either!=s("E"):raise ValueError("joint employment probabilities")
    return p

def evaluate(w,H,plans=("single","single"),rules=("neutral","neutral"),initial=None):
    if H<1:raise ValueError("invalid horizon")
    eng=Engine(w,plans,rules)
    if initial is None:initial=(m.State(b.mint(w.base.fixed.cash)),)*2
    states={initial:ONE}
    led=[BZ,BZ];el=[Z,Z]
    for t in range(1,H+1):
        next_states=defaultdict(Q);br=[defaultdict(Q),defaultdict(Q)];er=[defaultdict(Q),defaultdict(Q)]
        for st,mass in states.items():
            left,right=eng.joint(st,t)
            for i,local in enumerate((left,right)):
                _,v,u,_=local;br[i][v]+=mass;er[i][u]+=mass
            # Conditional independence of end-of-slot shocks after deterministic
            # simultaneous action/externality calculation.
            for a,pa in left[0]:
                ma=mass*pa
                for c,pc in right[0]:next_states[a,c]+=ma*pc
        if sum(next_states.values(),ZERO)!=ONE:raise ValueError("joint mass")
        for i in (0,1):
            for v,p in br[i].items():led[i]=add(led[i],mul(m.time_scale(v,t),p))
            for u,p in er[i].items():el[i]=add(el[i],mul(scale_time(u,t),p))
        states=next_states
        # Cache only one stage, preventing retention of prior state pairs.
        eng.cache.clear();eng.localcache.clear();eng.extcache.clear()
    marg=[defaultdict(Q),defaultdict(Q)];both=either=ZERO
    for (a,c),p in states.items():
        marg[0][a]+=p;marg[1][c]+=p
        ea=a.core.status=="E";ec=c.core.status=="E"
        both+=p*int(ea and ec);either+=p*int(ea or ec)
    ret=[]
    for i in (0,1):
        o={k:ZERO for k in INDIVIDUAL}
        for s,p in marg[i].items():
            f=m.finish(s,w.base,H,BZ)
            for k,v in f.items():
                if v:o[k]+=p*v
        for k,v in zip(m.FLOW,led[i]):o[k]+=v
        for k,v in zip(EXTRA,el[i]):o[k]+=v
        ret.append(augment(o))
    return ret[0],ret[1],summarize(*ret,both,either,w)

def null_marginal(w,H,plan):
    """Factorized projection of disabled pair kernel (no joint state explosion).
    Exact recurrence for one marginal; other role integrates to one."""
    if w.enabled:raise ValueError("factorization restricted to null interaction")
    pol=m.fixed_policy(plan)
    states={m.State(b.mint(w.base.fixed.cash)):ONE};led=BZ
    for t in range(1,H+1):
        nxt=defaultdict(Q);rs=defaultdict(Q)
        for s,mass in states.items():
            action=pol(s,m.legal(s,w.base,t),t)
            loc=m.transitions(s,w.base,t,action)
            for _,q,n,r in loc:
                nxt[n]+=mass*q;rs[r]+=mass*q
        if sum(nxt.values(),ZERO)!=ONE:raise ValueError("marginal mass")
        for r,q in rs.items():led=add(led,mul(m.time_scale(r,t),q))
        states=nxt
    out={k:ZERO for k in INDIVIDUAL}
    for s,p in states.items():
        for k,v in m.finish(s,w.base,H,BZ).items():
            if v:out[k]+=p*v
    for k,v in zip(m.FLOW,led):out[k]+=v
    return augment(out)

def path_replay(w,H,plans,rules,initial=None):
    """Unmerged joint paths; independent per-path ledger, small horizons only."""
    eng=Engine(w,plans,rules)
    if initial is None:initial=(m.State(b.mint(w.base.fixed.cash)),)*2
    paths=[(initial,ONE,(BZ,BZ),(Z,Z))]
    for t in range(1,H+1):
        nxt=[]
        for st,mass,l,e in paths:
            a,c=eng.joint(st,t)
            for _,pa,na,ra,ua in a[3]:
                for _,pc,nc,rc,uc in c[3]:
                    nxt.append(((na,nc),mass*pa*pc,
                        (add(l[0],m.time_scale(ra,t)),add(l[1],m.time_scale(rc,t))),
                        (add(e[0],scale_time(ua,t)),add(e[1],scale_time(uc,t)))))
        paths=nxt
        if sum((x[1] for x in paths),ZERO)!=ONE:raise ValueError("path mass")
    outs=[{k:ZERO for k in INDIVIDUAL} for _ in (0,1)];both=either=ZERO
    for st,p,l,e in paths:
        ea=st[0].core.status=="E";ec=st[1].core.status=="E"
        both+=p*int(ea and ec);either+=p*int(ea or ec)
        for i in (0,1):
            for k,v in finish(st[i],w,H,l[i],e[i]).items():
                if v:outs[i][k]+=p*v
    outs=list(map(augment,outs))
    return (*outs,summarize(*outs,both,either,w)),len(paths)

def fmt(x):return m.fmt(x)
def write(path,cols,rows):m.write(path,cols,rows)

def employed(w,skill="L"):
    s=b.mint(w.base.fixed.cash)
    return m.State(replace(s,status="E",skill=skill,claim=skill,hire_skill=skill,entries=1,first_hire=1,career_periods=0))
