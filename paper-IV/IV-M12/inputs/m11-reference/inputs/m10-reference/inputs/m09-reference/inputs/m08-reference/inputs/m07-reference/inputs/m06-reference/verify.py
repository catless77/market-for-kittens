"""Semantic witnesses; independent, exact fractions, no tolerance."""
from dataclasses import replace
from fractions import Fraction as Q
from itertools import product
import model as x
import regions as r

A=x.Aff; Z=x.ZERO; R=x.ROLES; K=tuple(product(R,repeat=2))
count=0
def check(p,msg):
    global count
    if not p:raise AssertionError(msg)
    count+=1
def reject(f,msg):
    try:f()
    except (ValueError,AssertionError):check(True,msg)
    else:check(False,msg)
def g(a=0,b=0,f=1,harm=False,prod=True,err=0,co=True):
    vals=[z if isinstance(z,A) else A(Q(z)) for z in (a,b,f)]
    return x.GameProfile(*vals,vals[0]+vals[1]+vals[2],harm,prod,Q(err),co)
def full(z):return {k:z for k in K}
def sc(z,u=0,f=0,name="case"):return (name,full(z),Q(u),Q(f))

def moments():
    w=x.world(x.CONTEXTS[0]);eng=x.MomentEngine(w,("single","single"),("cooperate","harm"))
    a=x.x.Person(x.v.employed(w.base))
    b=x.x.Person(x.m.State(x.b.mint(w.base.base.fixed.cash)))
    c=w.contracts[w.contract]
    for t,state in [(1,(a,a,False)),(2,(a,b,False)),(1,(b,b,False))]:
        l,h,u=eng.joint_moments(state,t)
        # Compare actual inherited local ledgers and transition distributions.
        left,right=x.x.Engine(w,("single","single"),("cooperate","harm")).joint(state,t)
        check((l,h)==(left,right),"same inherited local transition/reward")
        if state[0].base.core.status==state[1].base.core.status=="E":
            aa,ra,ya,sa=eng.base(state[0],t,0);ab,rb,yb,sb=eng.base(state[1],t,1)
            rawslots=x.v.slot_pair(w.base,ya,yb,sa,sb,eng.xpol[0](x.v.interaction_menu(a.observed(),True,w.base,aa)),eng.xpol[1](x.v.interaction_menu(a.observed(),True,w.base,ab)),True)
            check(u[0]==1 and u[1]+u[2]==1 and u[3]+u[4]==1,"one unit active allocation")
            check(u[-1]==sum(s.score for s in rawslots),"team output is inherited realized output")
            check(u[1:3]==x.v.bonuses(rawslots[0].score,rawslots[1].score,replace(w.base.scheme,pool=Q(1),relative_weight=Q(1))),"raw channel independently computed")
            check(u[1:3]!=u[3:5],"asymmetric channel witness")
        else:check(u==(Z,)*6,"no bonus or team output outside pair")
    z=x.evaluate_moments(w,3,("cooperate","harm"))
    q=z.base[2];aa,bb=z.base[:2]
    check(z.base==x.x.evaluate(w,3,rules=("cooperate","harm")),"exact M05 reduction")
    check(z.raw_a+z.raw_b==z.credit_a+z.credit_b==z.exposure>0,"expected conservation")
    check(z.swap().swap()==z,"orientation involution")
    reject(lambda:replace(z,raw_a=z.raw_a+1),"reject inconsistent raw moment")
    reject(lambda:replace(z,credit_a=z.credit_a+z.credit_b/2,credit_b=z.credit_b/2),"reject mismatched credited predecessor")
    p=x.profile(z,Q(1),Q(1),Z)
    check(p.a.at(x.POOL)==aa["net_U"] and p.b.at(x.POOL)==bb["net_U"] and p.firm.at(x.POOL)==q["net_primary_firm"] and p.joint.at(x.POOL)==q["net_joint"],"nominal exact payoff")
    for acc,cost,t,budget in product(map(Q,(0,"1/4",1)),map(Q,(1,"3/2")),map(Q,(0,"1/10")),map(Q,(0,"2/5","6/5"))):
        p=x.profile(z,acc,cost,t)
        reward=t*z.team_output
        check(p.a.at(budget)==aa["net_U"]-aa["bonus"]+budget*((1-acc)*z.raw_a+acc*z.credit_a)+reward/2,"exact A transfer")
        check(p.b.at(budget)==bb["net_U"]-bb["bonus"]+budget*((1-acc)*z.raw_b+acc*z.credit_b)+reward/2,"exact B transfer")
        check(p.firm.at(budget)==q["net_primary_firm"]+q["bonus_pool_paid"]-budget*z.exposure-reward-(cost-1)*(q["monitor_cost"]+q["review_cost"]),"firm pays both types")
        check(p.joint.at(budget)==q["net_joint"]-(cost-1)*(q["monitor_cost"]+q["review_cost"]),"transfers cannot create surplus")
    reject(lambda:x.profile(z,Q(2),Q(1),Z),"invalid accuracy")
    check(x.fallback(x.CONTEXTS[0])[2]==2*x.fallback(x.CONTEXTS[0])[0]+x.fallback(x.CONTEXTS[0])[1],"fallback aggregate accounting")

def geometry():
    I=r.Interval
    check(r.constrain(I(Q(0),Q(1),False,False),A(-Q(1),Q(1))) is None,"open endpoint intersection empty")
    check(r.constrain(I(Q(0),Q(1)),A(-Q(1),Q(1)))==I(Q(1),Q(1)),"closed endpoint retained")
    check(r.constrain(I(Q(0),Q(1)),A(Q(1,2),-Q(1)))==I(Q(0),Q(1,2)),"negative slope direction")
    check(r.constrain(I(Q(0),Q(1),False,False),A(Q(0),Q(1)))==I(Q(0),Q(1),False,False),"preserve strict endpoint")
    check(r.constrain(I(Q(0),Q(1)),A(-Q(1))) is None,"impossible constant")
    check(r.constrain(I(Q(0),Q(1)),A())==I(Q(0),Q(1)),"zero line")
    check(I(Q(0),Q(1),False,False).witness()==Q(1,2),"interior witness")
    check(r.participation(I(0,1),[A(Q(1,4))],[]) is None,"transfer cap")
    check(r.participation(I(0,1),[A(Q(1,10),Q(1,2))],[A(Q(3,10),-Q(1,2))])==I(0,Q(1,5)),"affine lower-upper root")
    check(r.participation(I(0,1),[A(Q(3,20))],[A(Q(1,10))]) is None,"no common transfer")
    check(r.participation(I(0,1),[],[A(-Q(1,10))]) is None,"signing transfer cannot be negative")
    tie=full(g())
    check(len(r.pure(tie,Q(0)))==16,"all weak ties")
    mp={(a,b):g(int(R.index(a)%2==R.index(b)%2),int(R.index(a)%2!=R.index(b)%2)) for a,b in K}
    check(not r.pure(mp,Q(0)),"matching pennies no pure")
    switch={(a,b):g(A(-Q(1,2),Q(1)) if a=="harm" else 0,int(b=="neutral")) for a,b in K}
    check(set(r.pure(switch,Q(1,2)))=={(a,"neutral") for a in R},"tie across all A rules, only B best responses")
    check(r.pure(switch,Q(3,4))==(("harm","neutral"),),"both actors' deviations checked")
    expect=[I(Q(0),Q(0)),I(Q(0),Q(1,2),False,False),I(Q(1,2),Q(1,2)),I(Q(1,2),r.MAX_POOL,False,False),I(r.MAX_POOL,r.MAX_POOL)]
    check(list(r.cells([switch]))==expect,"complete open cells and singleton roots")
    z=I(Q(0),Q(1))
    cap=Q(1,50)
    def ast(s):return r.analyze(z,s,cap)
    check(ast([("none",mp,0,0)])[0]=="UNRESOLVED_NO_PURE","absence unresolved")
    bad=dict(tie);bad["harm","harm"]=g(harm=True)
    check(ast([("harm-tie",bad,0,0)])[0]=="HARM_RESPONSE","reject harmful tied response")
    check(ast([sc(g(prod=False))])[0]=="NONPRODUCTIVE_RESPONSE","productivity screen")
    check(ast([sc(g(err=Q(1,40)))])[0]=="FALSE_DISCIPLINE_CAP","error cap")
    check(ast([sc(g(err=cap))])[0]=="FEASIBLE","weak cap equality")
    check(ast([sc(g(a=-Q(1,10),b=-Q(1,10),f=Q(3,20)))])[0]=="PARTICIPATION","two signing transfers charged to firm")
    check(ast([sc(g(b=-Q(1,4)))])[0]=="PARTICIPATION","B participation enforced")
    check(ast([sc(g(a=-Q(3,20),f=1),name="workers"),sc(g(f=Q(1,5)),name="firm")])[0]=="PARTICIPATION","common k across scenarios")
    check(ast([sc(g()),sc(g(harm=True),name="other")])[0]=="HARM_RESPONSE","all scenarios")
    tag,region,wit,_=ast([sc(g(a=-Q(1,10),b=-Q(1,10),f=Q(1,5)))])
    check(tag=="FEASIBLE" and wit[1]==wit[2]==Q(1,10) and wit[3]==wit[4]==0,"exact binding signing transfer")
    check(ast([sc(g(a=1,b=1,f=1),u=1,f=1)])[0]=="FEASIBLE","participation equality")

if __name__=="__main__":
    moments();geometry();print("PASS",count,"semantic assertions")
