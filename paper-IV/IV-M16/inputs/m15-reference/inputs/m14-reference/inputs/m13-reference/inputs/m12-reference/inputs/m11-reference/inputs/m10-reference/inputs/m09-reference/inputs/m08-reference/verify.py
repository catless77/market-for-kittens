"""Small executable semantic witnesses for lifted geometry and institution rules."""
from fractions import Fraction as Q
from types import SimpleNamespace
from itertools import product
import geometry as g,model8 as m,experiment as e,audit
n=0
def eq(a,b,label):
    global n
    assert a==b,(label,a,b);n+=1
def check(b,label):eq(bool(b),True,label)
class Toy(SimpleNamespace):
    def firm(self,fee):return (self.f[0]-fee*self.d,self.f[1],self.f[2])
def synthetic(**kw):
    d=dict(a=(Q(0),Q(0),Q(1)),b=(Q(2),Q(0),Q(0)),f=(Q(1),Q(0),Q(0)),j=Q(3),d=Q(1),uf=Q(3,10),ff=Q(0),harm=False,prod=True,coop=True,error=Q(0))
    return Toy(**{**d,**kw})
def geometry():
    p=g.P;z=Q(0);h=Q(1,2)
    eq(g.clip(g.TRI,(-h,Q(1),z)),((h,z),(p,z),(p,p),(h,h)),"exact clipped trapezoid")
    eq(g.feasible(g.TRI,[(z,z,-Q(1))]),(),"closure-only lower edge excluded")
    cell=((h,z),(h,h))
    eq(g.feasible(cell,[(z,z,-Q(1))]),(),"edge endpoint excluded")
    eq(g.feasible(((h,z),),[(z,z,-Q(1))]),((h,z),),"singleton admitted")
    eq(g.projection(g.TRI,g.TRI),(z,Q(1),False,False),"face ratio excludes boundaries")
    eq(g.projection(((h,h),(p,p)),((h,h),(p,p))),(Q(1),Q(1),True,True),"line ratio attained")
    eq(g.projection((g.ORIGIN,),(g.ORIGIN,)),None,"zero pool unidentified")
    eq(g.unions([(z,h,True,False),(h,Q(1),False,True)]),[(z,h,True,False),(h,Q(1),False,True)],"preserve excluded singleton")
    eq(g.unions([(z,h,True,False),(h,h,True,True),(h,Q(1),False,True)]),[(z,Q(1),True,True)],"singleton joins interval")
    eq(g.unions([(z,h,True,True),(Q(3,4),Q(1),True,True)]),[(z,h,True,True),(Q(3,4),Q(1),True,True)],"positive gap preserved")
    for lines in ([],[(-h,Q(1),z)],[(z,-h,Q(1)),(-h,Q(1),z)],[(-h,Q(1),z),(-h,z,Q(1)),(z,-h,Q(1))]):
        eq(g.cells(lines),audit.arrange(lines),"independent exact topology")
    eq(g.interval_text([(z,h,False,True)]),"(0,1/2]","closure format")

def ledger():
    data=m.load();key=next(k for k in data if k[0]=="reviewed");raw=data[key]["cooperate","harm"]
    v=lambda k:Q(raw[k]);p,q,t,c,fee=map(Q,("2/5","3/4","1/10","3/2","1/20"))
    z=m.Profile(raw,t,c)
    for l,actor in ((z.a,"A"),(z.b,"B")):
        eq(g.aff(l,(p,p*q)),v("worker_"+actor+"_before_bonus")+t*v("team_output")/2+p*((1-q)*v("raw_"+actor)+q*v("credit_"+actor)),"lifted worker")
    eq(g.aff(z.firm(fee),(p,p*q)),v("firm_before_bonus")-(c-1)*v("monitor_review_cost")-t*v("team_output")-p*v("eligible_discounted_slots")-fee*v("eligible_discounted_slots"),"quality fee and payroll")
    eq(z.j,v("joint_nominal")-(c-1)*v("monitor_review_cost"),"joint cost")
    eq((z.harm,z.prod,z.coop,z.error),(bool(int(raw["harm"])),bool(int(raw["productive"])),bool(int(raw["mutual_cooperation"])),v("expected_false_victims")),"screen flags")
    eq(g.aff(z.a,(p,Q(0))),v("worker_A_before_bonus")+t*v("team_output")/2+p*v("raw_A"),"raw endpoint")
    eq(g.aff(z.a,(p,p)),v("worker_A_before_bonus")+t*v("team_output")/2+p*v("credit_A"),"credited endpoint")
    # Positive signing transfer of .15/worker is unaffordable with .20 firm
    # headroom (must charge .30, not .15). All inequalities tested at point.
    p=(Q(1),Q(1));toy=synthetic(a=(Q(15,100),Q(0),Q(0)),b=(Q(15,100),Q(0),Q(0)),f=(Q(1,5),Q(0),Q(0)))
    eq(g.feasible((p,),m.constraints([toy],Q(0))),(),"both transfers cost")
    toy.f=(Q(1,2),Q(0),Q(0));check(g.feasible((p,),m.constraints([toy],Q(0))),"affordable transfer")
    eq(g.feasible((p,),m.constraints([toy],Q(0),fixed_k=Q(0))),(),"fixed zero transfer enforced")
    eq(g.feasible((p,),m.constraints([toy],Q(0),cap=Q(9,10))),(),"quality cap")
    # A pure tie in one game must retain every weak best response.
    tie=synthetic(a=(Q(0),)*3,b=(Q(0),)*3)
    gg={ab:tie for ab in product(m.ROLES,repeat=2)}
    eq(len(m.response(gg,p)),16,"weak ties retained")
    gg["harm","harm"]=synthetic(a=(Q(0),)*3,b=(Q(0),)*3,harm=True)
    eq(m.screen({"case/3/private_free/1":gg},p,Q(1,50))[0],"HARM_RESPONSE","reject any harmful tied response")
    gg["harm","harm"]=synthetic(a=(Q(0),)*3,b=(Q(0),)*3,prod=False)
    eq(m.screen({"case/3/private_free/1":gg},p,Q(1,50))[0],"NONPRODUCTIVE_RESPONSE","reject tied nonproductive")
    gg["harm","harm"]=synthetic(a=(Q(0),)*3,b=(Q(0),)*3,error=Q(3,100))
    eq(m.screen({"case/3/private_free/1":gg},p,Q(1,50))[0],"FALSE_DISCIPLINE_CAP","error cap")
    gg["harm","harm"].error=Q(1,50)
    eq(m.screen({"case/3/private_free/1":gg},p,Q(1,50))[0],"SCREEN_PASS","weak cap equality")
def bands():
    z=synthetic();screened=[(c,[z]) for c in g.cells([])]
    eq(e.fee_headroom(screened,Q(2)),(1,"1",1,0),"exact affordable fee")
    eq(e.robust_band(screened,Q(0)),("3/4","0","2/5",1,"1","[2/5,1]"),"fixed-contract continuous band")
    a,b=(Q(1,2),Q(1,2)),(Q(1),Q(1))
    z=synthetic(a=(Q(2),Q(0),Q(0)),f=(Q(1),-Q(1),Q(0)))
    eq(e.fee_headroom([((a,b),[z])],Q(2)),(1,"1/2",0,0),"open fee supremum")
    eq(e.fee_headroom([((a,b),[z])],Q(1,4)),(1,"1/4",1,1),"censoring explicitly reported")
if __name__=="__main__":
    geometry();ledger();bands();print("PASS",n,"new semantic assertions")
