"""Continuous rate: exact projection of weak pure-response intervals,
closed polygon branches with explicit strict inequalities, fee envelope.
Primary implementation uses inherited M08/M10 ledger/geometry.
"""
from pathlib import Path
from fractions import Fraction as Q
from functools import lru_cache
import sys,csv,json
HERE=Path(__file__).resolve().parent
REF=HERE/'inputs/m12-reference'
sys.path.insert(0,str(REF))
import model12 as v
m=v.m;n=m.n;g=m.g
Z=Q(0);O=Q(1);B=Q(3,4);P=Q(6,5);T=Q(1,20);K=Q(1,5)
BOX=((Z,Z),(P,Z),(P,T),(Z,T))
CC=('cooperate','cooperate')
ZERO=(Z,Z,Z)
def read(p):
    with open(p,newline='') as f:return list(csv.DictReader(f))
def cfg():return json.loads((HERE/'inputs/design.json').read_text())
def groups():return {s['name']:s for s in m.m.design()['groups'] if s['name'] in n.design()['groups']}
def techs():return {s['name']:s for s in n.design()['technologies']}
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def plus(a,b):return tuple(x+y for x,y in zip(a,b))
def scale(a,s):return tuple(x*s for x in a)
def at(a,q):return a[0],a[1]+q*a[3],a[2]
def pure(z):return z[5] and not z[6]
def setup():
    data=m.m.load()
    out={}
    for gn,group in groups().items():
        for sch in n.design()['schedules']:
            a=n.group_games(data,group,sch,Z);b=n.group_games(data,group,sch,O)
            gg=[]
            for sc,game in a.items():
                profiles={}
                for ab,z in game.items():
                    u=b[sc][ab]
                    def pay(role):
                        x,y=getattr(z,role),getattr(u,role)
                        return x[0]-z.uf,x[1],y[0]-x[0],x[2]
                    profiles[ab]=(pay('a'),pay('b'),(z.f[0]-z.ff,-z.d,u.f[0]-z.f[0]),z.j-2*z.uf-z.ff,z.d,z.prod,z.harm,z.coop,z.error)
                gg.append(profiles)
            out[gn,sch]=gg
    return out
def deviations(game,ab):
    a,b=game[ab][:2]
    return tuple(sorted(set([sub(a,game[r,ab[1]][0]) for r in m.m.ROLES]+[sub(b,game[ab[0],r][1]) for r in m.m.ROLES])))
def project(ls,hi):
    """Eliminate y from y>=p*hi, y<=p and all a+b*p+c*t+d*y>=0."""
    lowers=[(Z,hi,Z)];uppers=[(Z,O,Z)];vert=[]
    for a,b,c,d in ls:
        if d==0:vert.append((a,b,c))
        elif d>0:lowers.append((-a/d,-b/d,-c/d))
        else:uppers.append((-a/d,-b/d,-c/d))
    return tuple(sorted(set([*vert,*[sub(u,l) for l in lowers for u in uppers]])))
def simplify(ls):
    """Remove redundant nonnegative inequalities on the full box; false
    constant/inequality means the projected relation is altogether empty."""
    active=set()
    for l in ls:
        vals=[g.aff(l,p) for p in BOX]
        if max(vals)<0:return None
        if min(vals)<0:active.add(g.canonical(l,True))
    return tuple(sorted(active))
@lru_cache(maxsize=30000)
def geometry(dev,hi):
    proj=simplify(project(dev,hi))
    if proj is None or not g.intersect(BOX,proj):return None
    return proj,simplify(at(l,hi) for l in dev),simplify(at(l,O) for l in dev)
def prepare(games,hi):
    """Group per-scenario deviation and projected geometry independent of fee."""
    result=[]
    for game in games:
        pp=[]
        for ab,z in sorted(game.items()):
            dev=deviations(game,ab)
            info=geometry(dev,hi)
            if info is not None:pp.append((ab,z,*info))
        result.append(pp)
    return result
def eligible(z,fee,jt,cap,coop=False):
    return pure(z) and z[8]<=cap and (not coop or z[7]) and z[3]-fee*z[4]>=jt
def physical_f(z,fee):return sub(z[2],(fee*z[4],Z,Z))
def state(poly=BOX,strict=()):return (poly,strict)
def intersect(st,ls=(),strict=()):
    poly,old=st
    if not poly:return None
    p=g.intersect(poly,[*ls,*strict])
    if not p:return None
    # Centroid positive on every strict linear constraint iff a strict-feasible
    # point exists in this convex closed intersection. Endpoints/ties intact.
    c=g.centroid(p)
    ss=tuple(sorted(set((*old,*strict))))
    if any(g.aff(l,c)<=0 for l in ss):return None
    return p,ss
def conditional(st,proj,firm):
    """NOT projected pure response OR firm inequality. If firm is None,
    projected profile is forbidden. Return exact union of mixed-open cells."""
    if firm is not None and min(g.aff(firm,p) for p in st[0])>=0:return [st]
    inside=intersect(st,proj)
    if inside is None:return [st]
    result=[]
    if firm is not None:
        p=intersect(inside,[firm])
        if p:result.append(p)
    # Complement of conjunction, split sequentially (strictly outside).
    prefix=st
    for l in proj:
        p=intersect(prefix,strict=(scale(l,-1),))
        if p:result.append(p)
        prefix=intersect(prefix,[l])
        if prefix is None:break
    return result
def necessary(prep,quality,fee,ft,jt,cap,coop=False,full=True,rate=None):
    """Exact existence on relaxed band, except possible interior no-pure
    gaps and optional cross-profile signing (both optimistic omissions).
    In cooperative scope a single CC is required at both endpoints; with
    common signing constraints and non-CC exclusion this is exact at lo=hi.
    Returns mixed-open feasible cell or None; no numerical search.
    """
    st=state(BOX if rate is None else ((Z,rate),(P,rate)));endpoint=[];univers=[];defs={ZERO};firms=[]
    for pp in prep:
        good=[(ab,z,pro,*ep) for ab,z,pro,*ep in pp if eligible(z,fee,jt,cap,coop)]
        if not good:return None
        for e,q in enumerate((quality,O)):
            options=[]
            for ab,z,pro,*ep in good:
                if ep[e] is None:continue
                f=physical_f(z,fee);ds={ZERO,*[scale(at(a,q),-1) for a in z[:2]]}
                ls=[*ep[e],*[sub((K,Z,Z),l) for l in ds],*[sub(sub(f,scale(l,2)),(ft,Z,Z)) for l in ds]]
                ls=simplify(ls)
                if ls is not None and g.intersect(BOX,ls):options.append(ls)
            if not options:return None
            if len(options)==1:
                st=intersect(st,options[0])
                if st is None:return None
            else:endpoint.append(tuple(sorted(set(options))))
        # cooperative screen has only CC (proved from roster).
        if coop:
            assert len(good)==1 and good[0][0]==CC
            z=good[0][1]
            defs.update(scale(at(a,q),-1) for a in z[:2] for q in (quality,O))
            firms.append(physical_f(z,fee))
        if full:
            for ab,z,proj,*ep in pp:
                line=sub(physical_f(z,fee),(ft,Z,Z)) if eligible(z,fee,jt,cap,coop) else None
                if line is None or min(g.aff(line,p) for p in BOX)<0:univers.append((proj,line))
    if coop:
        st=intersect(st,[*[sub((K,Z,Z),l) for l in defs],*[sub(sub(f,scale(l,2)),(ft,Z,Z)) for f in firms for l in defs]])
        if st is None:return None
    # Endpoint disjunctions first; then entire-band unsafe/economic
    # exclusions. All optional profiles still have all unilateral deviations.
    endpoint=sorted(set(endpoint),key=lambda x:(len(x),x))
    univers=sorted(set(univers),key=lambda x:(x[1] is not None,len(x[0]),x[0],x[1] or ZERO))
    def rec_univ(i,st):
        while i<len(univers):
            proj,f=univers[i];xs=conditional(st,proj,f)
            if not xs:return None
            if len(xs)==1:st=xs[0];i+=1;continue
            for zz in xs:
                out=rec_univ(i+1,zz)
                if out is not None:return out
            return None
        return st
    def rec_ep(i,st):
        while i<len(endpoint):
            xs=[]
            for ls in endpoint[i]:
                z=intersect(st,ls)
                if z:
                    if z==st:xs=[st];break
                    xs.append(z)
            if not xs:return None
            if len(xs)==1:st=xs[0];i+=1;continue
            for zz in xs:
                out=rec_ep(i+1,zz)
                if out is not None:return out
            return None
        return rec_univ(0,st)
    return rec_ep(0,st)
def solve(prep,hi,fee,ft,jt,cap,coop=False,full=True,rate=None):
    return necessary(prep,hi,fee,ft,jt,cap,coop,full,rate)
def exact(games,tech,cap,p,t,q,screen='cooperative'):
    """All weak pure response intervals at fixed rational (p,t,q0)."""
    price=n.fee(tech,q);w=[];f=[];j=[];err=[];co=[]
    if not (Z<=p<=P and Z<=t<=T and B<=q<=O):return None
    for game in games:
        ivs=[]
        for ab,z in game.items():
            lo,hi=q,O
            for a,b,c,d in deviations(game,ab):
                x=a+b*p+c*t;y=d*p
                if not y:
                    if x<0:lo=O+1;break
                elif y>0:lo=max(lo,-x/y)
                else:hi=min(hi,-x/y)
                if lo>hi:break
            if lo>hi:continue
            if not eligible(z,price,Z,cap,screen=='cooperative'):return None
            ivs.append((lo,hi));w.extend(g.aff(at(a,q1),(p,t)) for a in z[:2] for q1 in (lo,hi))
            f.append(g.aff(physical_f(z,price),(p,t)));j.append(z[3]-price*z[4]);err.append(z[8]);co.append(z[7])
        end=q
        if not ivs:return None
        for l,h in sorted(ivs):
            if l>end:return None
            end=max(end,h)
        if end!=O:return None
    k=max(Z,-min(w));fm=min(f)-2*k
    if k>K or fm<0:return None
    return dict(pool=p,team_rate=t,q0=q,signing=k,firm=fm,joint=min(j),worker=min(w)+k,false_victims=max(err),all_cooperate=int(all(co)))
def qcap(games,tech,w,cap):
    caps=[]
    for game in games:
        a=[]
        for z in game.values():
            if pure(z) and z[8]<=cap:
                assert z[4]>0
                x=v.fee_inverse(tech,(z[3]-w)/z[4])
                if x is not None:a.append(x)
        if not a:return None
        caps.append(max(a))
    return min(caps)
