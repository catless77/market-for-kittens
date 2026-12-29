"""Exact rational convex geometry: cells are closures, open in relative interior."""
from fractions import Fraction as Q
from math import gcd,lcm
from itertools import combinations
Z=Q(0); O=Q(1); P=Q(6,5)
ORIGIN=(Z,Z); TRI=(ORIGIN,(P,Z),(P,P))

def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def cross(a,b):return a[0]*b[1]-a[1]*b[0]
def turn(a,b,c):return cross(sub(b,a),sub(c,a))
def aff(l,p):return l[0]+l[1]*p[0]+l[2]*p[1]
def plus(a,b):return tuple(x+y for x,y in zip(a,b))
def scale(a,k):return tuple(x*k for x in a)
def line(a,b):
    # Positive on the left of the oriented segment a->b.
    dx,dy=sub(b,a)
    return (dy*a[0]-dx*a[1],-dy,dx)
def canonical(l,oriented=False):
    d=lcm(*(Q(x).denominator for x in l))
    a=tuple(int(x*d) for x in l);g=gcd(*a)
    if not g:return a
    a=tuple(x//g for x in a)
    return a if oriented or next(x for x in a if x)>0 else tuple(-x for x in a)
def hull(pts):
    pts=sorted(set(pts))
    if len(pts)<3:return tuple(pts)
    def half(seq):
        out=[]
        for p in seq:
            while len(out)>1 and turn(out[-2],out[-1],p)<=0:out.pop()
            out.append(p)
        return out
    a=half(pts);b=half(reversed(pts))
    return tuple(a[:-1]+b[:-1])
def edges(poly):
    if len(poly)==1:return []
    if len(poly)==2:return [(poly[0],poly[1])]
    return list(zip(poly,poly[1:]+poly[:1]))
def clip(poly,l):
    if not poly:return ()
    vals=[aff(l,p) for p in poly]
    if min(vals)>=0:return poly
    if max(vals)<0:return ()
    out=[p for p,v in zip(poly,vals) if v>=0]
    for a,b in edges(poly):
        u,v=aff(l,a),aff(l,b)
        if u*v<0:
            s=u/(u-v);out.append(tuple(x+s*(y-x) for x,y in zip(a,b)))
    return hull(out)
def centroid(poly):
    n=len(poly)
    return tuple(sum(p[i] for p in poly)/n for i in (0,1))
def inside(poly,p,strict=True):
    if len(poly)==1:return p==poly[0]
    if len(poly)==2:
        a,b=poly
        if turn(a,b,p):return False
        return a<p<b if strict else a<=p<=b
    return all((turn(a,b,p)>0 if strict else turn(a,b,p)>=0) for a,b in edges(poly))
def intersect(poly,lines):
    # Pre-prune inequalities already satisfied throughout the starting cell.
    active=set()
    for l in lines:
        vs=[aff(l,p) for p in poly]
        if max(vs)<0:return ()
        if min(vs)<0:active.add(canonical(l,True))
    for l in sorted(active):
        poly=clip(poly,l)
        if not poly:break
    return poly
def feasible(cell,lines):
    poly=intersect(cell,lines)
    # A nonempty closed intersection can consist entirely of excluded edges.
    return poly if poly and inside(cell,centroid(poly)) else ()
def cells(lines):
    faces=[TRI];active=[]
    for l in sorted(set(canonical(z) for z in lines)):
        if not any(l):continue
        vals=[aff(l,p) for p in TRI]
        if not min(vals)<0<max(vals):continue
        active.append(l);new=[]
        for f in faces:
            vs=[aff(l,p) for p in f]
            if min(vs)<0<max(vs):
                a=clip(f,l);b=clip(f,scale(l,-1))
                assert len(a)>=3 and len(b)>=3
                new.extend((a,b))
            else:new.append(f)
        faces=new
    vertices=set(p for f in faces for p in f)
    es=set()
    for l in active+[line(a,b) for a,b in edges(TRI)]:
        pts=sorted(p for p in vertices if aff(l,p)==0)
        es.update(zip(pts,pts[1:]))
    return sorted([(p,) for p in vertices])+sorted(es)+sorted(faces)
def projection(cell,poly,ratio=True):
    """Project relative-interior cell intersection, retaining endpoint flags."""
    if not poly:return None
    if ratio:
        if ORIGIN==cell[0] and len(cell)==1:
            # At p=0, q has no effect; license cap applied by caller.
            return None
        vv=[p for p in poly if p[0]>0]
        if not vv:return None
        value=lambda p:p[1]/p[0]
    else:
        vv=list(poly);value=lambda p:p[0]
    lo=min(map(value,vv));hi=max(map(value,vv))
    def attained(q):
        pts=[p for p in vv if value(p)==q]
        if ratio and ORIGIN in poly:pts.append(ORIGIN)
        p=centroid(pts)
        return inside(cell,p) and (not ratio or p[0]>0)
    return lo,hi,attained(lo),attained(hi)
def unions(intervals):
    out=[]
    for a,b,lc,hc in sorted(intervals,key=lambda z:(z[0],not z[2],z[1],not z[3])):
        if out and (a<out[-1][1] or a==out[-1][1] and (lc or out[-1][3])):
            u,v,cl,ch=out[-1]
            out[-1]=(u,max(v,b),cl or (a==u and lc),(hc if b>v else ch if b<v else ch or hc))
        else:out.append((a,b,lc,hc))
    return out
def interval_text(u):
    return ";".join(("[" if lc else "(")+str(a)+","+str(b)+("]" if hc else ")") for a,b,lc,hc in u)
def poly_text(poly):
    return ";".join(str(a)+":"+str(b) for a,b in poly)
def parse_poly(s):
    return tuple(tuple(map(Q,z.split(":"))) for z in s.split(";")) if s else ()
def parse_union(s):
    return [(Q(z[1:-1].split(",")[0]),Q(z[1:-1].split(",")[1]),z[0]=="[",z[-1]=="]") for z in s.split(";")] if s else []
