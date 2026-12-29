"""Small executable semantic examples covering solver and proof checker."""
from fractions import Fraction as Q
from types import SimpleNamespace
from itertools import product
import audit as au
import model10 as v
Z=v.Z;O=v.O;B=v.B;K=v.K;P=v.P
C=0
def eq(a,b,label):
    global C
    assert a==b,(label,a,b);C+=1
def check(x,label):eq(bool(x),True,label)
def reject(fn,label):
    try:fn()
    except AssertionError:check(True,label)
    else:raise AssertionError(label)
def toy(**over):
    d=dict(a=(Z,Z,Z),b=(Z,Z,Z),f=(O,-O,Z),j=O,d=O,uf=Z,ff=Z,harm=False,prod=True,coop=True,error=Z)
    return SimpleNamespace(**{**d,**over})
def game(th=(Q(1,2),Z,-O),reverse=False):
    gg={}
    for a,b in product(v.m.ROLES,repeat=2):
        av=th if a=="neutral" else (Z,Z,Z) if a=="improve" else (-Q(2),Z,Z)
        bv=(O,Z,Z) if b=="neutral" and a=="neutral" else (-Q(1,5),Z,Z) if b=="neutral" else (-Q(2),Z,Z)
        gg[a,b]=toy(a=av,b=bv,prod=True,harm=reverse and a=="improve",coop=True)
    return gg
def cell_at(rows,xy):
    r=[r for r in rows if v.g.inside(r["cell"],xy)]
    eq(len(r),1,"unique relative-interior cell");return r[0]
def tests():
    gg=game();pures=v.pures(gg)
    eq(set(pures),{("neutral","neutral"),("improve","neutral")},"weak pure polygon roster")
    check(v.g.inside(pures["neutral","neutral"],(Q(3,5),Q(1,2)),False),"neutral weak tie")
    check(v.g.inside(pures["improve","neutral"],(Q(3,5),Q(1,2)),False),"improve weak tie")
    # Second context crosses the first threshold inside both profile edges.
    other=game((-Q(1,10),O,-O))
    games={"one/1":gg,"two/1":other}
    rs=v.decompose(games,Q(1,50))
    check(any(r["l"]==r["r"]==Q(3,5) for r in rs),"interior segment intersection p=.6")
    check(any(r["l"]==r["r"]==Q(1,2) for r in rs),"polygon endpoint p=.5")
    check(any(r["l"]==r["r"]==0 for r in rs),"origin covered")
    check(any(r["l"]==r["r"]==P for r in rs),"pool cap covered")
    r=cell_at(rs,(Q(3,5),Q(1,2)))
    eq(r["rr"]["one/1"],(("improve","neutral"),("neutral","neutral")),"first weak tie")
    eq(r["rr"]["two/1"],(("improve","neutral"),("neutral","neutral")),"second weak tie")
    r=cell_at(rs,(Q(3,5),Q(9,20)))
    eq(r["rr"]["one/1"],(("neutral","neutral"),),"floor local response")
    eq(r["suffix"],"SCREEN_PASS","valid suffix")
    eq(max(v.aff(l,(Q(3,5),Q(9,20))) for l in r["lower"]),Q(1,5),"later-cell worker deficit")
    bad=v.decompose({"one/1":game(reverse=True)},Q(1,50))
    r=cell_at(bad,(Q(3,5),Q(9,20)))
    eq(r["status"],"SCREEN_PASS","good floor response")
    eq(r["suffix"],"HARM_RESPONSE","bad later quality rejects guarantee")
    # All responses are retained at singleton, even if an unsafe tie.
    r=cell_at(bad,(Q(1,2),Q(1,2)))
    eq(r["status"],"HARM_RESPONSE","bad tied response")
    # Fee envelope soundness, including exact p=r and p=0.
    tech={"slopes_in_x":["1/10","2/5"]}
    poly=v.polygon(Q(1,2),O,(Z,B),(Z,K));fl,fh=v.fees(tech,poly,Q(4,5))
    for p,q in product((Q(1,2),Q(3,4),O),(B,Q(4,5),K)):
        x=(p,p*q);f=v.n.fee(tech,q)
        check(v.aff(fl,x)<=f<=v.aff(fh,x),"fee envelope sound")
        if p==O:eq((v.aff(fl,x),v.aff(fh,x)),(f,f),"fee exact at pmax")
    eq(v.fees(tech,((Z,Z),),B),(v.ZERO,v.ZERO),"p=0 cheapest dominates")
    # Independent poly clipping and open-cell inclusion proof.
    edge=((Q(1,2),Q(1,2)),(O,O))
    ls=([],[(Z,O,Z)],[(O,Z,Z)],[(Z,O,Z)])
    eq(v.threshold(edge,edge,ls,O,"firm"),(),"excluded threshold endpoint")
    check(bool(v.threshold(edge,edge,ls,Q(3,4),"firm")),"positive interior threshold")
    z=toy(d=Q(2),f=(Q(3),-Q(2),Z),j=Q(4),ff=Q(1,5))
    row=dict(cell=edge,zs=[z],lower=((Q(3,20),Z,Z),))
    k,f,j=v.exact_margins(row,tech,edge[0])
    eq((k,f,j),(Q(3,20),O,Q(33,10)),"exact per-slot fee and double signing charge")
    ls=v.lines(row,edge,(Q(1,4),Z,Z),"firm")
    eq(v.aff(ls[1][0],edge[0]),O,"affine firm ledger")
    eq(v.aff(ls[2][0],edge[0]),Q(33,10),"affine joint ledger")
    row["lower"]=((Q(21,100),Z,Z),)
    ls=v.lines(row,edge,v.ZERO,"firm")
    eq(v.threshold(edge,edge,ls,Q(1,10),"firm"),(),"cap enforced")
    ls=([],[(-Q(1,10),Z,Z)],[(O,Z,Z)],[(O,Z,Z)])
    eq(v.threshold(edge,edge,ls,Q(1,2),"joint"),(),"joint objective still requires firm participation")
    eq(v.dual_threshold(edge,edge,ls,Q(1,10),Q(1,10)),(),"dual firm constraint")
    ls=([],[(O,Z,Z)],[(-Q(1,10),Z,Z)],[(O,Z,Z)])
    eq(v.dual_threshold(edge,edge,ls,Q(1,10),Q(1,10)),(),"dual joint constraint")
    # Dominance reduction must preserve max/min on all points.
    for high in (False,True):
        raw=[(O,Z,Z),(Z,Z,Z),(Q(1,2),-O,Z),(Z,O,Z)]
        ls=v.prune(raw,edge,high)
        for x in edge+(v.g.centroid(edge),):
            fn=max if high else min;eq(fn(v.aff(l,x) for l in ls),fn(v.aff(l,x) for l in raw),"affine envelope preservation")
    a,b=v.split(poly);check(a and b and a!=b,"proper partition")
    eq(max(p for p,y in a),min(p for p,y in b),"p split shared border")
    fixed=v.polygon(O,O,(B,Z),(K,Z));a,b=v.split(fixed)
    eq(max(y for p,y in a),min(y for p,y in b),"q split shared border")
    eq(v.split(((O,O),)),(None,None),"point not split")
    check(all(v.g.inside(edge,p) for p in v.candidates(edge,edge)),"candidate perturbation preserves relative interior")
    eq(v.grid_floor(Q(1,3)),Q(333333333,10**9),"threshold rounds down")
    # Analytic open sup: q0=.75, p in (.5,1), firm=1-p; supremum .5.
    r=dict(cell=((Q(1,2),B/2),(O,B)),zs=[toy()],lower=(v.ZERO,))
    best=[];tol=Q(1,10000)
    inc,leaves,nodes,res=v.optimize_root(r,tech,"firm",Z,tol,30,1000,lambda xy,k,f,j:best.append((xy,k,f,j)))
    check(res is None and Q(1,2)-tol<=inc<Q(1,2),"analytic open supremum certified, not attained")
    check(max(x[2] for x in leaves)>=Q(1,2) and max(x[2] for x in leaves)<=inc+tol,"analytic upper bounds")
    check(all(v.g.inside(r["cell"],x[0]) for x in best),"no boundary witness")
    # Analytic dual conflict: firm and joint cannot both reach .75.
    r=dict(cell=edge,zs=[toy(f=(O,-O,Z),j=Q(1,4))],lower=(v.ZERO,))
    leaves,nodes=v.conflict_root(r,tech,Q(1,10),Q(1,2),10,100)
    check(all(x[1]=="EXCLUDED" for x in leaves),"dual conflict exclusion")
    # Independent proof checker: true and false certificates, missing branch.
    ar=dict(row=(Q(1,2),O,(Z,O),(Z,O)),poly=edge,lower={v.ZERO},zs={(((Z,Z,Z),(Z,Z,Z)),O,Q(1,4),O,0,1,1,Z)})
    au.relaxed(ar,tech,edge,"joint",O,"BOUND")
    reject(lambda:au.relaxed(ar,{"slopes_in_x":["0","0"]},edge,"joint",Q(1,10),"BOUND"),"invalid bound rejected")
    reject(lambda:au.audit_tree(ar,[dict(path="0",kind="BOUND",upper=O)],tech,"joint"),"incomplete proof cover rejected")
    reject(lambda:au.conflict_check(ar,{"slopes_in_x":["0","0"]},edge,dict(kind="EXCLUDED"),Q(1,10),Q(1,10)),"false dual exclusion rejected")
    print("PASS",C,"new semantic assertions")
if __name__=="__main__":tests()
