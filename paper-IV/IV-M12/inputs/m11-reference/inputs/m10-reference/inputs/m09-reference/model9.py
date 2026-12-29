"""Exact one-dimensional robust attribution investment. No floating point."""
from fractions import Fraction as Q
from pathlib import Path
from dataclasses import dataclass
from itertools import combinations
import csv,json,sys
HERE=Path(__file__).resolve().parent
REF=HERE/"inputs/m08-reference"
sys.path.insert(0,str(REF))
import model8 as m
BASE=Q(3,4); KNOT=Q(7,8); ONE=Q(1); ZERO=Q(0); CAP=Q(1,5)
def design():return json.loads((HERE/"inputs/design.json").read_text())
def val(l,x):return l[0]+l[1]*x
def sub(a,b):return a[0]-b[0],a[1]-b[1]
def scale(a,s):return a[0]*s,a[1]*s
def point(x):return Interval(x,x,True,True)
@dataclass(frozen=True)
class Interval:
    lo:Q;hi:Q;lc:bool=True;hc:bool=True
    def nonempty(self):return self.lo<self.hi or self.lo==self.hi and self.lc and self.hc
    def contains(self,x):
        return (self.lo<x or self.lo==x and self.lc) and (x<self.hi or x==self.hi and self.hc)
    def mid(self):return (self.lo+self.hi)/2
    def __str__(self):return ("[" if self.lc else "(")+str(self.lo)+","+str(self.hi)+("]" if self.hc else ")")
def cut(iv,line):
    if iv is None:return None
    a,b=line
    if b==0:return iv if a>=0 else None
    r=-a/b
    if b>0:
        if r>iv.lo:iv=Interval(r,iv.hi,True,iv.hc)
    elif r<iv.hi:iv=Interval(iv.lo,r,iv.lc,True)
    return iv if iv.nonempty() else None
def restrict(iv,lines):
    for line in lines:
        iv=cut(iv,line)
        if iv is None:break
    return iv
def prune(lines,high=False):
    """For min envelope retain smallest intercept of equal-slope lines; max converse."""
    by={}
    for a,b in lines:
        if b not in by or (a>by[b] if high else a<by[b]):by[b]=a
    return tuple(sorted((a,b) for b,a in by.items()))
def pure_intervals(game,p,base=BASE):
    pay={ab:((z.a[0]+p*z.a[1],p*z.a[2]),(z.b[0]+p*z.b[1],p*z.b[2])) for ab,z in game.items()}
    out={}
    for (a,b),(wa,wb) in pay.items():
        iv=restrict(Interval(base,ONE),[sub(wa,pay[c,b][0]) for c in m.ROLES]+[sub(wb,pay[a,c][1]) for c in m.ROLES])
        if iv is not None:out[a,b]=iv
    return out
def profile_lines(z,p):
    return [(z.uf-w[0]-p*w[1],-p*w[2]) for w in (z.a,z.b)]
def cells(games,p,base=BASE,knots=(KNOT,)):
    spans={s:pure_intervals(game,p,base) for s,game in games.items()}
    roots=sorted({base,ONE,*[k for k in knots if base<=k<=ONE],*[t for a in spans.values() for iv in a.values() for t in (iv.lo,iv.hi)]})
    ivs=[]
    for i,r in enumerate(roots):
        ivs.append(point(r))
        if i+1<len(roots):ivs.append(Interval(r,roots[i+1],False,False))
    return [(iv,{s:tuple(ab for ab in sorted(spans[s]) if spans[s][ab].contains(iv.mid())) for s in games}) for iv in ivs]
def classify(rr,games,cap):
    zs=[games[s][ab] for s,r in rr.items() for ab in r]
    if any(not r for r in rr.values()):return "UNRESOLVED_NO_PURE"
    if any(z.harm for z in zs):return "HARM_RESPONSE"
    if any(not z.prod for z in zs):return "NONPRODUCTIVE_RESPONSE"
    if any(z.error>cap for z in zs):return "FALSE_DISCIPLINE_CAP"
    return "SCREEN_PASS"
def fee_line(tech,q):
    # x=4q0-3; convex progressive cost with second marginal rate after x=1/2.
    s1,s2=map(Q,tech["slopes_in_x"])
    if q<=KNOT:return -3*s1,4*s1
    return s1/2-Q(7,2)*s2,4*s2
def fee(tech,q):return val(fee_line(tech,q),q)
def suffix(games,cs,p,cap):
    """For each floor cell, include every response at every delivered quality >= floor."""
    seen=set();const=ZERO;bad=set();result=[]
    for iv,rr in reversed(cs):
        status=classify(rr,games,cap)
        if status!="SCREEN_PASS":bad.add(status)
        here={(s,ab) for s,r in rr.items() for ab in r}
        seen|=here
        lines=[l for s,ab in here for l in profile_lines(games[s][ab],p)]
        # For current cell use q0 itself and limiting upper endpoint; later cells
        # have constant endpoint bounds. Weak participation holds on closure.
        const=max([const]+[val(l,iv.hi) for l in lines])
        lower=prune([(const,ZERO),*lines],high=True)
        zs=[games[s][ab] for s,ab in sorted(seen)]
        st=next((x for x in ("UNRESOLVED_NO_PURE","HARM_RESPONSE","NONPRODUCTIVE_RESPONSE","FALSE_DISCIPLINE_CAP") if x in bad),"SCREEN_PASS")
        result.append((iv,st,all(z.coop for z in zs) and bool(zs),max((z.error for z in zs),default=ZERO),lower,zs))
        const=max([const]+[val(l,iv.lo) for l in lines])
    return list(reversed(result))
def economics(zs,p,fl):
    firm=prune([(z.f[0]-p*z.d-z.ff-fl[0]*z.d,-fl[1]*z.d) for z in zs])
    joint=prune([(z.j-2*z.uf-z.ff-fl[0]*z.d,-fl[1]*z.d) for z in zs])
    return firm,joint
def feasible(iv,lower,firm):
    upper=prune([(CAP,ZERO),*[scale(f,Q(1,2)) for f in firm]])
    return restrict(iv,(sub(u,l) for u in upper for l in lower))
def optimum(iv,lines):
    """Exact maximin supremum and entire attaining interval (possibly empty)."""
    ll=prune(lines)
    candidates={iv.lo,iv.hi}
    for a,b in combinations(ll,2):
        c,d=sub(a,b)
        if d:
            q=-c/d
            if iv.lo<q<iv.hi:candidates.add(q)
    v=max(min(val(l,q) for l in ll) for q in candidates)
    attained=restrict(iv,(sub(l,(v,ZERO)) for l in ll))
    # deterministic closure witness for unattained supremum, not reported as feasible
    closure=min(q for q in candidates if min(val(l,q) for l in ll)==v)
    return v,attained,closure
def region(row,p,tech):
    iv,status,coop,error,lower,zs=row
    if status!="SCREEN_PASS":return status,None,None,None,None,None
    firm,joint=economics(zs,p,fee_line(tech,iv.mid()))
    adm=feasible(iv,lower,firm)
    if adm is None:return "PARTICIPATION",None,None,None,None,None
    obj=prune([sub(f,scale(l,2)) for f in firm for l in lower])
    return "FEASIBLE",adm,optimum(adm,obj),optimum(adm,joint),lower,(firm,joint)
def margins(q,lower,lines):
    firm,joint=lines;k=max(val(l,q) for l in lower)
    return k,min(val(l,q) for l in firm)-2*k,min(val(l,q) for l in joint)
def group_games(data,group,schedule,t):
    return {"/".join(map(str,ctx))+"/"+c:m.game(data,schedule,ctx,t,Q(c)) for ctx in m.contexts(group,data) for c in group["cost_scale"]}
def parse_iv(s):
    if not s:return None
    lo,hi=s[1:-1].split(",")
    return Interval(Q(lo),Q(hi),s[0]=="[",s[-1]=="]")
def near(iv,closure,lines,sup):
    """Choose feasible witness within 1% of positive supremum (not an optimum)."""
    target=sup-Q(1,100)*abs(sup)
    near_iv=restrict(iv,(sub(l,(target,ZERO)) for l in lines))
    assert near_iv is not None
    return near_iv.mid()
