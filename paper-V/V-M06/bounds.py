"""Finite exact-arithmetic aggregate decision model; no participant data."""
from fractions import Fraction as F
import csv
from pathlib import Path
from itertools import product

ZERO, ONE = F(0), F(1)
POLICIES = ("NEVER", "ALWAYS", "PLUS", "MINUS")
MODES = ("unrestricted", "oriented", "monotone", "monotone_oriented")
def asprob(v):
    v=F(v)
    if not ZERO <= v <= ONE: raise ValueError("not a probability")
    return v

def response_bounds(p0,p1):
    p0,p1=map(asprob,(p0,p1))
    delta=p1-p0
    lo,hi=max(ZERO,delta),min(p1,ONE-p0)
    return lo,hi,lo-delta,hi-delta

def xbounds(p0,p1,s,mode):
    p0,p1,s=map(asprob,(p0,p1,s))
    if mode not in MODES: raise ValueError("unknown mode")
    delta=p1-p0
    if mode.startswith("monotone"):
        if delta<0: raise ValueError("monotonicity infeasible")
        lo,hi=max(ZERO,delta+s-ONE),min(delta,s)
    else:
        lo=max(ZERO,p1+s-ONE)-min(p0,s)
        hi=min(p1,s)-max(ZERO,p0+s-ONE)
    if mode.endswith("oriented"):
        lo=max(lo,s*delta)
    assert lo<=s*delta<=hi
    return lo,hi

def values(delta,s,c,d,x):
    return (ZERO,delta-c,x-c*s-d,delta-x-c*(ONE-s)-d)

def analyze(p0,p1,s,c,d,mode):
    p0,p1,s=map(asprob,(p0,p1,s))
    c,d=F(c),F(d)
    if min(c,d)<0: raise ValueError("negative cost")
    delta=p1-p0
    lo,hi=xbounds(p0,p1,s,mode)
    immediate=max(ZERO,delta-c)
    # Free signal policy, then subtract compulsory measurement fee.
    emax=max(max(values(delta,s,c,ZERO,x)) for x in (lo,hi))-immediate
    endpoints=[values(delta,s,c,d,x) for x in (lo,hi)]
    worst=[min(a,b) for a,b in zip(*endpoints)]
    best=[max(a,b) for a,b in zip(*endpoints)]
    regret=[max(max(v)-v[i] for v in endpoints) for i in range(4)]
    mm=max(worst); mr=min(regret)
    picks=lambda vals,target:"|".join(p for p,v in zip(POLICIES,vals) if v==target)
    out={"p0":p0,"p1":p1,"delta":delta,"s":s,"c":c,"d":d,"variant":mode,
         "x_lo":lo,"x_hi":hi,"immediate":immediate,"gross_lo":ZERO,"gross_hi":emax,
         "net_lo":-d,"net_hi":emax-d,"possible_strict_gain":int(emax>d),
         "uniform_strict_gain":0,"plus_threshold":c*s+d+immediate,
         "maximin":mm,"maximin_policy":picks(worst,mm),"minimax_regret":mr,
         "minimax_policy":picks(regret,mr)}
    for i,name in enumerate(POLICIES):
        out.update({name+"_worst":worst[i],name+"_best":best[i],name+"_max_regret":regret[i]})
    assert mm==immediate
    return out

def witness(p0,p1,s,mode,target):
    """Explicit attainable 8-cell distribution at x boundary or independence."""
    p0,p1,s=map(asprob,(p0,p1,s)); delta=p1-p0
    lo,hi=xbounds(p0,p1,s,mode)
    x={"low":lo,"high":hi,"independent":s*delta}[target]
    # Allocate marginal successes for S=1; choose feasible intersection given x.
    if target=="independent":
        u0,u1=s*p0,s*p1
    elif mode.startswith("monotone"):
        # In + stratum, D=1 mass x; common-success pool allocation u0.
        u0=max(ZERO,p0-(ONE-s-(delta-x)))
        u1=u0+x
    else:
        u0=max(ZERO,p0+s-ONE,max(ZERO,p1+s-ONE)-x)
        u1=u0+x
    rows=[]
    for sig,mass,a,b in [(1,s,u0,u1),(0,ONE-s,p0-u0,p1-u1)]:
        assert ZERO<=a<=mass and ZERO<=b<=mass
        both=a if mode.startswith("monotone") else (a*b/mass if mass else ZERO)
        for y0,y1,pr in [(0,0,mass-a-b+both),(0,1,b-both),(1,0,a-both),(1,1,both)]:
            assert pr>=0
            rows.append((sig,y0,y1,pr))
    assert sum(r[3] for r in rows)==ONE
    assert sum(r[3]*r[1] for r in rows)==p0 and sum(r[3]*r[2] for r in rows)==p1
    assert sum(r[3]*r[0] for r in rows)==s
    assert sum(r[3]*r[0]*(r[2]-r[1]) for r in rows)==x
    return rows

def cases(path):
    with open(path,newline="") as fp:
        rows={r["source_id"]:r for r in csv.DictReader(fp)}
    ps,wb=rows["PS"],rows["WB"]
    p0,p1=F(ps["control_mean"]),F(ps["offer_mean"])
    assert p1-p0==F(ps["itt"])
    w0,itt,se=F(wb["control_mean"]),F(wb["itt"]),F(wb["se"])
    assert not wb["offer_mean"] and itt!=F(wb["late"])
    out=[("PS_point","PS","reported_pair",p0,p1),("WB_point","WB","constructed_ITT_pair",w0,w0+itt)]
    for i,j in product((-1,0,1),repeat=2):
        out.append((f"PS_stress_{i:+d}_{j:+d}","PS","hypothetical_marginal_shifts",p0+F(".05")*i,p1+F(".05")*j))
    for k in (-1,0,1):
        out.append((f"WB_stress_{k:+d}","WB","fixed_control_scalar_ITT_stress",w0,w0+itt+k*F("1.96")*se))
    return out
