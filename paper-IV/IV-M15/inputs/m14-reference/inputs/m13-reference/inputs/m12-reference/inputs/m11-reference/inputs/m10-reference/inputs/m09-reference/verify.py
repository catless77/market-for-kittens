"""Small executable semantic examples independent of the empirical experiment."""
from types import SimpleNamespace
from itertools import product
from fractions import Fraction as Q
import model9 as n
Z=Q(0);O=Q(1);B=n.BASE;K=n.KNOT
C=0
def eq(a,b,label):
    global C
    assert a==b,(label,a,b);C+=1
def check(x,label):eq(bool(x),True,label)
def toy(**over):
    d=dict(a=(Z,Z,Z),b=(Z,Z,Z),f=(O,-O,Z),j=O,d=O,uf=Z,ff=Z,harm=False,prod=True,coop=True,error=Z)
    return SimpleNamespace(**{**d,**over})
def tests():
    iv=n.Interval(B,O,False,True)
    eq(iv.contains(B),False,"open endpoint not contained")
    eq(iv.contains(O),True,"closed endpoint contained")
    eq(n.cut(iv,(-B,O)),iv,"preserve open boundary")
    eq(n.cut(iv,(B,-O)),None,"excluded endpoint not feasible")
    eq(n.cut(n.Interval(B,O),(B,-O)),n.point(B),"closed singleton feasible")
    eq(n.cut(iv,(-O,Z)),None,"constant infeasible")
    eq(n.cut(iv,(Z,Z)),iv,"weak zero accepted")
    eq(n.cut(iv,(-K,O)),n.Interval(K,O),"new lower endpoint included")
    eq(n.cut(iv,(K,-O)),n.Interval(B,K,False,True),"new upper endpoint included")
    eq(n.prune([(O,Z),(Z,Z)],False),((Z,Z),),"lower envelope")
    eq(n.prune([(O,Z),(Z,Z)],True),((O,Z),),"upper envelope")
    v,i,_=n.optimum(iv,[(Z,-O)])
    eq(v,-B,"open supremum");eq(i,None,"not attained")
    v,i,_=n.optimum(iv,[(Z,O),(2*K,-O)])
    eq(v,K,"interior crossing");eq(i,n.point(K),"interior maximum")
    v,i,_=n.optimum(iv,[(O,Z)])
    eq(i,iv,"flat attaining set")
    # Pure response ties across exact q=7/8: A picks neutral if q<=7/8,
    # improve if q>=7/8; B picks neutral strictly.
    game={}
    for a,b in product(n.m.ROLES,repeat=2):
        av=(K,Z,-O) if a=="neutral" else (Z,Z,Z) if a=="improve" else (-O,Z,Z)
        bv=(Z,Z,Z) if b=="neutral" else (-O,Z,Z)
        game[a,b]=toy(a=av,b=bv,prod=a!="neutral",coop=a=="improve")
    cells=n.cells({"s":game},O)
    eq(len(cells),5,"singleton plus open cells")
    eq(cells[2][1]["s"],(("improve","neutral"),("neutral","neutral")),"weak ties retained")
    eq(cells[1][1]["s"],(("neutral","neutral"),),"lower response")
    eq(cells[3][1]["s"],(("improve","neutral"),),"upper response")
    s=n.suffix({"s":game},cells,O,Q(1,50))
    eq(s[2][1],"NONPRODUCTIVE_RESPONSE","tie rejects guarantee")
    eq(s[3][1],"SCREEN_PASS","strict improvement after tie")
    check(s[3][2],"all cooperative after tie")
    # Nominal low-quality good but high-quality harmful.
    game["improve","neutral"].harm=True
    eq(n.suffix({"s":game},cells,O,Q(1,50))[0][1],"HARM_RESPONSE","all delivered qualities checked")
    game["improve","neutral"].harm=False
    game["improve","neutral"].error=Q(1,50)
    eq(n.classify(cells[3][1],{"s":game},Q(1,50)),"SCREEN_PASS","weak false cap")
    game["improve","neutral"].error=Q(3,100)
    eq(n.classify(cells[3][1],{"s":game},Q(1,50)),"FALSE_DISCIPLINE_CAP","false cap violation")
    eq(n.classify({"s":()},{"s":game},Q(1,50)),"UNRESOLVED_NO_PURE","missing pure response")
    # Robust participation must consider upper endpoint as well as variable lower.
    z=toy(a=(O,Z,-O),b=(O,Z,Z),uf=Q(1,10))
    gs={"s":{("improve","improve"):z}}
    cs=[(n.Interval(B,O),{"s":(("improve","improve"),)})]
    r=n.suffix(gs,cs,O,Q(1,50))[0]
    eq(max(n.val(l,B) for l in r[4]),Q(1,10),"upper endpoint worker deficit")
    z=toy(a=(-O,Z,O),b=(O,Z,Z));gs={"s":{("improve","improve"):z}}
    r=n.suffix(gs,cs,O,Q(1,50))[0]
    eq(max(n.val(l,B) for l in r[4]),O-B,"variable floor worker deficit")
    # Expense per discounted slot, both transfer recipients, cap.
    z=toy(d=Q(2),f=(Q(3),-Q(2),Z),j=Q(4),ff=Q(1,5),uf=Q(1,10))
    f,j=n.economics([z],Q(1,2),(Q(1,10),Z))
    eq(f,((Q(8,5),Z),),"incident fee and pool")
    eq(j,((Q(17,5),Z),),"joint fee only")
    lower=((Q(3,20),Z),)
    eq(n.feasible(iv,lower,((Q(1,5),Z),)),None,"two workers require .3 firm margin")
    eq(n.feasible(iv,((Q(21,100),Z),),((O,Z),)),None,"signing cap")
    eq(n.feasible(iv,lower,((Q(3,10),Z),)),iv,"weak firm equality")
    eq(n.margins(B,lower,(((Q(1,2),Z),),((O,Z),))),(Q(3,20),Q(1,5),O),"net firm pays twice and joint unchanged")
    tech={"slopes_in_x":["1/10","2/5"]}
    for q,f in [(B,Z),(K,Q(1,20)),(Q(9,10),Q(9,100)),(O,Q(1,4))]:
        eq(n.fee(tech,q),f,"continuous convex fee")
    # Near witness must be feasible and achieve the promised approximation.
    sup,att,q=n.optimum(iv,[(O,-O)])
    q=n.near(iv,q,[(O,-O)],sup)
    check(iv.contains(q) and O-q>=Q(99,100)*sup,"near witness not excluded")
    print("PASS",C,"new semantic assertions")
if __name__=="__main__":tests()
