"""Finite response correspondence and robust employer admission.
Not a solution of a dynamic or general-equilibrium game."""
from dataclasses import dataclass
from itertools import product
from fractions import Fraction as Q
import model as x
RULES=x.v.ACTIONS

def pure(matrix,rules=RULES):
    """Complete weak pure fixed-rule Nash correspondence; retain every tie."""
    if set(matrix)!=set(product(rules,repeat=2)):raise ValueError("incomplete response game")
    out=[]
    for a,b in product(rules,repeat=2):
        u,v,_=matrix[a,b]
        if all(u["net_U"]>=matrix[c,b][0]["net_U"] for c in rules) and all(v["net_U"]>=matrix[a,c][1]["net_U"] for c in rules):
            out.append((a,b))
    return tuple(out)

@dataclass(frozen=True)
class Envelope:
    responses:tuple
    firm_low:Q|None
    firm_high:Q|None
    worker_low:Q|None
    joint_low:Q|None
    joint_high:Q|None
    harm_free:bool|None
    productive:bool|None
    false_high:Q|None

def envelope(matrix):
    r=pure(matrix)
    if not r:return Envelope(r,None,None,None,None,None,None,None,None)
    vs=[matrix[k] for k in r]
    return Envelope(r,min(z[2]["net_primary_firm"] for z in vs),max(z[2]["net_primary_firm"] for z in vs),
            min(min(z[0]["net_U"],z[1]["net_U"]) for z in vs),
            min(z[2]["net_joint"] for z in vs),max(z[2]["net_joint"] for z in vs),
            all(z[0]["harm_slots"]+z[1]["harm_slots"]==0 for z in vs),
            all(z[0]["improve_slots"]+z[0]["cooperate_slots"]+z[1]["improve_slots"]+z[1]["cooperate_slots"]>0 for z in vs),
            max(z[2]["expected_false_victims"] for z in vs))

def admission(env,firm_floor,worker_floor,require_harm_free=False):
    if not env.responses:return "UNRESOLVED_NO_PURE"
    if env.firm_low<firm_floor:return "FIRM_FLOOR"
    if env.worker_low<worker_floor:return "WORKER_FLOOR"
    if require_harm_free and not env.harm_free:return "HARM_CONSTRAINT"
    return "ADMITTED"

def select(envs,firm_floor,worker_floor,require_harm_free=False):
    status={k:admission(v,firm_floor,worker_floor,require_harm_free) for k,v in envs.items()}
    eligible={k:envs[k].firm_low for k,s in status.items() if s=="ADMITTED"}
    if not eligible:return (),status
    best=max(eligible.values())
    return tuple(k for k in envs if k in eligible and eligible[k]==best),status
