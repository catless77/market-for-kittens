"""Exact one-dimensional arrangement and robust participation intersection.
No continuous strategy or general equilibrium claim."""
from dataclasses import dataclass
from fractions import Fraction as Q
from itertools import product
from model import Aff,ROLES,ZERO,ONE
MAX_POOL=Q(6,5)
TRANSFER_CAP=Q(1,5)

@dataclass(frozen=True)
class Interval:
    lo:Q
    hi:Q
    lc:bool=True
    hc:bool=True
    def valid(self):return self.lo<self.hi or self.lo==self.hi and self.lc and self.hc
    def witness(self):
        if not self.valid():raise ValueError("empty")
        return self.lo if self.lc else (self.lo+self.hi)/2
    def contains(self,p):return (p>self.lo or p==self.lo and self.lc) and (p<self.hi or p==self.hi and self.hc)

def constrain(z,line):
    """Intersect with affine weak inequality line(p)>=0, exact endpoints."""
    if z is None:return None
    if not line.b:return z if line.a>=0 else None
    r=-line.a/line.b
    if line.b>0:
        q=Interval(r,z.hi,True,z.hc) if r>z.lo else z
    else:q=Interval(z.lo,r,z.lc,True) if r<z.hi else z
    return q if q.valid() else None

def diffs(game):
    for (a,b),z in game.items():
        for c in ROLES:
            if c!=a:yield z.a-game[c,b].a
            if c!=b:yield z.b-game[a,c].b

def pure(game,p):
    if set(game)!=set(product(ROLES,repeat=2)):raise ValueError("incomplete game")
    return tuple((a,b) for a,b in product(ROLES,repeat=2) if
        all(game[a,b].a.at(p)>=game[c,b].a.at(p) for c in ROLES) and
        all(game[a,b].b.at(p)>=game[a,c].b.at(p) for c in ROLES))

def cells(games):
    pts={ZERO,MAX_POOL}
    for game in games:
        for l in diffs(game):
            if l.b:
                root=-l.a/l.b
                if ZERO<root<MAX_POOL:pts.add(root)
    p=sorted(pts)
    for i,z in enumerate(p):
        yield Interval(z,z)
        if i+1<len(p):yield Interval(z,p[i+1],False,False)

def participation(z,lower,upper):
    """exists a single k in [0,CAP] with all worker and firm constraints.
    k is an unconditional symmetric firm-to-worker transfer per worker."""
    lower=set(lower)|{Aff()};upper=set(upper)|{Aff(TRANSFER_CAP)}
    # Every lower bound must be <= every upper bound. This is equivalent
    # to max lower <= min upper, including at ties and isolated points.
    for l in sorted(lower,key=lambda x:(x.a,x.b)):
        for u in sorted(upper,key=lambda x:(x.a,x.b)):
            z=constrain(z,u-l)
            if z is None:return None
    return z

def transfer_bounds(p,lower,upper):
    return max([ZERO,*[l.at(p) for l in lower]]),min([TRANSFER_CAP,*[u.at(p) for u in upper]])

def analyze(cell,scenarios,false_cap,require_productive=True):
    """Scenarios: (name,game,worker floor,firm floor); retain every pure response."""
    probe=(cell.lo+cell.hi)/2;lower=[];upper=[];allz=[];status="FEASIBLE"
    responses=[]
    for name,g,ur,fr in scenarios:
        r=pure(g,probe);responses.append((name,r))
        if not r:status="UNRESOLVED_NO_PURE";continue
        for k in r:
            z=g[k];allz.append((name,k,z,ur,fr))
            lower.extend((Aff(ur)-z.a,Aff(ur)-z.b))
            upper.append((z.firm-Aff(fr)).scale(Q(1,2)))
    if status=="FEASIBLE":
        if any(z.harm for _,_,z,_,_ in allz):status="HARM_RESPONSE"
        elif require_productive and any(not z.productive for _,_,z,_,_ in allz):status="NONPRODUCTIVE_RESPONSE"
        elif any(z.false>false_cap for _,_,z,_,_ in allz):status="FALSE_DISCIPLINE_CAP"
    if status!="FEASIBLE":return status,None,None,responses
    q=participation(cell,lower,upper)
    if q is None:return "PARTICIPATION",None,None,responses
    p=q.witness();k,h=transfer_bounds(p,lower,upper)
    if k>h or not q.contains(p):raise ValueError("invalid feasibility witness")
    # Assert all constituent constraints independently at the chosen point.
    wm=min(min(z.a.at(p),z.b.at(p))+k-ur for _,_,z,ur,_ in allz)
    fm=min(z.firm.at(p)-2*k-fr for _,_,z,_,fr in allz)
    jm=min(z.joint.at(p)-2*ur-fr for _,_,z,ur,fr in allz)
    if min(wm,fm)<0:raise ValueError("participation witness violated")
    return status,q,(p,k,h,wm,fm,jm,max(z.false for _,_,z,_,_ in allz),all(z.cooperative for _,_,z,_,_ in allz)),responses
