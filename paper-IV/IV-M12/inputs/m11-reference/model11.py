"""Epsilon-constraint frontier, exact rational M10 geometry and fees.
The new solver treats both objectives as independent lower-bound constraints.
No numerical search point is accepted without the exact real fee and margins."""
from pathlib import Path
from fractions import Fraction as Q
import json,sys
HERE=Path(__file__).resolve().parent
REF=HERE/"inputs/m10-reference"
sys.path.insert(0,str(REF))
import model10 as m
Z=m.Z;O=m.O;B=m.B;P=m.P;CAP=m.CAP
def cfg():return json.loads((HERE/"inputs/design.json").read_text())
def demanded(obj,floor,target):
    """Fixed floor is on the other objective; target is on optimized objective."""
    assert obj in ("firm","joint") and floor>=0 and target>=0
    return (floor,target) if obj=="joint" else (target,floor)
def threshold(poly,root,ls,obj,floor,target):
    ft,jt=demanded(obj,floor,target)
    return m.dual_threshold(poly,root,ls,ft,jt)
def valid(k,f,j,obj,floor):
    return Z<=k<=CAP and f>=Z and j>=Z and (f if obj=="joint" else j)>=floor
def value(f,j,obj):return j if obj=="joint" else f
def optimize_root(row,tech,obj,floor,incumbent,tol,maxdepth,maxnodes,improve):
    """Global proof on a single relative-interior M10 floor cell.
    Every leaf excludes the simultaneous fixed-floor/optimized threshold
    or returns an explicit conservative residual upper bound.
    """
    assert floor>=Z and incumbent>=Z
    root=row["cell"];p,y=m.g.centroid(root);rq=y/p if p else B
    stack=[("",root)];leaves=[];nodes=0
    while stack:
        path,poly=stack.pop();nodes+=1
        target=m.grid_floor(incumbent+tol)
        flo,fhi=m.fees(tech,poly,rq)
        outer=m.lines(row,poly,flo,obj)
        qp=threshold(poly,root,outer,obj,floor,target)
        if not qp:
            leaves.append((path,"BOUND",target));continue
        hi=min(max(m.aff(l,v) for v in poly) for l in outer[3])
        low=target;bestpoly=qp
        for _ in range(6):
            if hi-low<=tol/4:break
            mid=m.grid_floor((low+hi)/2)
            q2=threshold(poly,root,outer,obj,floor,mid)
            if q2:low=mid;bestpoly=q2
            else:hi=mid
        for pp in (bestpoly,qp):
            for xy in m.candidates(pp,root):
                if not m.g.inside(root,xy):continue
                k,f,j=m.exact_margins(row,tech,xy)
                if valid(k,f,j,obj,floor) and value(f,j,obj)>incumbent:
                    incumbent=value(f,j,obj);improve(xy,k,f,j)
        # A conservative fee envelope supplies feasible contracts even if the
        # optimistic clipping vertex violates the fixed objective floor.
        target=m.grid_floor(incumbent+tol)
        if target<=hi:
            inner=m.lines(row,poly,fhi,obj)
            q2=threshold(poly,root,inner,obj,floor,target)
            if q2:
                for xy in m.candidates(q2,root):
                    if not m.g.inside(root,xy):continue
                    k,f,j=m.exact_margins(row,tech,xy)
                    if valid(k,f,j,obj,floor) and value(f,j,obj)>incumbent:
                        incumbent=value(f,j,obj);improve(xy,k,f,j)
        target=m.grid_floor(incumbent+tol)
        if not threshold(poly,root,outer,obj,floor,target):
            leaves.append((path,"BOUND",target));continue
        a,b=m.split(poly)
        if a is None or len(path)>=maxdepth or nodes>=maxnodes:
            ceiling=max(target,min(max(m.aff(l,v) for v in poly) for l in outer[3]))
            leaves.append((path,"RESIDUAL",ceiling));continue
        stack.append((path+"1",b));stack.append((path+"0",a))
    return incumbent,leaves,nodes
def levels(ratios,anchor,upper):
    """Common floor for both screens. Ratio points guarantee at least the
    specified share of each screen's true supremum. Anchor is the highest
    M10-shared proven feasible lower bound, not an asserted exact optimum."""
    assert 0<anchor<=upper
    points=[(str(Q(x)),Q(x)*upper) for x in ratios]
    assert points and points[0]==("0",Z) and all(0<=v<anchor for _,v in points)
    assert all(points[i][1]<points[i+1][1] for i in range(len(points)-1))
    return points+[("anchor",anchor)]
def feasible_seed(candidates,obj,floor,screen):
    eligible=[r for r in candidates if valid(Q(r["signing"]),Q(r["firm_margin"]),Q(r["joint_margin"]),obj,floor) and (screen=="productive" or int(r["all_cooperate"]))]
    assert eligible,"M10 anchor is required to seed every declared floor"
    return max(eligible,key=lambda z:(Q(z[obj+"_margin"]),Q(z[("joint" if obj=="firm" else "firm")+"_margin"])))
def band(lo,hi):
    """Monotonicity envelope of the optimal value between adjacent floors.
    Higher floor's feasible lower bound and lower floor's proven upper bound."""
    assert Q(lo["floor"])<Q(hi["floor"])
    lb=Q(hi["lower"]);ub=Q(lo["upper"])
    assert lb<=ub
    return lb,ub
