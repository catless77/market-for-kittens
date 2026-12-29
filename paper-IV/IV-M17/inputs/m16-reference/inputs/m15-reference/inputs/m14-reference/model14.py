"""Robust delivered team rate and quality, exact rational necessary sets.
Contract (p,s,q0,k); nature chooses r in clipped [s-d,s+d], q in [q0,1].
The larger productive screen is used for upper bounds and the narrower
cooperative screen for independently checkable full-rectangle witnesses.
"""
from pathlib import Path
from fractions import Fraction as Q
from functools import lru_cache
import sys,json
HERE=Path(__file__).resolve().parent
REF=HERE/'inputs/m13-reference'
_sys_path=sys.path[:]
sys.path.insert(0,str(REF))
import model13 as x
sys.path[:]=_sys_path
Z,O,B,P,T,K=x.Z,x.O,x.B,x.P,x.T,x.K
g=x.g;n=x.n;CC=x.CC;ZERO=x.ZERO;BOX=x.BOX
def cfg():return json.loads((HERE/'inputs/design.json').read_text())
read=x.read;groups=x.groups;techs=x.techs;setup=x.setup;qcap=x.qcap
sub=x.sub;scale=x.scale;plus=x.plus;eligible=x.eligible
def pieces(d):
    assert Z<=d<T/2
    if not d:return (('middle',Z,T,(Z,O),(Z,O)),)
    return (('left',Z,d,(Z,Z),(d,O)),('middle',d,T-d,(-d,O),(d,O)),('right',T-d,T,(-d,O),(T,Z)))
def delivered(s,d):return max(Z,s-d),min(T,s+d)
def domain(piece):
    _,l,h,_,_=piece
    return tuple(dict.fromkeys(((Z,l),(P,l),(P,h),(Z,h))))
def subst(l,r):
    # l is affine in pool and actual rate; r is affine in nominal rate.
    a,b,c=l;u,v=r
    return a+c*u,b,c*v
def eliminate_rate(ls,lower,upper):
    """Eliminate actual r from [affine lower(s), affine upper(s)] and
    a+b*p+c*r>=0. Output is affine in (p,s)."""
    ll=[(lower[0],Z,lower[1])];uu=[(upper[0],Z,upper[1])];vert=[]
    for a,b,c in ls:
        if c==0:vert.append((a,b,Z))
        elif c>0:ll.append((-a/c,-b/c,Z))
        else:uu.append((-a/c,-b/c,Z))
    return tuple(sorted(set([*vert,*[sub(u,l) for l in ll for u in uu]])))
def simplify(ls,poly):
    act=set()
    for l in ls:
        v=[g.aff(l,p) for p in poly]
        if max(v)<0:return None
        if min(v)<0:act.add(g.canonical(l,True))
    return tuple(sorted(act))
@lru_cache(maxsize=60000)
def geometry(dev,h,piece):
    box=domain(piece);_,_,_,rl,rh=piece
    base=x.geometry(dev,h)
    if base is None:return None
    pr=simplify(eliminate_rate(base[0],rl,rh),box)
    if pr is None or not g.intersect(box,pr):return None
    corners=[]
    for q,r in ((h,rl),(h,rh),(O,rl),(O,rh)):
        ep=simplify((subst(x.at(v,q),r) for v in dev),box)
        corners.append(ep)
    return pr,tuple(corners)
def prepare(games,h,piece):
    out=[]
    for game in games:
        pp=[]
        for ab,z in sorted(game.items()):
            geom=geometry(x.deviations(game,ab),h,piece)
            if geom is not None:pp.append((ab,z,*geom))
        out.append(pp)
    return out
def solve(pp,h,piece,fee,ft,jt,cap,coop=False,full=True):
    """Necessary conditions over a mandatory delivered subrectangle [h,1]
    × [r_low(s),r_high(s)]. For coop lower candidates at exact fee/q0,
    common signing and all weak pure response conditions are retained.
    """
    box=domain(piece);_,_,_,rl,rh=piece;corners=((h,rl),(h,rh),(O,rl),(O,rh))
    st=x.state(box);endpoint=[];univers=[];defs={ZERO};firms=[]
    for game in pp:
        good=[(ab,z,proj,ep) for ab,z,proj,ep in game if eligible(z,fee,jt,cap,coop)]
        if not good:return None
        for e,(q,r) in enumerate(corners):
            opts=[]
            for ab,z,proj,ep in good:
                if ep[e] is None:continue
                f=subst(x.physical_f(z,fee),r)
                d={ZERO,*[scale(subst(x.at(v,q),r),-1) for v in z[:2]]}
                ls=[*ep[e],*[sub((K,Z,Z),l) for l in d],*[sub(sub(f,scale(l,2)),(ft,Z,Z)) for l in d]]
                ls=simplify(ls,box)
                if ls is not None and g.intersect(box,ls):opts.append(ls)
            if not opts:return None
            opts=tuple(sorted(set(opts)))
            if len(opts)==1:
                st=x.intersect(st,opts[0])
                if st is None:return None
            else:endpoint.append(opts)
        if coop:
            assert len(good)==1 and good[0][0]==CC
            z=good[0][1]
            defs.update(scale(subst(x.at(v,q),r),-1) for q,r in corners for v in z[:2])
            firms.extend(subst(x.physical_f(z,fee),r) for r in (rl,rh))
        if full:
            for ab,z,proj,ep in game:
                # r_low gives an OPTIMISTIC pre-signing firm value for any
                # interior pure response; actual team output is nonnegative.
                f=sub(subst(x.physical_f(z,fee),rl),(ft,Z,Z)) if eligible(z,fee,jt,cap,coop) else None
                if f is None or min(g.aff(f,p) for p in box)<0:univers.append((proj,f))
    if coop:
        st=x.intersect(st,[*[sub((K,Z,Z),l) for l in defs],*[sub(sub(f,scale(l,2)),(ft,Z,Z)) for f in firms for l in defs]])
        if st is None:return None
    endpoint=sorted(set(endpoint),key=lambda l:(len(l),l))
    univers=sorted(set(univers),key=lambda l:(l[1] is not None,len(l[0]),l[0],l[1] or ZERO))
    def rec_univ(i,st):
        while i<len(univers):
            p,f=univers[i];xs=x.conditional(st,p,f)
            if not xs:return None
            if len(xs)==1:st=xs[0];i+=1;continue
            for z in xs:
                z=rec_univ(i+1,z)
                if z is not None:return z
            return None
        return st
    def rec_ep(i,st):
        while i<len(endpoint):
            xs=[]
            for ls in endpoint[i]:
                z=x.intersect(st,ls)
                if z:
                    if z==st:xs=[st];break
                    xs.append(z)
            if not xs:return None
            if len(xs)==1:st=xs[0];i+=1;continue
            for z in xs:
                z=rec_ep(i+1,z)
                if z is not None:return z
            return None
        return rec_univ(0,st)
    return rec_ep(0,st)
def evaluate(games,tech,cap,p,s,q,d,k_fixed=None):
    """Exact actual cooperative witness, not a sampled endpoint test.
    CC must be pure at all corners (affinity -> entire rectangle); all
    non-CC polygons must be empty including edges and singleton weak ties.
    Returns explicit status and margins; fixed k used for survival tests.
    """
    if not (Z<=p<=P and Z<=s<=T and B<=q<=O and Z<=d<T/2):return 'DOMAIN',None
    rl,rh=delivered(s,d);rect=tuple(dict.fromkeys(((p*q,rl),(p,rl),(p,rh),(p*q,rh))))
    price=n.fee(tech,q);w=[];f=[];j=[];err=[]
    for game in games:
        z=game[CC]
        if not eligible(z,price,Z,cap,True):return 'COOP_STATIC',None
        for a,b,c,e in x.deviations(game,CC):
            if any(a+b*p+c*r+e*y<0 for y,r in rect):return 'CC_NOT_UNIVERSAL',None
        for ab,v in game.items():
            if ab==CC:continue
            ls=[(a+b*p,e,c) for a,b,c,e in x.deviations(game,ab)]
            if g.intersect(rect,ls):return 'OTHER_WEAK_PURE',None
        w.extend(a+b*p+c*r+e*y for a,b,c,e in z[:2] for y,r in rect)
        f.extend(g.aff(x.physical_f(z,price),(p,r)) for r in (rl,rh))
        j.append(z[3]-price*z[4]);err.append(z[8])
    k=max(Z,-min(w)) if k_fixed is None else k_fixed
    if not Z<=k<=K or min(w)+k<0 or min(f)-2*k<0:return 'PARTICIPATION',None
    return 'PASS',dict(pool=p,team_rate=s,rate_lo=rl,rate_hi=rh,q0=q,signing=k,firm=min(f)-2*k,joint=min(j),worker=min(w)+k,false_victims=max(err),all_cooperate=1)
def exact(*args,**kw):
    return evaluate(*args,**kw)[1]
