"""IV-M01: exact finite-path evaluation. All parameters are constructed."""
from dataclasses import dataclass, replace
from fractions import Fraction as Q
from functools import lru_cache
import csv
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
ZERO, ONE = Q(0), Q(1)
BETA = Q(".85")
POLICIES = {
    "truthful_compliant": ("truthful", "compliant"),
    "inaccurate_compliant": ("inaccurate", "compliant"),
    "truthful_hidden": ("truthful", "hidden"),
    "inaccurate_hidden": ("inaccurate", "hidden"),
}
METRICS = ("E", "J", "C", "T", "K", "FRESH", "D", "flag", "detected",
           "high_skill", "U", "firm", "joint", "wages", "output")

@lru_cache(None)
def focal_assessed(low_i, high_i, vacancies, budget):
    """II-M38 w001, light-neutral; tag is one truthful low/basic person."""
    if vacancies == 0 or budget == 0:
        return ZERO
    total_weight = 1 + 2 * (low_i + high_i)
    ans = Q(1, total_weight)  # focal selected now
    for n, p, next_counts in (
        (low_i, Q(".70") * Q(".75"), (low_i - 1, high_i)),
        (high_i, Q(".87") * Q(".75"), (low_i, high_i - 1)),
    ):
        if n:
            ans += Q(2*n, total_weight) * (
                p*focal_assessed(*next_counts, vacancies-1, budget-1) +
                (1-p)*focal_assessed(*next_counts, vacancies, budget-1))
    return ans

def baseline_kernel():
    # 7 enhanced rivals (15 intake tokens incl. tag), 26 budget, 2/assessment.
    screened = focal_assessed(4, 3, 3, (26-15)//2)
    pass_if_assessed = Q(".58") * Q(".75")
    flag_if_assessed = Q(".02") + (1-Q(".75"))*Q(".58")/4
    return screened*pass_if_assessed, screened*flag_if_assessed

def load_worlds():
    return json.loads((HERE/"inputs"/"worlds.json").read_text())

def q(d, k):
    return Q(d[k])

def prob(x):
    if not ZERO <= x <= ONE:
        raise ValueError(f"not a probability: {x}")
    return x

def transitions(pairs):
    if sum((p for p, _ in pairs), ZERO) != ONE or any(p < ZERO for p, _ in pairs):
        raise ValueError("non-conserving event partition")
    return pairs

@dataclass(frozen=True)
class PathState:
    path: tuple = ()
    mass: Q = ONE
    status: str = "search"
    cash: int = 3
    high: bool = False
    ever: bool = False
    occupied: int = 0
    flagged: bool = False
    detected: bool = False
    distress: bool = False
    U: Q = ZERO
    firm: Q = ZERO
    wages: Q = ZERO
    output: Q = ZERO

def advance(s, t, event, mass=ONE, worker=ZERO, employer=ZERO,
            wage=ZERO, output=ZERO, **changes):
    return replace(s, path=(*s.path, event), mass=s.mass*mass,
                   U=s.U+BETA**(t-1)*worker,
                   firm=s.firm+BETA**(t-1)*employer,
                   wages=s.wages+BETA**(t-1)*wage,
                   output=s.output+BETA**(t-1)*output, **changes)

def apply(s, world, claim):
    a = world["application"][claim]
    h, f = baseline_kernel() if a.get("paper_ii_anchor") else (q(a, "hire"), q(a, "flag"))
    cost = q(a, "worker_cost")
    screen = q(a, "firm_cost")
    for p, event in transitions([(h,"hire"),(f,"flag"),(1-h-f,"reject")]):
        if not p:
            continue
        yield advance(s, 1, event, p,
            worker=-cost-(q(world,"flag_loss") if event=="flag" else ZERO),
            employer=-screen, cash=s.cash-1,
            status="career" if event=="hire" else "search",
            ever=(event=="hire"), occupied=int(event=="hire"), flagged=(event=="flag"))

def step(s, t, world, claim, action):
    if s.status == "outside":
        yield advance(s,t,"outside",worker=Q(".18"),cash=s.cash+1)
        return
    if s.status == "search":
        # Fixed fall-back from II-M38 anchor, not a new search optimization.
        if s.cash < 1:
            raise ValueError("fixed fallback is not cash feasible")
        yield advance(s,t,"stop",worker=Q(".08"),cash=s.cash-1,status="outside")
        return
    if s.status != "career":
        raise ValueError(s.status)
    a = world["work"][action]
    skill = "high" if s.high else "low"
    d = prob(q(world["sanction"][claim],action))
    r = prob(q(a,"stay_"+skill))
    l = ZERO if s.high else prob(q(a,"learn"))
    wage, output = q(world,"wage"),q(a,"output_"+skill)
    effort, monitor = q(a,"effort_cost"),q(world,"monitor_cost")
    worker, employer = wage-effort, output-wage-monitor
    # Mutually exclusive discipline event, ordinary separation, or stay.
    parts = [(d,"detect"),((1-d)*(1-r),"separate"),
             ((1-d)*r*(1-l),"stay"),((1-d)*r*l,"stay-learn")]
    for p,event in transitions(parts):
        if not p:
            continue
        stays = event.startswith("stay")
        detected = event=="detect"
        yield advance(s,t,event,p,
            worker=worker-(ZERO if stays else q(world,"separation_loss"))-
                       (q(world,"detected_worker_loss") if detected else ZERO),
            employer=employer-(ZERO if stays else q(world,"firm_separation_cost"))-
                       (q(world,"detected_firm_cost") if detected else ZERO),
            wage=wage,output=output,cash=s.cash+1,
            status="career" if stays else "search",
            occupied=s.occupied+int(stays),
            high=s.high or event=="stay-learn",
            detected=s.detected or detected)

def outcomes(s, H):
    end = int(s.status=="career")
    # K is completed last retention, not last-period new hire.
    K = int(end and H>=2 and s.path[-1].startswith("stay"))
    terminal = (Q("1.15") if end else Q(".10") if s.status=="outside" else ZERO)
    if s.high and s.status != "outside":
        terminal += Q(".18")
    U = s.U + BETA**H*terminal
    return dict(E=Q(end),J=Q(s.ever),C=Q(s.occupied,H),T=Q(s.ever),
                K=Q(K),FRESH=Q(end-K),D=Q(s.distress),flag=Q(s.flagged),
                detected=Q(s.detected),high_skill=Q(s.high),U=U,firm=s.firm,
                joint=U+s.firm,wages=s.wages,output=s.output)

def evaluate(world, policy, H, return_paths=False):
    if H < 1:
        raise ValueError("horizon must be positive")
    if world.get("anchor_only") and policy != "truthful_compliant":
        raise ValueError("the II-M38 anchor admits only its matched truthful policy")
    claim, action = POLICIES[policy]
    # All entrants start low; inaccurate represents high at application.
    if claim=="truthful" and action=="compliant" and q(world["sanction"][claim],action)!=0:
        raise ValueError("M01 verified detection cannot punish a compliant truthful history")
    paths = list(apply(PathState(),world,claim))
    for t in range(2,H+1):
        paths=[child for p in paths for child in step(p,t,world,claim,action)]
    if sum((s.mass for s in paths),ZERO)!=ONE or any(s.cash<0 for s in paths):
        raise ValueError("probability mass or cash ledger")
    rows = [(s,outcomes(s,H)) for s in paths]
    total = {k:sum((s.mass*v[k] for s,v in rows),ZERO) for k in METRICS}
    if not total["E"] == total["K"]+total["FRESH"] or not total["E"] <= total["J"]:
        raise ValueError("employment identities")
    return (total,rows) if return_paths else total

def fmt(v):
    return f"{float(v):.12f}"

def run():
    output_dir=HERE/"m01-results"
    output_dir.mkdir(exist_ok=True)
    worlds=load_worlds()
    with (output_dir/"conditional-comparisons.csv").open("w",newline="") as f:
        writer=csv.writer(f,lineterminator="\n")
        writer.writerow(["world","horizon","policy",*METRICS,"delta_U","delta_joint","classification"])
        for name,world in worlds.items():
            for H in (3,6,9):
                base=evaluate(world,"truthful_compliant",H)
                for policy in POLICIES:
                    if name=="II_M38_anchor" and policy!="truthful_compliant":
                        continue
                    v=evaluate(world,policy,H)
                    du,dj=v["U"]-base["U"],v["joint"]-base["joint"]
                    label=("private_gain_joint_loss" if du>0 and dj<0 else
                           "private_gain_joint_nonloss" if du>0 else
                           "private_loss" if du<0 else "private_tie")
                    writer.writerow([name,H,policy,*[fmt(v[k]) for k in METRICS],fmt(du),fmt(dj),label])
    # Difference-in-differences across the 2x2 strategy factorization.
    with (output_dir/"factorial-contrasts.csv").open("w",newline="") as f:
        writer=csv.writer(f,lineterminator="\n")
        writer.writerow(["world","horizon","metric","claim_effect_compliant","claim_effect_hidden",
                         "hidden_effect_truthful","hidden_effect_inaccurate","interaction"])
        for name,w in worlds.items():
            if w.get("anchor_only"): continue
            for H in (3,6,9):
                a,b,c,d=[evaluate(w,p,H) for p in POLICIES]
                for k in ("U","firm","joint","E","high_skill"):
                    writer.writerow([name,H,k,*map(fmt,(b[k]-a[k],d[k]-c[k],c[k]-a[k],
                                        d[k]-b[k],d[k]-b[k]-c[k]+a[k]))])
    # Paired differences before any extrema, not differences of separate floors.
    with (output_dir/"paired-world-envelopes.csv").open("w",newline="") as f:
        writer=csv.writer(f,lineterminator="\n")
        writer.writerow(["horizon","policy","metric","minimum_paired_delta","maximum_paired_delta"])
        for H in (3,6,9):
            for p in list(POLICIES)[1:]:
                for k in ("U","firm","joint","E","high_skill"):
                    deltas=[evaluate(w,p,H)[k]-evaluate(w,"truthful_compliant",H)[k]
                            for w in worlds.values() if not w.get("anchor_only")]
                    writer.writerow([H,p,k,fmt(min(deltas)),fmt(max(deltas))])
    total, paths = evaluate(worlds["II_M38_anchor"],"truthful_compliant",3,True)
    with (output_dir/"II-M38-anchor-replay.csv").open("w",newline="") as f:
        w=csv.writer(f,lineterminator="\n")
        w.writerow(["path","probability","E","J","C","T","D","U"])
        for s,v in paths:
            w.writerow(["-".join(s.path),fmt(s.mass),*[fmt(v[k]) for k in ("E","J","C","T","D","U")]])

if __name__=="__main__":
    run()
