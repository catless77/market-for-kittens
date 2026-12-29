"""Continuous team-rate envelope for the focused H3 convex case.
Exact rational 2D clipping in (pool,team rate); interval cover of quality.
"""
from fractions import Fraction as Q
from pathlib import Path
import sys,csv,json
from functools import lru_cache
HERE=Path(__file__).resolve().parent
REF=HERE/'inputs/m11-reference'
sys.path.insert(0,str(REF))
import model11 as v
m=v.m;n=m.n;g=m.g
Z=Q(0);O=Q(1);B=Q(3,4);P=Q(6,5);T=Q(1,20);CAP=Q(1,5)
BOX=((Z,Z),(P,Z),(P,T),(Z,T))
CC=('cooperate','cooperate')
def read(p):
    with open(p,newline='') as f:return list(csv.DictReader(f))
@lru_cache(None)
def cfg():return json.loads((HERE/'inputs/design.json').read_text())
@lru_cache(None)
def group():
    return next(x for x in m.m.design()['groups'] if x['name']==cfg()['group'])
@lru_cache(None)
def tech():
    return next(x for x in n.design()['technologies'] if x['name']==cfg()['technology'])
def families():
    data=m.m.load()
    return {s:(n.group_games(data,group(),s,Z),n.group_games(data,group(),s,O)) for s in n.design()['schedules']}
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def plus(a,b):return tuple(x+y for x,y in zip(a,b))
def scale(a,s):return tuple(x*s for x in a)
def worker(z,u,actor,q):
    a=getattr(z,actor);b=getattr(u,actor)
    return (a[0]-z.uf,a[1]+q*a[2],b[0]-a[0])
def joint(z):return z.j-2*z.uf-z.ff
def elig(z,fee,w,cap):return z.prod and not z.harm and z.error<=cap and joint(z)-fee*z.d>=w
def constraints(pair,lo,hi,w,allcc=False,rate=None):
    """Necessary on entire q0 interval. At q=hi and 1 a pure response
    is mandatory, its J is >= w, and when exactly one profile survives
    the optimistic welfare test, it must be a mutual best response.
    For the inner candidate only, require CC in every scenario at actual q.
    """
    games,one=pair;fee=n.fee(tech(),lo);cap=Q(group()['false_cap'])
    forced=[];br=set();ls=[];firm=[];defs={(Z,Z,Z)};optional=[]
    for sc,game in games.items():
        valid=[ab for ab,z in game.items() if elig(z,fee,w,cap)]
        if not valid:return None
        if allcc:
            if CC not in valid:return None
            valid=[CC]
        if len(valid)!=1:
            for q in sorted(set([hi,O])):
                opts=[]
                for ab in valid:
                    z=game[ab];u=one[sc][ab]
                    a,b=(worker(z,u,k,q) for k in ('a','b'))
                    cs=set()
                    for role in m.m.ROLES:
                        aa=(role,ab[1]);bb=(ab[0],role)
                        cs.add(sub(a,worker(game[aa],one[sc][aa],'a',q)))
                        cs.add(sub(b,worker(game[bb],one[sc][bb],'b',q)))
                    f=(z.f[0]-z.ff-fee*z.d,-z.d,u.f[0]-z.f[0])
                    df=(scale(a,-1),scale(b,-1))
                    cs.update(sub((CAP,Z,Z),x) for x in df)
                    opts.append((tuple(sorted(cs)),f,df))
                optional.append(tuple(opts))
            continue
        ab=valid[0];forced.append((sc,ab));z=game[ab];u=one[sc][ab]
        firm.append((z.f[0]-z.ff-fee*z.d,-z.d,u.f[0]-z.f[0]))
        for q in set([hi,O]):
            a,b=(worker(z,u,k,q) for k in ('a','b'))
            defs.update((scale(a,-1),scale(b,-1)))
            for role in m.m.ROLES:
                aa=(role,ab[1]);bb=(ab[0],role)
                br.add(sub(a,worker(game[aa],one[sc][aa],'a',q)))
                br.add(sub(b,worker(game[bb],one[sc][bb],'b',q)))
    assert forced, 'high-welfare focus requires some forced profiles'
    if rate is None:domain=BOX
    elif isinstance(rate,tuple):
        r0,r1=rate;domain=((Z,r0),(P,r0),(P,r1),(Z,r1))
    else:domain=((Z,rate),(P,rate))
    poly=g.intersect(domain,br)
    if not poly:return None
    d=m.prune(defs,poly,True);f=m.prune(firm,poly)
    firms=m.prune([sub(f0,scale(l,2)) for f0 in f for l in d],poly)
    poly=g.intersect(poly,[sub((CAP,Z,Z),x) for x in d])
    return (poly,firms,len(forced),tuple(optional),tuple(d)) if poly else None
def cut(con,target):
    if con is None:return ()
    poly,ls,_,optional,defs=con
    pp=g.intersect(poly,[sub(x,(target,Z,Z)) for x in ls])
    if not pp:return ()
    polys=[pp]
    for opts in optional:
        new=set()
        for pp in polys:
            for cs,f,df in opts:
                ls2=cs+tuple(sub(sub(f,scale(l,2)),(target,Z,Z)) for l in (*defs,*df))
                z=g.intersect(pp,ls2)
                if z:new.add(z)
        if not new:return ()
        polys=sorted(new)
    return polys[0]  # nonemptiness only; allCC has just one polygon
def witness(pair,p,t,q,w):
    """Actual exact witness over all pure ties, all delivered quality."""
    games0,one=pair
    # construct fresh t-dependent M08 game objects without mutation
    # Interpolate endpoints using the exact affine payoff identity.
    import copy
    games={}
    for sc,game in games0.items():
        games[sc]={}
        for ab,z in game.items():
            u=one[sc][ab];x=copy.copy(z)
            for k in ('a','b','f'):
                a,b=getattr(z,k),getattr(u,k)
                setattr(x,k,tuple(a0+t*(b0-a0) for a0,b0 in zip(a,b)))
            games[sc][ab]=x
    if not (Z<=p<=P and Z<=t<=T and B<=q<=O):return None
    cap=Q(group()['false_cap']);fee=n.fee(tech(),q)
    deficits=[Z];ff=[];jj=[];err=[];coop=[];profiles=set()
    for iv,rr in n.cells(games,p):
        if iv.hi<q or iv.hi==q and not iv.hc:continue
        for sc,rs in rr.items():
            if not rs:return None
            for ab in rs:
                z=games[sc][ab]
                if not elig(z,fee,w,cap):return None
                for d in n.profile_lines(z,p):
                    deficits.extend([n.val(d,max(q,iv.lo)),n.val(d,iv.hi)])
                ff.append(z.f[0]-z.ff-p*z.d-fee*z.d);jj.append(joint(z)-fee*z.d)
                err.append(z.error);coop.append(z.coop);profiles.add((sc,ab))
    k=max(deficits);f=min(ff)-2*k;j=min(jj)
    if k>CAP or f<0 or j<w:return None
    # Certification records only cooperative witnesses; productive upper also applies.
    if not all(coop):return None
    return dict(pool=p,team_rate=t,q0=q,signing=k,firm=f,joint=j,worker=k-max(deficits[1:]),false_victims=max(err),all_cooperate=1)
def feasible_candidate(pair,q,w,seed=Z,tol=Q(1,2000000),rate=None):
    con=constraints(pair,q,q,w,True,rate)
    if con is None:return None
    base,ls,_,_,_=con
    poly=cut(con,seed)
    if not poly:return None
    high=min(max(g.aff(l,x) for x in base) for l in ls)
    low=seed
    while high-low>tol:
        mid=(low+high)/2;new=cut(con,mid)
        if new:low=mid;poly=new
        else:high=mid
    # exact-point test, then interior nudges to avoid weak-BR ties
    center=g.centroid(poly);points=[center,*poly]
    interior=g.centroid(base)
    points += [tuple((1023*a+b)/1024 for a,b in zip(x,interior)) for x in points]
    for x in sorted(set(points),key=lambda p:(-min(g.aff(l,p) for l in ls),p)):
        r=witness(pair,*x,q,w)
        if r and r['firm']>=seed:return r
    return None
def fee_inverse(tech,target):
    # max q in [B,1] whose hypothetical fee is <= target.
    if target<0:return None
    if target>=n.fee(tech,O):return O
    a,b=n.fee_line(tech,B if target<=n.fee(tech,Q(7,8)) else O)
    return (target-a)/b
def quality_cap(pair,w):
    """Necessary: each context has at least one allowed pure response;
    its optimistic pre-fee welfare must exceed the target."""
    cap=Q(group()['false_cap']);vals=[]
    for sc,game in pair[0].items():
        possible=[]
        for z in game.values():
            if z.prod and not z.harm and z.error<=cap:
                assert z.d>0
                q=fee_inverse(tech(),(joint(z)-w)/z.d)
                if q is not None:possible.append(q)
        if not possible:return None
        vals.append(max(possible))
    return min(vals)
