"""IV-M03: compositional exact resource/permission/work-event model; no optimizer."""
from dataclasses import dataclass, replace, fields
from fractions import Fraction as Q
from pathlib import Path
from collections import defaultdict
import importlib.util,sys,csv,json

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location("frozen_iv_m02",HERE/"inputs/m02-reference/model.py")
b=importlib.util.module_from_spec(spec);sys.modules[spec.name]=b;spec.loader.exec_module(b)
ZERO,ONE=Q(0),Q(1)
BETA=b.BETA
M02_METRICS=b.METRICS
# Monetary-like/utility flows discounted, physical quantities/counts undiscounted.
VALUE=("U","firm","wages","output","second_firm","provider","second_wages","second_output","provider_pay",
       "provider_cost","worker_effort","own_primary_output","provider_primary_output","secondary_monitor_cost","fatigue_cost",
       "provider_receipts","worker_wage_primary","worker_wage_secondary")
PHYSICAL=("work_slots","dual_slots","delegated_slots","worker_capacity","own_primary","own_secondary","worker_slack",
          "provider_capacity","provider_primary","provider_slack","primary_required","secondary_required",
          "primary_shortfall","secondary_shortfall","personal_shortfall","personal_capacity_conflict_slots",
          "permission_defect_slots","disclosure_defect_slots","delegation_defect_slots","bundle_departure_slots",
          "verified_primary_bundle_events","verified_secondary_bundle_events","provider_prepay_tokens","second_cash_tokens")
FLOW=VALUE+PHYSICAL
EXTRA=("ever_dual","ever_delegated","ever_departure","ever_primary_bundle_verified","ever_secondary_bundle_verified",
       "joint4","total_output")
METRICS=M02_METRICS+tuple(k for k in FLOW if k not in M02_METRICS)+EXTRA

@dataclass(frozen=True)
class Capacity:
    worker:int=4
    provider:int=2
    primary_work:int=3
    provider_prepay_tokens:int=2
    def __post_init__(self):
        if any(type(x)!=int or x<0 for x in (self.worker,self.provider,self.primary_work,self.provider_prepay_tokens)) or not 0<self.primary_work<=self.worker:
            raise ValueError("invalid capacity")

@dataclass(frozen=True)
class Plan:
    primary_required:int
    personal_required:int
    secondary_required:int
    own_primary:int
    own_secondary:int
    provider_primary:int
    permission_required:bool
    permission_granted:bool
    disclosure_required:bool
    disclosed:bool
    delegation_allowed:bool
    def __post_init__(self):
        if any(type(getattr(self,f.name)) is not bool for f in fields(self)[6:]):
            raise ValueError("permission flags must be booleans")
        if any(type(getattr(self,f.name)) is not int or getattr(self,f.name)<0 for f in fields(self)[:6]):
            raise ValueError("nonnegative integral commitments")
        if not 0<self.primary_required or self.personal_required>self.primary_required:
            raise ValueError("invalid primary commitment")
        if self.own_primary+self.provider_primary>self.primary_required or self.own_secondary>self.secondary_required:
            raise ValueError("overdelivery outside declared plan")
    @property
    def dual(self):return self.secondary_required>0
    @property
    def delegated(self):return self.provider_primary>0
    @property
    def worker_time(self):return self.own_primary+self.own_secondary
    def validate(self,c):
        if self.primary_required!=c.primary_work or self.worker_time>c.worker or self.provider_primary>c.provider:
            raise ValueError("capacity violation or incompatible primary contract")
        # No contracting/authorization facts created merely by absence of a commitment.
        if not self.dual and (self.permission_required or self.permission_granted or self.disclosure_required or self.disclosed):
            raise ValueError("secondary clause without second commitment")
        return self

@dataclass(frozen=True)
class Assessment:
    primary_shortfall:int
    secondary_shortfall:int
    personal_shortfall:int
    personal_capacity_conflict:bool
    permission_defect:bool
    disclosure_defect:bool
    delegation_defect:bool
    primary_departure:bool
    secondary_departure:bool

def assess(p,c):
    p.validate(c)
    primary=p.primary_required-p.own_primary-p.provider_primary
    secondary=p.secondary_required-p.own_secondary
    personal=max(0,p.personal_required-p.own_primary)
    permission=p.dual and p.permission_required and not p.permission_granted
    disclosure=p.dual and p.disclosure_required and not p.disclosed
    delegation=p.delegated and not p.delegation_allowed
    # Personal minimum is an explicit requirement, independent from permission.
    # Without allowed substitution, all primary hours remain personal.
    required_personal=p.personal_required if p.delegation_allowed else p.primary_required
    conflict=required_personal+p.secondary_required>c.worker or p.primary_required+p.secondary_required>c.worker+(c.provider if p.delegation_allowed else 0)
    return Assessment(primary,secondary,personal,conflict,permission,disclosure,delegation,
                      bool(primary or personal or permission or disclosure or delegation),bool(secondary))

@dataclass(frozen=True)
class BundleWorld:
    fixed:b.World
    capacity:Capacity
    plans:dict
    q:dict
    enabled:bool=True
    def __post_init__(self):
        for p in self.plans.values():p.validate(self.capacity)
        if self.plans["single"]!=Plan(self.capacity.primary_work,self.capacity.primary_work,0,
              self.capacity.primary_work,0,0,False,False,False,False,False):
            raise ValueError("noncanonical single plan")
        if any(x<ZERO for x in self.q.values()):raise ValueError("negative primitive")
        for k in ("extra_load_retention","primary_bundle_verify","secondary_bundle_verify"):
            if not ZERO<=self.q[k]<=ONE:raise ValueError("invalid probability")
    def inst(self,p):return replace(self,fixed=b.institution(self.fixed,p))

@dataclass(frozen=True)
class State:
    core:b.State
    ever_dual:int=0
    ever_delegated:int=0
    ever_departure:int=0
    ever_primary_bundle_verified:int=0
    ever_secondary_bundle_verified:int=0

def load_worlds():
    data=json.loads((HERE/"inputs/bundle-worlds.json").read_text())
    c=Capacity(**data["capacity"])
    plans={k:Plan(**v) for k,v in json.loads((HERE/"inputs/bundles.json").read_text()).items()}
    old,inst=b.read_constructed()
    return {k:BundleWorld(old[k],c,plans,{n:Q(x) for n,x in v.items()}) for k,v in data["worlds"].items()},inst

def null(w):return replace(w,enabled=False)

def prepay(p,c):return c.provider_prepay_tokens if p.delegated else 0
def second_cash(p):return (p.secondary_required+1)//2

def legal(s,w,t):
    old=b.legal(s.core,w.fixed,t)
    if s.core.status!="E" or not w.enabled:return old
    # Legacy work and hidden action remain; new plans require physical feasibility
    # and pre-service affordability, not necessarily contractual compliance.
    return old+tuple(k for k,p in w.plans.items() if k!="single" and s.core.cash>=prepay(p,w.capacity))

def flow(**kw):
    if any(k not in FLOW for k in kw):raise ValueError("unknown ledger component")
    return tuple(Q(kw.get(k,ZERO)) for k in FLOW)

def vecadd(a,c):return tuple(x+y for x,y in zip(a,c))
def scale(a,p):return tuple(x*p for x in a)
def time_scale(a,t):
    f=BETA**(t-1)
    return tuple(x*f if k in VALUE else x for k,x in zip(FLOW,a))
def vector_dict(a):return dict(zip(FLOW,a))

def allocation(s,w,p,legacy):
    """Physical/resource and gross pay ledger before any event; no hazard used."""
    c=w.capacity;q=w.q;old=w.fixed;skill=s.core.skill
    g=assess(p,c)
    if s.core.cash<prepay(p,c):raise ValueError("provider prepayment unaffordable")
    # Primary productivity scales only the worker's own contribution; provider
    # output is a separate actual contribution, never credited as worker learning.
    own_y=old.productivity[legacy,skill]*Q(p.own_primary,p.primary_required)
    provider_y=q["provider_output_per_unit"]*p.provider_primary
    y=own_y+provider_y
    sy=q["secondary_output_"+skill]*p.own_secondary
    sw=q["secondary_wage_per_required"]*p.secondary_required
    pw=q["provider_fee_per_unit"]*p.provider_primary
    pc=q["provider_cost_per_unit"]*p.provider_primary
    extra=max(0,p.worker_time-c.primary_work)
    fatigue=q["extra_load_cost"]*extra
    effort=old.effort[legacy]*Q(p.own_primary,p.primary_required)+q["secondary_effort_per_unit"]*p.own_secondary+fatigue
    sm=q["secondary_monitor"]*int(p.dual)
    U=old.wage+sw-pw-effort
    primary_firm=y-old.wage-old.monitor
    second_firm=sy-sw-sm
    provider=pw-pc
    resource=flow(U=U,firm=primary_firm,wages=old.wage,output=y,second_firm=second_firm,
         provider=provider,second_wages=sw,second_output=sy,provider_pay=pw,provider_cost=pc,
         worker_effort=effort,own_primary_output=own_y,provider_primary_output=provider_y,
         secondary_monitor_cost=sm,fatigue_cost=fatigue,provider_receipts=pw,
         worker_wage_primary=old.wage,worker_wage_secondary=sw,
         work_slots=1,dual_slots=int(p.dual),delegated_slots=int(p.delegated),
         worker_capacity=c.worker,own_primary=p.own_primary,own_secondary=p.own_secondary,
         worker_slack=c.worker-p.worker_time,provider_capacity=c.provider,
         provider_primary=p.provider_primary,provider_slack=c.provider-p.provider_primary,
         primary_required=p.primary_required,secondary_required=p.secondary_required,
         primary_shortfall=g.primary_shortfall,secondary_shortfall=g.secondary_shortfall,
         personal_shortfall=g.personal_shortfall,personal_capacity_conflict_slots=int(g.personal_capacity_conflict),
         permission_defect_slots=int(g.permission_defect),disclosure_defect_slots=int(g.disclosure_defect),
         delegation_defect_slots=int(g.delegation_defect),bundle_departure_slots=int(g.primary_departure or g.secondary_departure),
         provider_prepay_tokens=prepay(p,c),second_cash_tokens=second_cash(p))
    # Conditional ordinary retention depends on actual primary delivery and
    # total worker load, NOT merely on the permission label or provider output.
    r=old.retention[legacy,skill]*Q(p.own_primary+p.provider_primary,p.primary_required)*q["extra_load_retention"]**extra
    l=old.learn[legacy]*Q(p.own_primary,p.primary_required) if skill=="L" else ZERO
    d0=old.detection[(s.core.claim!=s.core.hire_skill),legacy]
    dP=q["primary_bundle_verify"] if g.primary_departure else ZERO
    dS=q["secondary_bundle_verify"] if g.secondary_departure else ZERO
    # Competing verification causes in declared order; no double sanction.
    risks=(d0,(1-d0)*dP,(1-d0)*(1-dP)*dS,(1-d0)*(1-dP)*(1-dS))
    if sum(risks,ZERO)!=ONE:raise ValueError("invalid competing events")
    return resource,g,r,l,risks

def check_slot(p,c,v):
    a=vector_dict(v)
    if a["own_primary"]+a["own_secondary"]+a["worker_slack"]!=a["worker_capacity"] or a["provider_primary"]+a["provider_slack"]!=a["provider_capacity"]:
        raise ValueError("time conservation")
    if a["own_primary"]+a["provider_primary"]+a["primary_shortfall"]!=a["primary_required"] or a["own_secondary"]+a["secondary_shortfall"]!=a["secondary_required"]:
        raise ValueError("delivery accounting")
    if a["own_primary_output"]+a["provider_primary_output"]!=a["output"] or a["provider_pay"]!=a["provider_receipts"]:
        raise ValueError("output / provider monetary transfer")
    if a["wages"]!=a["worker_wage_primary"] or a["second_wages"]!=a["worker_wage_secondary"]:
        raise ValueError("wage transfer")
    if a["provider"]!=a["provider_receipts"]-a["provider_cost"]:
        raise ValueError("provider ledger")

def transitions(s,w,t,a):
    if a not in legal(s,w,t):raise ValueError("unavailable action")
    old=w.fixed;cs=s.core
    # All nonwork actions invoke the frozen transition authority unchanged.
    if cs.status!="E":
        return [(label,p,replace(s,core=n),flow(**dict(zip(b.LEDGER,reward)))) for label,p,n,reward in b.transitions(cs,old,t,a)]
    # 'work'/'hidden' have canonical full-time allocation, no second commitment or
    # provider. Legacy hidden means abstract effort shortfall in assigned primary
    # time; M02 does not identify clock hours and we do not infer them.
    legacy=a if a in b.WORK else "work"
    p=w.plans["single" if a in b.WORK else a]
    v,g,r,l,(d0,dP,dS,none)=allocation(s,w,p,legacy)
    check_slot(p,w.capacity,v)
    results=[]
    def add(label,prob,stays,learned=False,cause="",shared=False):
        if not prob:return
        if not ZERO<prob<=ONE:raise ValueError("event mass")
        verified=bool(cause)
        newcore=replace(cs,status="E" if stays else "U",
            cash=cs.cash-prepay(p,w.capacity)+int(b.P["work_net"])+second_cash(p),
            skill="H" if learned else cs.skill,
            hidden=cs.hidden+int(legacy=="hidden"),
            claim=cs.claim if stays else "-",hire_skill=cs.hire_skill if stays else "-",
            spell=0 if stays else cs.spell+1,career_periods=cs.career_periods+int(stays),
            last_retained=int(stays),last_verified=t if verified else cs.last_verified,
            last_record=t if shared else cs.last_record)
        if newcore.cash<0:raise ValueError("negative cash")
        n=State(newcore,int(s.ever_dual or p.dual),int(s.ever_delegated or p.delegated),
                int(s.ever_departure or g.primary_departure or g.secondary_departure),
                int(s.ever_primary_bundle_verified or cause=="primary"),
                int(s.ever_secondary_bundle_verified or cause=="secondary"))
        # Exactly one ordinary exit loss on any primary exit; additional discovery
        # cost charged only to the employer party with the adjudicated departure.
        delta=flow(U=-(ZERO if stays else old.separation_loss)
                     -(old.discovery_loss if cause in ("old","primary") else w.q["secondary_discovery_loss"] if cause=="secondary" else ZERO),
                   firm=-(ZERO if stays else old.separation_cost)-(old.discovery_cost if cause in ("old","primary") else ZERO),
                   second_firm=-(w.q["secondary_discovery_cost"] if cause=="secondary" else ZERO),
                   verified_primary_bundle_events=int(cause=="primary"),
                   verified_secondary_bundle_events=int(cause=="secondary"))
        results.append((a+":"+label,prob,n,vecadd(v,delta)))
    # Historical mismatch/legacy hidden discovery retains original M02 labels;
    # new verified primary departures cause primary separation.
    for cause,d,stem in (("old",d0,"detect"),("primary",dP,"primary_bundle_detect")):
        add(stem+"_private",d*(1-old.share),False,cause=cause)
        add(stem+"_shared",d*old.share,False,cause=cause,shared=True)
    # Secondary-only discovery is not automatically primary separation. Its
    # one-period secondary commitment expires normally; primary retention test
    # still occurs (and learning only on staying). Public record is optional.
    for cause,weight,shared,prefix in (("",none,False,""),
        ("secondary",dS*(1-old.share),False,"secondary_bundle_detect_private_"),
        ("secondary",dS*old.share,True,"secondary_bundle_detect_shared_")):
        add(prefix+"stay",weight*r*(1-l),True,cause=cause,shared=shared)
        add(prefix+"stay_learn",weight*r*l,True,True,cause=cause,shared=shared)
        add(prefix+"separate",weight*(1-r),False,cause=cause,shared=shared)
    if sum((pr for _,pr,_,_ in results),ZERO)!=ONE:raise ValueError("mass")
    return results

def finish(s,w,H,v):
    out=b.terminal_metrics(s.core,w.fixed,H)
    a=vector_dict(v);a["U"]+=BETA**H*b.terminal(s.core,H)
    out.update(a)
    out.update(ever_dual=Q(s.ever_dual),ever_delegated=Q(s.ever_delegated),ever_departure=Q(s.ever_departure),
           ever_primary_bundle_verified=Q(s.ever_primary_bundle_verified),ever_secondary_bundle_verified=Q(s.ever_secondary_bundle_verified),
           joint=a["U"]+a["firm"],joint4=a["U"]+a["firm"]+a["second_firm"]+a["provider"],total_output=a["output"]+a["second_output"])
    return out

def check_out(o):
    b.check_values(o)
    if o["joint4"]!=o["joint"]+o["second_firm"]+o["provider"] or o["total_output"]!=o["output"]+o["second_output"]:
        raise ValueError("four-party accounting")
    if o["worker_capacity"]!=o["own_primary"]+o["own_secondary"]+o["worker_slack"] or o["provider_capacity"]!=o["provider_primary"]+o["provider_slack"]:
        raise ValueError("expected capacity")
    if o["primary_required"]!=o["own_primary"]+o["provider_primary"]+o["primary_shortfall"] or o["secondary_required"]!=o["own_secondary"]+o["secondary_shortfall"]:
        raise ValueError("expected delivery")
    if not ZERO<=o["ever_primary_bundle_verified"]<=o["ever_departure"]<=ONE or not ZERO<=o["ever_secondary_bundle_verified"]<=o["ever_departure"]<=ONE:
        raise ValueError("verification not implied by mere participation")
    return o

def evaluate(w,H,policy):
    if H<1:raise ValueError("invalid horizon")
    states={State(b.mint(w.fixed.cash)):ONE}
    led=(ZERO,)*len(FLOW)
    for t in range(1,H+1):
        next_states=defaultdict(Q);rewards=defaultdict(Q)
        for s,mass in states.items():
            a=policy(s,legal(s,w,t),t)
            for _,p,n,reward in transitions(s,w,t,a):
                mp=mass*p
                next_states[n]+=mp
                rewards[reward]+=mp
        for reward,weight in rewards.items():
            led=vecadd(led,scale(time_scale(reward,t),weight))
        states=next_states
        if sum(states.values(),ZERO)!=ONE:raise ValueError("state mass")
    out={k:ZERO for k in METRICS}
    for s,mass in states.items():
        val=finish(s,w,H,(ZERO,)*len(FLOW))
        for k in METRICS:
            if val[k]:out[k]+=mass*val[k]
    # Additive flows do not affect decisions or state; aggregate them globally.
    for k,v in vector_dict(led).items():out[k]+=v
    out["joint"]=out["U"]+out["firm"]
    out["joint4"]=out["joint"]+out["second_firm"]+out["provider"]
    out["total_output"]=out["output"]+out["second_output"]
    return check_out(out)

def path_replay(w,H,rule):
    paths={"root":(State(b.mint(w.fixed.cash)),ONE,(ZERO,)*len(FLOW))}
    stages=[]
    for t in range(1,H+1):
        next_paths={}
        for path,(s,m,led) in paths.items():
            a=rule(path,s,legal(s,w,t),t)
            for label,p,n,v in transitions(s,w,t,a):
                k=path+"/"+label
                if k in next_paths:raise ValueError("duplicate branch")
                next_paths[k]=(n,m*p,vecadd(led,time_scale(v,t)))
        paths=next_paths;stages.append(paths)
        if sum((m for _,m,_ in paths.values()),ZERO)!=ONE:raise ValueError("path mass")
    out={k:ZERO for k in METRICS}
    for s,m,led in paths.values():
        for k,v in finish(s,w,H,led).items():out[k]+=m*v
    return check_out(out),stages

def inherited_policy(name):
    p=b.dynamic_policy(name)
    return lambda s,avail,t:p(s.core,avail,t)

def fixed_policy(plan):
    p=b.dynamic_policy("truthful")
    def policy(s,avail,t):
        if not isinstance(avail,tuple) or not all(isinstance(a,str) for a in avail):
            raise ValueError("controller receives only observable action menu")
        if s.core.status=="E" and not s.core.last_verified and plan!="single" and plan in avail:return plan
        return p(s.core,avail,t)
    return policy

def fmt(x):return f"{float(x):.12f}"
def write(path,fields,rows):
    with path.open("w",newline="") as f:
        writer=csv.writer(f,lineterminator="\n");writer.writerow(fields);writer.writerows(rows)

def run():
    worlds,inst=load_worlds();rows=[];con=[];permission=[];alloc=[];exact={}
    comparisons=(("compatible_undisclosed","compatible_authorized"),("compatible_no_disclosure_required","compatible_authorized"),
                 ("conflict_concealed","conflict_disclosed"),("delegation_unauthorized","delegation_authorized"),
                 ("combined_unauthorized","combined_authorized"),("combined_authorized","compatible_authorized"))
    fields=("U","firm","second_firm","provider","joint4","E","C","high_skill","detected","ever_departure","ever_dual","ever_delegated","total_output")
    for n,w in worlds.items():
        # Direct per-slot physical and accounting witnesses, conditional on entering a low-skilled accurate career job.
        s=State(replace(b.mint(3),status="E",claim="L",hire_skill="L",entries=1,first_hire=1,career_periods=1))
        for k,p in w.plans.items():
            v,g,r,l,risks=allocation(s,w,p,"work");V=vector_dict(v)
            alloc.append((n,k,*[getattr(g,f.name) for f in fields_dataclass(Assessment)],fmt(r),fmt(l),*map(fmt,risks),*map(fmt,v)))
        for H in (3,6,9):
            for name in ("private_free","shared_record"):
                wi=w.inst(inst[name]);vs={}
                for k in wi.plans:
                    val=evaluate(wi,H,fixed_policy(k));vs[k]=val;exact[n,H,name,k]=val
                    rows.append((n,H,name,k,*map(fmt,[val[k] for k in METRICS])))
                for k,v in vs.items():
                    if k=="single":continue
                    con.append((n,H,name,k,*map(fmt,[v[f]-vs["single"][f] for f in fields])))
                for k,j in comparisons:
                    permission.append((n,H,name,k,j,*map(fmt,[vs[k][f]-vs[j][f] for f in fields])))
    check_claims(exact)
    dest=HERE/"m03-results";dest.mkdir(exist_ok=True)
    write(dest/"dynamic-bundle-outcomes.csv",["world","H","institution","policy",*METRICS],rows)
    write(dest/"single-comparisons.csv",["world","H","institution","policy",*["delta_"+k for k in fields]],con)
    write(dest/"matched-bundle-comparisons.csv",["world","H","institution","policy","comparator",*["delta_"+k for k in fields]],permission)
    write(dest/"slot-audit.csv",["world","plan",*[f.name for f in fields_dataclass(Assessment)],"conditional_retention","conditional_learn","p_old_verify","p_primary_verify","p_secondary_verify","p_no_verify",*FLOW],alloc)

def check_claims(exact):
    """Regression witnesses for the reported finite constructed comparison grid.
    Not an assumed model constraint, calibration objective or general theorem."""
    contexts={k[:3] for k in exact}
    assert len(contexts)==18 and len(exact)==198
    def V(c,k):return exact[(*c,k)]
    for c in contexts:
        a=V(c,"compatible_authorized");u=V(c,"compatible_undisclosed")
        assert a==V(c,"compatible_no_disclosure_required")
        for changed,comp in (("compatible_undisclosed","compatible_authorized"),
                             ("delegation_unauthorized","delegation_authorized"),
                             ("combined_unauthorized","combined_authorized")):
            assert V(c,changed)["U"]<V(c,comp)["U"]
            assert V(c,changed)["joint4"]<V(c,comp)["joint4"]
        # The model assigns the same binary primary hazard to both shortfall
        # bundles; only obligation-defect history counters differ.
        x,y=V(c,"conflict_disclosed"),V(c,"conflict_concealed")
        assert set(k for k in METRICS if x[k]!=y[k])=={"permission_defect_slots","disclosure_defect_slots"}
        assert V(c,"secondary_shortfall")["U"]>V(c,"single")["U"]
    def delta(c,k,metric):return V(c,k)[metric]-V(c,"single")[metric]
    def divergence(k):return sum(delta(c,k,"U")>0>delta(c,k,"joint4") for c in contexts)
    assert divergence("conflict_concealed")==12
    assert divergence("secondary_shortfall")==12
    assert divergence("compatible_authorized")==6
    assert divergence("combined_unauthorized")==6
    a=("constructed_A",9,"private_free");b=("constructed_B",9,"private_free")
    assert delta(a,"compatible_authorized","U")>0 and delta(a,"compatible_authorized","joint4")>0
    assert delta(b,"compatible_authorized","U")<0 and delta(b,"compatible_authorized","joint4")<0
    assert delta(a,"combined_authorized","U")>0<delta(a,"combined_authorized","joint4")
    assert V(a,"combined_authorized")["high_skill"]<V(a,"compatible_authorized")["high_skill"]
    print("PASS exact reported claim witnesses (18 matched contexts; divergence counts and selected career comparisons).",flush=True)

def fields_dataclass(x):return fields(x)

if __name__=="__main__":run()
