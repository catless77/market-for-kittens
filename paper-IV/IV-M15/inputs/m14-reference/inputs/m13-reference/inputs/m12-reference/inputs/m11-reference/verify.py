"""Small independent semantic witnesses for M11 frontier logic."""
from fractions import Fraction as Q
from types import SimpleNamespace
import audit11 as au
import model11 as v
m=v.m;Z=v.Z;O=v.O;B=v.B;T=Q(1,10000)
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
    d=dict(a=(Z,Z,Z),b=(Z,Z,Z),f=(O,-O,Z),j=Q(1,2),d=O,uf=Z,ff=Z,harm=False,prod=True,coop=True,error=Z)
    return SimpleNamespace(**{**d,**over})
def tests():
    eq(v.demanded("joint",Q(3,10),Q(2,5)),(Q(3,10),Q(2,5)),"forward fixed firm floor")
    eq(v.demanded("firm",Q(3,10),Q(2,5)),(Q(2,5),Q(3,10)),"inverse fixed welfare floor")
    reject(lambda:v.demanded("none",Z,Z),"invalid objective rejected")
    reject(lambda:v.demanded("joint",-O,Z),"negative fixed floor rejected")
    reject(lambda:v.demanded("firm",Z,-O),"negative target rejected")
    eq(v.value(Q(1,5),Q(7,10),"firm"),Q(1,5),"firm objective")
    eq(v.value(Q(1,5),Q(7,10),"joint"),Q(7,10),"joint objective")
    check(v.valid(Z,Q(1,2),Q(1,2),"joint",Q(1,2)),"weak floor equality")
    check(not v.valid(Z,Q(1,10),O,"joint",Q(1,5)),"reject firm floor deficit")
    check(not v.valid(Z,O,Q(1,10),"firm",Q(1,5)),"reject welfare floor deficit")
    check(not v.valid(Z,-O,O,"firm",Z),"reject negative firm")
    check(not v.valid(Z,O,-O,"joint",Z),"reject negative joint")
    check(not v.valid(-Q(1,10),O,O,"joint",Z),"negative transfer")
    check(not v.valid(Q(21,100),O,O,"joint",Z),"signing cap")
    # Conservative ratios use certified U, not merely known feasible L.
    lev=v.levels(["0","1/2","3/4"],Q(9,10),O)
    eq(lev,[("0",Z),("1/2",Q(1,2)),("3/4",Q(3,4)),("anchor",Q(9,10))],"exact certified-upper normalized floor roster")
    reject(lambda:v.levels(["0","9/10"],Q(4,5),O),"infeasible floor above anchor rejected")
    reject(lambda:v.levels(["0","1/2","1/2"],Q(9,10),O),"duplicate ratio rejected")
    reject(lambda:v.levels(["1/2"],Q(9,10),O),"origin floor required")
    reject(lambda:v.levels(["0"],O,Q(9,10)),"anchor above proven upper rejected")
    # Feasible seed must honor screen and other objective, not simply max objective.
    seeds=[dict(firm_margin=Q(1,10),joint_margin=O,signing=Z,all_cooperate=1,tag="lowF"),
           dict(firm_margin=Q(1,2),joint_margin=Q(4,5),signing=Z,all_cooperate=0,tag="noncoop"),
           dict(firm_margin=Q(1,2),joint_margin=Q(3,5),signing=Z,all_cooperate=1,tag="coop")]
    eq(v.feasible_seed(seeds,"joint",Q(2,5),"productive")["tag"],"noncoop","productive eligible seed")
    eq(v.feasible_seed(seeds,"joint",Q(2,5),"cooperative")["tag"],"coop","cooperation required")
    eq(v.feasible_seed(seeds,"firm",Q(9,10),"cooperative")["tag"],"lowF","inverse fixed welfare seed")
    reject(lambda:v.feasible_seed(seeds,"joint",Q(3,4),"cooperative"),"no invented participation-compatible seed")
    lo=dict(floor=Q(1,10),lower=Q(4,5),upper=Q(81,100))
    hi=dict(floor=Q(1,2),lower=Q(3,5),upper=Q(61,100))
    eq(v.band(lo,hi),(Q(3,5),Q(81,100)),"monotone continuum band from adjacent knots")
    reject(lambda:v.band(dict(hi,upper=O),lo),"invalid floor order")
    reject(lambda:v.band(dict(lo,upper=Q(1,2)),hi),"contradictory continuum bound rejected")
    # Analytic region: q0=.75, p in (.5,1), firm=1-p, joint=.5.
    edge=((Q(1,2),B/2),(O,B))
    tech={"name":"toy","slopes_in_x":["1/10","2/5"]}
    row=dict(cell=edge,zs=[toy()],lower=(m.ZERO,))
    ls=m.lines(row,edge,m.ZERO,"joint")
    eq(v.threshold(edge,edge,ls,"joint",Q(3,5),Q(2,5)),(),"fixed firm floor excluded")
    eq(v.threshold(edge,edge,ls,"firm",Q(3,5),Q(1,10)),(),"fixed joint floor excluded")
    check(bool(v.threshold(edge,edge,ls,"joint",Q(1,4),Q(1,2))),"boundary equality feasible in relative interior")
    eq(v.threshold(edge,edge,ls,"joint",Q(1,2),Q(2,5)),(),"excluded p=.5 cannot satisfy firm floor")
    # Inverse optimization: welfare floor=.5, exact open firm supremum=.5.
    best=[]
    inc,leaves,nn=v.optimize_root(row,tech,"firm",Q(1,2),Z,T,30,1000,lambda xy,k,f,j:best.append((xy,k,f,j)))
    check(Q(1,2)-T<=inc<Q(1,2),"analytic open supremum certified")
    check(all(x[2]>=0 and x[3]>=Q(1,2) and m.g.inside(edge,x[0]) for x in best),"exact feasible witnesses")
    check(max(x[2] for x in leaves)>=Q(1,2) and max(x[2] for x in leaves)<=inc+T,"analytic upper proof")
    ii,ll,nn=v.optimize_root(row,tech,"firm",Q(3,5),Z,T,30,1000,lambda *x:(_ for _ in ()).throw(AssertionError("infeasible witness")))
    eq(ii,Z,"unattainable fixed floor leaves incumbent unchanged")
    eq(len(ll),1,"root exclusion")
    eq(ll[0][1],"BOUND","upper exclusion not residual")
    eq(ll[0][2],T,"initial exclusion respects requested gap")
    # A true fixed firm floor reduces feasible p range; mutation ignoring it
    # accepts points outside. Joint objective is .5 on the remaining interior.
    c=[]
    ii,ll,nn=v.optimize_root(row,tech,"joint",Q(9,20),Z,T,30,1000,lambda xy,k,f,j:c.append((xy,k,f,j)))
    eq(ii,Q(1,2),"forward analytic constrained value")
    check(c and all(f>=Q(9,20) for xy,k,f,j in c),"every improvement meets true fixed firm floor")
    # Independent verifier raw-ledger toy, both constraints required.
    ar=dict(row=(Q(1,2),O,(Z,B),(Z,B)),poly=edge,lower={m.ZERO},zs={(((Z,Z,Z),(Z,Z,Z)),O,Q(1,2),O,0,1,1,Z)})
    au.frontier_leaf(ar,tech,edge,dict(kind="BOUND",upper=Q(2,5)),"joint",Q(3,5))
    au.frontier_leaf(ar,tech,edge,dict(kind="BOUND",upper=Q(1,10)),"firm",Q(3,5))
    reject(lambda:au.frontier_leaf(ar,tech,edge,dict(kind="BOUND",upper=Q(2,5)),"joint",Q(1,5)),"false joint bound rejected")
    reject(lambda:au.frontier_leaf(ar,tech,edge,dict(kind="BOUND",upper=Q(1,10)),"firm",Q(2,5)),"false firm bound rejected")
    reject(lambda:au.frontier_leaf(ar,tech,edge,dict(kind="RESIDUAL",upper=Q(1,10)),"firm",Z),"false residual ceiling rejected")
    # A proved easier threshold pair can justify harder pair, never reverse.
    cache={}
    au.frontier_leaf(ar,tech,edge,dict(kind="BOUND",upper=Q(2,5)),"joint",Q(3,5),cache)
    n=au.CACHE_HITS
    au.frontier_leaf(ar,tech,edge,dict(kind="BOUND",upper=Q(1,2)),"joint",Q(7,10),cache)
    eq(au.CACHE_HITS,n+1,"verified subset exclusion reused")
    reject(lambda:au.frontier_leaf(ar,tech,edge,dict(kind="BOUND",upper=Q(2,5)),"joint",Q(1,5),cache),"harder proof cannot exclude easier feasible pair")
    # Missing proof subtree remains rejected by the inherited independent tree checker.
    reject(lambda:au.a.audit_tree(ar,[dict(path="0",kind="BOUND",upper=O)],tech,None,lambda *x:None),"incomplete leaf cover rejected")
    print("PASS",C,"new semantic assertions")
if __name__=="__main__":tests()
