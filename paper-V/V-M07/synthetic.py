"""M07: exact plug-in completion bounds, SYNTHETIC ONLY; no external data input."""
from collections import defaultdict
from fractions import Fraction as F
from itertools import product
from math import ceil, sqrt
from statistics import NormalDist

POLICIES = ("NEVER", "ALWAYS", "PLUS", "MINUS")
STATES = {"PASS", "PLANNED", "UNVERIFIED", "FAIL", "NOT_REACHED"}

def admit(states):
    if len(states) != 6 or any(v not in STATES for v in states):
        raise ValueError("invalid gate roster")
    return all(v == "PASS" for v in states)

def fixtures():
    def block(b, rows):
        return [(b, s, a, n, m, y) for s, a, n, m, y in rows]
    return {
        "heterogeneous": block("B",[(0,0,100,100,40),(0,1,100,100,20),
                                    (1,0,100,100,20),(1,1,100,100,60)]),
        "homogeneous": block("B",[(0,0,100,100,30),(0,1,100,100,40),
                                  (1,0,100,100,30),(1,1,100,100,40)]),
        "missing": block("B",[(0,0,100,70,28),(0,1,100,70,14),
                              (1,0,100,70,14),(1,1,100,70,42)]),
        # Different block sizes, arm allocation ratios, signal prevalence.
        "stratified": block("A",[(0,0,40,38,12),(0,1,40,39,20),
                                 (1,0,60,55,14),(1,1,60,56,35)]) +
                      block("B",[(0,0,75,60,24),(0,1,25,20,6),
                                 (1,0,75,70,32),(1,1,25,23,11)]),
        # PLUS = ALWAYS = NEVER = 0, not strict. With c=.10 and d=.02,
        # delta_1=.14, delta_0=.06, p=.5.
        "tie": block("B",[(0,0,100,100,30),(0,1,100,100,36),
                          (1,0,100,100,30),(1,1,100,100,44)])
    }

def check_cells(rows):
    cells = {}
    blocks = set()
    for b,s,a,n,m,y in rows:
        k = b,s,a
        if not isinstance(b,str) or not b or any(type(v) is not int for v in (s,a,n,m,y)):
            raise ValueError("invalid types")
        if s not in (0,1) or a not in (0,1) or not (0 <= y <= m <= n) or n < 25 or m < 20:
            raise ValueError("invalid cell or operational support")
        if k in cells:
            raise ValueError("duplicate cell")
        cells[k] = (n,m,y)
        blocks.add(b)
    if not blocks or set(cells) != set(product(blocks,(0,1),(0,1))):
        raise ValueError("missing block-signal-arm cell")
    return cells, sorted(blocks)

def payoffs(d0,d1,p,c,d):
    delta = (1-p)*d0+p*d1
    return dict(zip(POLICIES, (F(0),delta-c,p*(d1-c)-d,(1-p)*(d0-c)-d)))

def certificate(lo,hi,p,c,d):
    return {
      "PLUS_uniform": p*(lo[1]-c)-d > 0 and (1-p)*(c-hi[0])-d > 0,
      "PLUS_possible": p*(hi[1]-c)-d > 0 and (1-p)*(c-lo[0])-d > 0,
      "MINUS_uniform": (1-p)*(lo[0]-c)-d > 0 and p*(c-hi[1])-d > 0,
      "MINUS_possible": (1-p)*(hi[0]-c)-d > 0 and p*(c-lo[1])-d > 0,
    }

def solve(rows,c=F(1,10),d=F(1,50)):
    if c < 0 or d < 0:
        raise ValueError("negative cost")
    cells, blocks = check_cells(rows)
    mass = {s:sum(cells[b,s,a][0] for b in blocks for a in (0,1)) for s in (0,1)}
    p = F(mass[1],sum(mass.values()))
    arm_bounds = {}
    weights = {}
    for s,a in product((0,1),(0,1)):
        lo,hi = F(0),F(0)
        for b in blocks:
            n,m,y = cells[b,s,a]
            w = F(sum(cells[b,s,t][0] for t in (0,1)), mass[s])
            weights[b,s] = w
            lo += w*F(y,n)
            hi += w*F(y+n-m,n)
        arm_bounds[s,a] = (lo,hi)
    lo = {s:arm_bounds[s,1][0]-arm_bounds[s,0][1] for s in (0,1)}
    hi = {s:arm_bounds[s,1][1]-arm_bounds[s,0][0] for s in (0,1)}
    corners = [payoffs(d0,d1,p,c,d) for d0,d1 in product((lo[0],hi[0]),(lo[1],hi[1]))]
    minimum = {k:min(v[k] for v in corners) for k in POLICIES}
    maximum = {k:max(v[k] for v in corners) for k in POLICIES}
    regret = {k:max(max(v.values())-v[k] for v in corners) for k in POLICIES}
    return dict(p=p,lo=lo,hi=hi,arms=arm_bounds,weights=weights,
                delta_lo=(1-p)*lo[0]+p*lo[1],delta_hi=(1-p)*hi[0]+p*hi[1],
                x_lo=p*lo[1],x_hi=p*hi[1],
                min=minimum,max=maximum,regret=regret,
                maximin="|".join(k for k in POLICIES if minimum[k]==max(minimum.values())),
                minimax="|".join(k for k in POLICIES if regret[k]==min(regret.values())),
                **certificate(lo,hi,p,c,d))

Z = NormalDist().inv_cdf(.975)+NormalDist().inv_cdf(.8)
def required_n(p,h,r):
    if not (0<p<1 and 0<h<=1 and 0<r<=1):
        raise ValueError("planning input outside domain")
    n=ceil(Z**2/(p*(1-p)*h**2))
    return n, ceil(n/r)

def mde(n,p):
    return Z/sqrt(n*p*(1-p))
