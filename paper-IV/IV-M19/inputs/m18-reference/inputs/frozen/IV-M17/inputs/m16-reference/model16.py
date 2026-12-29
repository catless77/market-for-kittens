"""Signed common transfer under frozen robust pure-response geometry."""
from pathlib import Path
from fractions import Fraction as Q
import sys,json
H=Path(__file__).resolve().parent
M15=H/'inputs/m15-reference';M14=M15/'inputs/m14-reference'
saved=sys.path[:];sys.path.insert(0,str(M14));import model14 as m;sys.path[:]=saved
Z,O,B,P,T,K=m.Z,m.O,m.B,m.P,m.T,m.K
g=m.g;x=m.x;CC=m.CC;ZERO=m.ZERO
def cfg():return json.loads((H/'inputs/design.json').read_text())
def lower_transfer(mode,c):
    assert c>=0 and mode in ('bill_only','surplus')
    return -min(K,c/2) if mode=='bill_only' else -K
def pieces(name,d):
    if name=='off':
        assert d==Z
        return (('off',Z,Z,(Z,Z),(Z,Z)),)
    return m.pieces(d)
def min_transfer(w,wa,wb,hmin):
    return max(hmin,wa-w[0],wb-w[1])
def project_account(f,j,w,h,c):
    return f-2*h-c,j-c,w[0]+h,w[1]+h
def evaluate(gs,tech,cap,p,s,q,d,hmin,wa,wb,c,h_fixed=None):
    """Complete exact cooperative witness, including signed transfer and
    actor-specific worst guarantee. Independent of candidate thresholds."""
    if not (Z<=p<=P and Z<=s<=T and B<=q<=O and Z<=d<T/2):return None
    rl,rh=m.delivered(s,d);rect=tuple(dict.fromkeys(((p*q,rl),(p,rl),(p,rh),(p*q,rh))))
    price=m.n.fee(tech,q);w=[[],[]];f=[];j=[];err=[]
    for game in gs:
        z=game[CC]
        if not m.eligible(z,price,Z,cap,True):return None
        for a,b,t,e in x.deviations(game,CC):
            if any(a+b*p+t*r+e*y<0 for y,r in rect):return None
        for ab,v in game.items():
            if ab==CC:continue
            if g.intersect(rect,[(a+b*p,e,t) for a,b,t,e in x.deviations(game,ab)]):return None
        for i in range(2):
            a,b,t,e=z[i];w[i].extend(a+b*p+t*r+e*y for y,r in rect)
        f.extend(g.aff(x.physical_f(z,price),(p,r)) for r in (rl,rh))
        j.append(z[3]-price*z[4]);err.append(z[8])
    ww=tuple(min(z) for z in w)
    h=min_transfer(ww,wa,wb,hmin) if h_fixed is None else h_fixed
    ff,jj,w1,w2=project_account(min(f),min(j),ww,h,c)
    if not hmin<=h<=K or w1<wa or w2<wb or ff<Z or jj<Z:return None
    return dict(pool=p,team_rate=s,rate_lo=rl,rate_hi=rh,q0=q,transfer=h,pre_firm=min(f),pre_joint=min(j),pre_worker_a=ww[0],pre_worker_b=ww[1],firm=ff,joint=jj,worker_a=w1,worker_b=w2,false_victims=max(err))
def solve(pp,h,pc,fee,ft,jt,cap,hmin,wa,wb,c,coop=False):
    """Necessary productive relaxation, or complete cooperative cell at
    exact quality. ft and jt are NET floors; signed common transfer h' is
    bounded below by hmin and each actor-specific participation deficit.
    No action-contingent transfer and no outside resource subsidy."""
    box=m.domain(pc);_,_,_,rl,rh=pc;corners=((h,rl),(h,rh),(O,rl),(O,rh))
    st=x.state(box);endpoint=[];univers=[];defs={(hmin,Z,Z)};firms=[];forced_defs={(hmin,Z,Z)};forced_firms=[]
    floors=(wa,wb)
    def deficit(v,i,q,r):return m.sub((floors[i],Z,Z),m.subst(x.at(v,q),r))
    for game in pp:
        good=[(ab,z,proj,ep) for ab,z,proj,ep in game if m.eligible(z,fee,jt+c,cap,coop)]
        if not good:return None
        for e,(q,r) in enumerate(corners):
            opts=[];forced=[]
            for ab,z,proj,ep in good:
                if ep[e] is None:continue
                f=m.subst(x.physical_f(z,fee),r)
                d={(hmin,Z,Z),*[deficit(v,i,q,r) for i,v in enumerate(z[:2])]}
                ls=[*ep[e],*[m.sub((K,Z,Z),l) for l in d],*[m.sub(m.sub(f,m.scale(l,2)),(ft+c,Z,Z)) for l in d]]
                ls=m.simplify(ls,box)
                if ls is not None and g.intersect(box,ls):opts.append(ls);forced.append((f,d))
            if not opts:return None
            if len(forced)==1:
                f,ds=forced[0];forced_firms.append(f);forced_defs.update(ds)
            opts=tuple(sorted(set(opts)))
            if len(opts)==1:
                st=x.intersect(st,opts[0])
                if st is None:return None
            else:endpoint.append(opts)
        if coop:
            assert len(good)==1 and good[0][0]==CC
            z=good[0][1]
            defs.update(deficit(v,i,q,r) for q,r in corners for i,v in enumerate(z[:2]))
            firms.extend(m.subst(x.physical_f(z,fee),r) for r in (rl,rh))
        for ab,z,proj,ep in game:
            f=m.sub(m.subst(x.physical_f(z,fee),rl),(ft+c+2*hmin,Z,Z)) if m.eligible(z,fee,jt+c,cap,coop) else None
            if f is None or min(g.aff(f,p) for p in box)<0:univers.append((proj,f))
    if forced_firms:
        st=x.intersect(st,[*[m.sub((K,Z,Z),l) for l in forced_defs],*[m.sub(m.sub(f,m.scale(l,2)),(ft+c,Z,Z)) for f in forced_firms for l in forced_defs]])
        if st is None:return None
    if coop:
        st=x.intersect(st,[*[m.sub((K,Z,Z),l) for l in defs],*[m.sub(m.sub(f,m.scale(l,2)),(ft+c,Z,Z)) for f in firms for l in defs]])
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
