"""Exact-rational vertical arrangement and certified continuous optimization.
Response cells are relative interiors of their closures, not closed polygons.
All fees and comparisons are rational; no floating-point tolerance."""
from pathlib import Path
from fractions import Fraction as Q
from itertools import combinations
from collections import defaultdict
import csv,json,sys
HERE=Path(__file__).resolve().parent
REF=HERE/"inputs/m09-reference"
sys.path.insert(0,str(REF))
import model9 as n
m=n.m
import geometry as g
Z=Q(0);O=Q(1);P=Q(6,5);B=Q(3,4);K=Q(7,8);CAP=Q(1,5)
TRI=((Z,Z),(P,B*P),(P,P))
ZERO=(Z,Z,Z)
def cfg():return json.loads((HERE/"inputs/design.json").read_text())
def aff(l,x):return g.aff(l,x)
def sub(a,b):return g.sub(a,b)
def scale(a,s):return g.scale(a,s)
def yval(l,p):return l[0]+l[1]*p
def ysub(l,ym):return l[0]+l[2]*ym[0],l[1]+l[2]*ym[1],Z
def pures(game):
    out={}
    for (a,b),z in game.items():
        lines=[sub(z.a,game[c,b].a) for c in m.ROLES]+[sub(z.b,game[a,c].b) for c in m.ROLES]
        poly=g.intersect(TRI,lines)
        if poly:out[a,b]=poly
    return out
def polygon(l,r,lo,hi):
    return g.hull([(p,yval(y,p)) for p in (l,r) for y in (lo,hi)])
def decompose(games,cap):
    # Cost-scale changes do not affect workers' best responses.
    unique={}
    per={}
    for s,game in games.items():
        ctx=s.rsplit("/",1)[0]
        if ctx not in unique:unique[ctx]=pures(game)
        per[s]=unique[ctx]
    polys=[p for d in unique.values() for p in d.values()]
    marks={Z,P};segs={(Z,P,Z,B),(Z,P,Z,K),(Z,P,Z,O)}
    for poly in polys:
        marks.update(p[0] for p in poly)
        for a,b in g.edges(poly):
            if a[0]==b[0]:continue
            slope=(b[1]-a[1])/(b[0]-a[0])
            segs.add((min(a[0],b[0]),max(a[0],b[0]),a[1]-a[0]*slope,slope))
    for (l,r,a,b),(u,v,c,d) in combinations(sorted(segs),2):
        if b!=d:
            q=(c-a)/(b-d)
            if max(l,u)<q<min(r,v):marks.add(q)
    xs=sorted(marks);strips=[]
    for i,x in enumerate(xs):
        strips.append((x,x))
        if i+1<len(xs):strips.append((x,xs[i+1]))
    rows=[]
    for l,r in strips:
        pm=(l+r)/2
        if l==r:
            ys={yval((a,b),pm) for u,v,a,b in segs if u<=pm<=v}
            ys.update(y for poly in polys for p,y in poly if p==pm)
            bounds=[(y,Z) for y in sorted(ys)]
        else:
            bounds=sorted({(a,b) for u,v,a,b in segs if u<pm<v},key=lambda z:yval(z,pm))
            assert len({yval(z,pm) for z in bounds})==len(bounds)
        assert yval(bounds[0],pm)==B*pm and yval(bounds[-1],pm)==pm
        ycells=[]
        for i,b in enumerate(bounds):
            ycells.append((b,b))
            if i+1<len(bounds):ycells.append((b,bounds[i+1]))
        local=[]
        for lo,hi in ycells:
            sample=(pm,(yval(lo,pm)+yval(hi,pm))/2)
            cell=polygon(l,r,lo,hi)
            rr={s:tuple(sorted(ab for ab,p in pp.items() if g.inside(p,sample,False))) for s,pp in per.items()}
            local.append(dict(l=l,r=r,lo=lo,hi=hi,cell=cell,rr=rr,status=n.classify(rr,games,cap)))
        # Every response above the floor, including singletons. Store worker deficit
        # on variable current floor and all fixed (affine-in-p) later endpoints.
        future=set();seen=set();bad=set()
        for row in reversed(local):
            if row["status"]!="SCREEN_PASS":bad.add(row["status"])
            here={(s,ab) for s,rs in row["rr"].items() for ab in rs}
            seen|=here
            defs={(z.uf-w[0],-w[1],-w[2]) for s,ab in here for z in [games[s][ab]] for w in (z.a,z.b)}
            lower={ZERO,*future,*defs,*[ysub(x,row["hi"]) for x in defs]}
            zs=[games[s][ab] for s,ab in sorted(seen)]
            st=next((x for x in ("UNRESOLVED_NO_PURE","HARM_RESPONSE","NONPRODUCTIVE_RESPONSE","FALSE_DISCIPLINE_CAP") if x in bad),"SCREEN_PASS")
            row.update(suffix=st,coop=bool(zs) and all(z.coop for z in zs),error=max((z.error for z in zs),default=Z),lower=tuple(sorted(lower)),zs=zs)
            future.update(ysub(x,y) for x in defs for y in (row["lo"],row["hi"]))
        rows.extend(local)
    return rows
def ranges(poly):
    l=min(p for p,y in poly);r=max(p for p,y in poly)
    vals=[y/p for p,y in poly if p>0]
    return l,r,min(vals,default=B),max(vals,default=B)
def fees(tech,poly,root_q):
    _,r,lo,hi=ranges(poly)
    if r==0:return ZERO,ZERO
    a,b=n.fee_line(tech,root_q)
    # qlower=lo+(y-lo*p)/r; qupper=hi+(y-hi*p)/r.
    # qlower <= y/p <= qupper for every p>0. Also valid limits at p=0.
    return (a+b*lo,-b*lo/r,b/r),(a+b*hi,-b*hi/r,b/r)
def prune(lines,poly,high=False):
    """Deduplicate identical slopes; safely remove lines dominated by a chosen
    envelope line on all vertices (not a necessary optimization)."""
    by={}
    for a,b,c in lines:
        if (b,c) not in by or (a>by[b,c] if high else a<by[b,c]):by[b,c]=a
    ls=sorted((a,b,c) for (b,c),a in by.items())
    if len(ls)<2:return ls
    center=g.centroid(poly)
    best=(max if high else min)(ls,key=lambda l:aff(l,center))
    bv=[aff(best,p) for p in poly]
    return [l for l in ls if l==best or not all((v>=aff(l,p) if high else v<=aff(l,p)) for p,v in zip(poly,bv))]
def lines(row,poly,fee,obj):
    lower=prune(row["lower"],poly,True)
    # Physical firm and joint surplus; fee per discounted pair-slot.
    f=prune([sub((z.f[0]-z.ff,-z.d,Z),scale(fee,z.d)) for z in row["zs"]],poly)
    j=prune([sub((z.j-2*z.uf-z.ff,Z,Z),scale(fee,z.d)) for z in row["zs"]],poly)
    firm=prune([sub(x,scale(l,2)) for x in f for l in lower],poly)
    caps=[sub((CAP,Z,Z),l) for l in lower]
    return caps,firm,j,firm if obj=="firm" else j
def threshold(poly,root,ls,target,obj):
    cap,firm,j,ol=ls
    constraints=cap+([] if obj=="firm" else firm)+[sub(x,(target,Z,Z)) for x in ol]
    q=g.intersect(poly,constraints)
    return q if q and g.inside(root,g.centroid(q)) else ()
def exact_margins(row,tech,xy):
    p,y=xy;q=y/p if p else B
    fee=n.fee(tech,q)
    k=max(aff(l,xy) for l in row["lower"])
    firm=min(z.f[0]-z.ff-p*z.d-fee*z.d-2*k for z in row["zs"])
    joint=min(z.j-2*z.uf-z.ff-fee*z.d for z in row["zs"])
    return k,firm,joint
def candidates(poly,root):
    center=g.centroid(poly)
    out=[center]
    for v in poly:
        out.append(v if g.inside(root,v) else tuple((1023*a+b)/1024 for a,b in zip(v,center)))
    return sorted(set(out))
def split(poly):
    l,r,lo,hi=ranges(poly)
    if r==l and hi==lo:return None,None
    if r>l and (hi==lo or (r-l)/r>=hi-lo):
        mid=(l+r)/2;line=(-mid,O,Z)
    else:
        mid=(lo+hi)/2;line=(Z,-mid,O)
    a=g.clip(poly,scale(line,-1));b=g.clip(poly,line)
    if not a or not b or a==poly or b==poly:return None,None
    return a,b
def grid_floor(v):
    # Exact downward rounding compresses proof thresholds; never raises a bound.
    return Q(v*10**9//1,10**9)
def optimize_root(row,tech,obj,incumbent,tol,maxdepth,maxnodes,improve):
    """Prove upper via independently replayable exact relaxed threshold leaves.
    A target at an excluded boundary does not give a feasible witness.
    Returns (updated incumbent, leaves, number nodes, residual bound)."""
    root=row["cell"];p,y=g.centroid(root);rq=y/p if p else B
    stack=[("",root)];leaves=[];nodes=0;residual=None
    while stack:
        path,poly=stack.pop();nodes+=1
        target=grid_floor(incumbent+tol)
        flo,fhi=fees(tech,poly,rq)
        outer=lines(row,poly,flo,obj)
        qp=threshold(poly,root,outer,target,obj)
        if not qp:
            leaves.append((path,"BOUND",target));continue
        # Try rational feasible points from the optimistic intersection.
        # Also approximate its optimum using exact threshold bisection.
        upper=min(max(aff(l,v) for v in poly) for l in outer[3])
        low=target;bestpoly=qp
        for _ in range(5):
            if upper-low<=tol/4:break
            mid=grid_floor((low+upper)/2)
            q2=threshold(poly,root,outer,mid,obj)
            if q2:low=mid;bestpoly=q2
            else:upper=mid
        for pp in (bestpoly,qp):
            for xy in candidates(pp,root):
                if not g.inside(root,xy):continue
                k,f,j=exact_margins(row,tech,xy)
                value=f if obj=="firm" else j
                if Z<=k<=CAP and f>=Z and value>incumbent:
                    incumbent=value;improve(xy,k,f,j)
        # Inner affine relaxation can find truly feasible points missed at a
        # curved participation boundary; its fee upper bounds real expenditure.
        if incumbent+tol<=upper:
            inner=lines(row,poly,fhi,obj)
            q2=threshold(poly,root,inner,grid_floor(incumbent+tol),obj)
            if q2:
                for xy in candidates(q2,root):
                    if not g.inside(root,xy):continue
                    k,f,j=exact_margins(row,tech,xy);value=f if obj=="firm" else j
                    if Z<=k<=CAP and f>=Z and value>incumbent:
                        incumbent=value;improve(xy,k,f,j)
        target=grid_floor(incumbent+tol)
        if not threshold(poly,root,outer,target,obj):
            leaves.append((path,"BOUND",target));continue
        a,b=split(poly)
        if a is None or len(path)>=maxdepth or nodes>=maxnodes:
            # Honest residual: a simple, valid upper bound on the closure.
            ceiling=max(target,min(max(aff(l,v) for v in poly) for l in outer[3]))
            leaves.append((path,"RESIDUAL",ceiling))
            residual=ceiling if residual is None else max(residual,ceiling)
            continue
        stack.append((path+"1",b));stack.append((path+"0",a))
    return incumbent,leaves,nodes,residual
def dual_threshold(poly,root,ls,ft,jt):
    cap,firm,joint,_=ls
    constraints=cap+[sub(l,(ft,Z,Z)) for l in firm]+[sub(l,(jt,Z,Z)) for l in joint]
    q=g.intersect(poly,constraints)
    return q if q and g.inside(root,g.centroid(q)) else ()
def conflict_root(row,tech,ft,jt,maxdepth,maxnodes):
    """Cover the root; exclude simultaneous firm and joint near-optimality."""
    root=row["cell"];p,y=g.centroid(root);rq=y/p if p else B
    stack=[("",root)];leaves=[];nodes=0
    while stack:
        path,poly=stack.pop();nodes+=1
        flo,_=fees(tech,poly,rq);ls=lines(row,poly,flo,"firm")
        q=dual_threshold(poly,root,ls,ft,jt)
        if not q:
            leaves.append((path,"EXCLUDED","","",""));continue
        witnessed=False
        for xy in candidates(q,root):
            if not g.inside(root,xy):continue
            k,f,j=exact_margins(row,tech,xy)
            if Z<=k<=CAP and f>=ft and j>=jt:
                leaves.append((path,"COMMON_WITNESS",xy[0],xy[1],k));witnessed=True;break
        if witnessed:continue
        a,b=split(poly)
        if a is None or len(path)>=maxdepth or nodes>=maxnodes:
            leaves.append((path,"RESIDUAL","","",""));continue
        stack.append((path+"1",b));stack.append((path+"0",a))
    return leaves,nodes
