"""Finite conditional contract extension to the M38 named ledger slice.
No empirical data or calibration. Cash stored in integer quarter-tokens;
probabilities and expected values use IEEE-754 double precision.
"""
import csv
from dataclasses import dataclass, replace
from pathlib import Path
from math import isclose, isfinite
ROOT=Path(__file__).resolve().parent
Q=4
BETA=.85
WORLD_SET={3:("A",),5:("X","Y")}
POLICIES=("ledger","late_evidence","basic","bridge_basic","stop")
EFFORTS=("none","placement","retention","both")
TOL=1e-10
def load():
    with (ROOT/"evidence/kernels.csv").open(newline="") as f: r=list(csv.DictReader(f))
    assert len(r)==48
    k={(z["world"],int(z["t"]),z["skill"],z["action"]):tuple(float(z[a]) for a in ("hire","flag","reject","retain")) for z in r}
    assert len(k)==48
    for h,f,r,s in k.values():
        assert min(h,f,r,s)>=0 and max(h,f,r,s)<=1 and abs(h+f+r-1)<1e-12
    return k
KERNEL=load()
@dataclass(frozen=True)
class Contract:
    name:str
    deposit:int=0
    fee:int=0
    refund:int=0
    trigger:str="first_work"
    def __post_init__(self):
        assert self.trigger in ("first_work","first_stay")
        assert all(type(v) is int and v>=0 for v in (self.deposit,self.fee,self.refund))
        assert self.refund<=self.deposit and self.fee<=Q
SELF=Contract("self")
@dataclass(frozen=True)
class Scenario:
    horizon:int
    cash:int=12
    reserve:int=4
    bridge:int=4
    placement_lift:float=.15
    retention_lift:float=.50
    placement_cost:float=.04
    retention_cost:float=.04
    overhead:float=.10
    adverse:float=.25
    reputation_loss:float=0.
    unresolved_visibility:float=1.
    resolved_visibility:float=1.
    def __post_init__(self):
        assert self.horizon in WORLD_SET
        assert all(type(v) is int and v>=0 for v in (self.cash,self.reserve,self.bridge))
        assert self.bridge in (2,4)
        assert all(isfinite(x) and 0<=x<=1 for x in (self.placement_lift,self.retention_lift,self.adverse,self.unresolved_visibility,self.resolved_visibility))
        assert all(isfinite(x) and x>=0 for x in (self.placement_cost,self.retention_cost,self.overhead,self.reputation_loss))
@dataclass(frozen=True)
class State:
    cash:int
    minimum:int
    status:str="U"
    ready:bool=False
    first_hire:int=0
    work_seen:bool=False
    stay_seen:bool=False
    paid:int=0
    periods:int=0
    distressed:bool=False
    reward:float=0.
    # Gross exogenous cash flow after initial payment; net fee/refund separate.
    gross:int=0
    path:tuple=()
def desired(s,t,policy):
    if s.status=="E":return "work"
    if s.status=="O":return "outside"
    if s.status=="X":return "distress"
    if policy=="stop":return "stop"
    if policy=="basic":return "basic"
    if policy=="bridge_basic":return "bridge" if t==1 or (s.cash<2*Q and t<5) else "basic"
    assert policy in ("ledger","late_evidence")
    if t==1 or t==4 or (policy=="late_evidence" and t==3):return "bridge"
    if t==2:return "build"
    return "evidence"
def legal(s,ac):
    if s.status=="E": return ac=="work"
    if s.status=="O": return ac=="outside"
    if s.status=="X": return ac=="distress"
    if ac=="build":return s.cash>=Q and not s.ready
    if ac=="evidence":return s.cash>=2*Q and s.ready
    if ac in ("stop","bridge","basic"):return s.cash>=Q
    if ac=="default":return s.cash<Q
    return False
def action(s,t,policy):
    a=desired(s,t,policy)
    if legal(s,a):return a
    # Public, deterministic fallback; no hidden-world access. If no eligible
    # target action, preserve cash through bridge when possible, else default.
    if legal(s,"bridge"):return "bridge"
    assert legal(s,"default")
    return "default"
def event_list(s,t,a,w,e,cfg):
    if a in ("basic","evidence"):
        h,f,_,_=KERNEL[w,min(t,4),"L",a]
        h*=.65 # r110 focal screen factor; flag unchanged, residual to reject
        if e in ("placement","both"):h+=cfg.placement_lift*(1-h-f)
        return (("hire",h,-(Q if a=="basic" else 2*Q),-.02 if a=="basic" else -.17,"E"),
          ("flag",f,-(Q if a=="basic" else 2*Q),(-.02 if a=="basic" else -.17)-.45,"U"),
          ("reject",1-h-f,-(Q if a=="basic" else 2*Q),-.02 if a=="basic" else -.17,"U"))
    if a=="work":
        r=.70*.8
        if e in ("retention","both"):r+=cfg.retention_lift*(1-r)
        return (("stay",r,Q,1.,"E"),("separate",1-r,Q,.82,"U"))
    if a=="bridge":return (("bridge",1.,cfg.bridge,.12,"U"),)
    if a=="build":return (("ready",1.,-Q,-.08,"U"),)
    if a=="stop":return (("exit",1.,-Q,.08,"O"),)
    if a=="outside":return (("outside",1.,Q,.18,"O"),)
    if a=="default":return (("distress",1.,0,-.55,"X"),)
    if a=="distress":return (("distress",1.,0,-.22,"X"),)
    raise AssertionError(a)
def advance(s,t,a,event,contract):
    label,p,delta,rew,z=event
    cash=s.cash+delta
    assert cash>=0
    work=s.work_seen or a=="work"
    stay=s.stay_seen or (a=="work" and label=="stay")
    trigger=(a=="work" and not s.work_seen) if contract.trigger=="first_work" else (a=="work" and label=="stay" and not s.stay_seen)
    pay=contract.fee if trigger else 0
    cash-=pay
    assert cash>=0
    return replace(s,cash=cash,minimum=min(s.minimum,s.cash+delta,cash),status=z,
        ready=s.ready or a=="build",first_hire=s.first_hire or (t if label=="hire" else 0),
        work_seen=work,stay_seen=stay,paid=s.paid+pay,periods=s.periods+(z=="E"),
        distressed=s.distressed or z=="X",reward=s.reward+BETA**(t-1)*rew,gross=s.gross+delta,
        path=s.path+(a+":"+label,))
def paths(w,policy,effort,contract,cfg):
    assert w in WORLD_SET[cfg.horizon] and policy in POLICIES and effort in EFFORTS
    assert contract.deposit<=cfg.cash
    init=State(cash=cfg.cash-contract.deposit,minimum=min(cfg.cash,cfg.cash-contract.deposit))
    frontier=[(1.,init)]
    for t in range(1,cfg.horizon+1):
        next_frontier=[]
        for mass,s in frontier:
            a=action(s,t,policy)
            evs=event_list(s,t,a,w,effort,cfg)
            assert all(0<=j[1]<=1 for j in evs) and abs(sum(j[1] for j in evs)-1)<1e-12
            for event in evs:
                if event[1]>0:next_frontier.append((mass*event[1],advance(s,t,a,event,contract)))
        frontier=next_frontier
    assert abs(sum(m for m,s in frontier)-1)<1e-12 and len({s.path for m,s in frontier})==len(frontier)
    return frontier
def terminal(m,s,contract,cfg):
    H=cfg.horizon
    # Refund only after the modeled horizon, contingent on never having a
    # hire, not after a separation or merely no paid-work period. No effect
    # on historical reserve breach.
    refund=contract.refund if s.first_hire==0 else 0
    final=s.cash+refund
    E=int(s.status=="E")
    K=int(s.path[-1]=="work:stay")
    J=int(s.first_hire>0)
    term=-.30 if s.status=="X" else .10 if s.status=="O" else 1.15*E+.06*s.ready
    trigger=s.work_seen if contract.trigger=="first_work" else s.stay_seen
    assert s.paid==contract.fee*trigger
    assert final==cfg.cash-contract.deposit+s.gross-s.paid+refund
    return {"J":J,"E":E,"K":K,"FRESH":E-K,"C":s.periods/H,
        "T":(H+1-s.first_hire)/H if J else 0.,
        "U_career":s.reward+BETA**H*term,"D":int(s.distressed),
        "B":int(s.minimum<cfg.reserve),"paid_trigger":int(trigger),"paid_work":int(s.work_seen),"ever_stay":int(s.stay_seen),
        "refund_paid":refund/Q,"fee_paid":s.paid/Q,"final_cash":final/Q,
        "mentor_transfer":(contract.deposit+s.paid-refund)/Q}
def evaluate(w,policy,effort,contract,cfg):
    ans={}
    for m,s in paths(w,policy,effort,contract,cfg):
        for k,v in terminal(m,s,contract,cfg).items(): ans[k]=ans.get(k,0.)+m*v
    assert abs(ans["E"]-ans["K"]-ans["FRESH"])<1e-12
    return ans
def cost(e,cfg):
    return cfg.overhead+(cfg.placement_cost if e in ("placement","both") else 0)+(cfg.retention_cost if e in ("retention","both") else 0)
def provider_value(a,e,c,cfg):
    # Stylized separate adverse-evaluation event, independent of labor
    # outcome and effort in this bounded design. ASSUME financial resolution
    # on all paid no-hire refunds; do not identify settlement with real
    # satisfaction, nor interpret these visibilities as estimates from H2.
    resolved=(1-a["J"]) if c.refund>0 else 0.
    visible=cfg.adverse*((1-resolved)*cfg.unresolved_visibility+resolved*cfg.resolved_visibility)
    return a["mentor_transfer"]-cost(e,cfg)-cfg.reputation_loss*visible,visible
def mean(rows,k):return sum(r[k] for r in rows)/len(rows)
def best_responses(values):
    top=max(values.values())
    if top< -TOL:return () # provider may decline; constructed reservation payoff 0
    # Include every effort within tolerance; also allow outside option at
    # zero payoff, handled explicitly in the learner choice.
    return tuple(e for e in EFFORTS if values[e]>=top-TOL)+(("decline",) if abs(top)<=TOL else ())
def contract_evaluation(policy,c,cfg):
    worlds=WORLD_SET[cfg.horizon]
    values={}; by={}
    if c.deposit>cfg.cash:return {"status":"UNAFFORDABLE_DEPOSIT"}
    for e in EFFORTS:
        v=[]
        for w in worlds:
            a=evaluate(w,policy,e,c,cfg)
            p,visible=provider_value(a,e,c,cfg)
            v.append(dict(world=w,effort=e,profit=p,visible_adverse=visible,**a))
        by[e]=v;values[e]=mean(v,"profit")
    br=best_responses(values)
    if not br or "decline" in br:return {"status":"PROVIDER_DECLINE_POSSIBLE","br":br,"values":values,"by":by}
    v=[r for e in br for r in by[e]]
    return {"status":"OFFER_AVAILABLE","br":br,"values":values,"by":by,
        **{"min_"+k:min(r[k] for r in v) for k in ("J","E","K","FRESH","U_career","final_cash")},
        **{"max_"+k:max(r[k] for r in v) for k in ("D","B")}}
def self_evaluation(policy,cfg):
    v=[evaluate(w,policy,"none",SELF,cfg) for w in WORLD_SET[cfg.horizon]]
    return {"status":"SELF",**{"min_"+k:min(r[k] for r in v) for k in ("J","E","K","FRESH","U_career","final_cash")},
        **{"max_"+k:max(r[k] for r in v) for k in ("D","B")}}
def feasible(a):
    return a["status"] in ("OFFER_AVAILABLE","SELF") and a["max_D"]<=.10+TOL and a["max_B"]<=.10+TOL
def learner_menu(c,cfg,objective):
    assert objective in ("J","E")
    # Explicit bounded choice, no global optimality or equilibrium claim.
    # Lexicographic: objective floor, other career floor, final cash floor,
    # then self preference and declared policy order; report ties by score
    # before deterministic rule. Provider BR ties treated pessimistically.
    opts=[("self",p,self_evaluation(p,cfg)) for p in POLICIES]+[(c.name,p,contract_evaluation(p,c,cfg)) for p in POLICIES]
    valid=[(name,p,a) for name,p,a in opts if feasible(a)]
    if not valid:return None
    other="E" if objective=="J" else "J"
    key=lambda item:(round(item[2]["min_"+objective],12),round(item[2]["min_"+other],12),round(item[2]["min_final_cash"],12),int(item[0]=="self"),-POLICIES.index(item[1]))
    return max(valid,key=key),opts
