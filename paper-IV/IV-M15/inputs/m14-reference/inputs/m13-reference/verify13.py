"""Small executable semantics fixtures plus an actual continuous witness."""
from fractions import Fraction as Q
import model13 as x
import audit13 as u
Z=Q(0);O=Q(1);B=Q(3,4);CC=('cooperate','cooperate');BAD=('harm','harm');ALT=('improve','cooperate')
def run(m=x,a=u):
    n=0
    def ck(x,l):
        nonlocal n
        assert x,l;n+=1
    # In primary order (constant,p,t,y): pure interval y<=.7p is
    # impossible for positive p when q>=.8, but origin and t survive.
    for hi in (Q(4,5),O):
        pp=m.project([(Z,Q(7,10),Z,-O)],hi)
        ck(all(m.g.aff(l,(Z,Z))>=0 for l in pp),'origin retained')
        ck(any(m.g.aff(l,(O,Z))<0 for l in pp),'lower quality bound retained')
        aa=a.project([(Z,Q(7,10),-O,Z)],hi)
        ck(all(a.val(l,(Z,Z))>=0 for l in aa),'independent origin retained')
        ck(any(a.val(l,(O,Z))<0 for l in aa),'independent lower bound')
    pp=m.project([(Z,-Q(11,10),Z,O)],B)
    ck(any(m.g.aff(l,(O,Z))<0 for l in pp),'upper delivered quality retained')
    aa=a.project([(Z,-Q(11,10),O,Z)],B)
    ck(any(a.val(l,(O,Z))<0 for l in aa),'independent upper bound')
    pp=m.project([(-O,Z,Z,Z)],B);ck(m.simplify(pp) is None,'vertical constraint retained')
    aa=a.project([(-O,Z,Z,Z)],B);ck(a.simplify(aa) is None,'independent vertical retained')
    # y>=.9p and y<=.8p cannot both hold at positive p. A singleton
    # y=p is possible and must NOT be discarded as an open tie.
    pp=m.project([(Z,-Q(9,10),Z,O),(Z,Q(4,5),Z,-O)],B)
    ck(any(m.g.aff(l,(O,Z))<0 for l in pp),'cross-bound projection')
    aa=a.project([(Z,-Q(9,10),O,Z),(Z,Q(4,5),-O,Z)],B)
    ck(any(a.val(l,(O,Z))<0 for l in aa),'independent cross bounds')
    pp=m.project([(Z,-O,Z,O),(Z,O,Z,-O)],B)
    ck(all(m.g.aff(l,(O,Z))>=0 for l in pp),'singleton pure tie retained')
    aa=a.project([(Z,-O,O,Z),(Z,O,-O,Z)],B)
    ck(all(a.val(l,(O,Z))>=0 for l in aa),'independent singleton')
    s=m.state();exclude=m.conditional(s,((Z,-O,Z),),None)
    ck(len(exclude)==1,'strict projected complement')
    ck(m.intersect(exclude[0],[(Z,-O,Z)]) is None,'weak tie forbidden at boundary')
    ck(m.conditional(s,(),None)==[],'universal pure bad exclusion')
    ck(m.conditional(s,(),(Z,Z,Z))==[s],'firm equality allowed')
    st=(a.BOX,());p=a.conjunction(st,strong=((Z,O,Z),))
    ck(p is not None and a.conjunction(p,weak=((Z,-O,Z),)) is None,'independent strict feasibility')
    # Synthetic payoffs: both payoff vectors have zero slopes; profile tuple
    # layout beyond worker coefficient ordering is shared across implementations.
    def profile(f=Q(1),j=Q(1),prod=True,harm=False,coop=True,err=Z,worker=Z):
        return ((worker,Z,Z,Z),(worker,Z,Z,Z),(f,Z,Z),j,O,prod,harm,coop,err)
    good=profile()
    def row(ab,z,proj=(),ep=(),ep1=()):return ab,z,proj,ep,ep1
    def yes(pp,ft=Z,jt=Z,rate=None,fee=Z):
        return m.solve(pp,B,fee,ft,jt,Q(1,50),rate=rate) is not None
    def indep(pp,ft=Z,jt=Z,menu='continuous',fee=Z):
        return not a.no_feasible(pp,B,fee,ft,jt,Q(1,50),menu)
    base=[[row(CC,good)]]
    ck(yes(base) and indep(base),'safe complete projected game')
    for bad in [profile(harm=True),profile(prod=False),profile(err=O)]:
        pp=[[row(CC,good),row(BAD,bad,(),None,None)]]
        ck(not yes(pp),'interior bad pure profile rejected')
        ck(not indep(pp),'independent interior bad pure rejected')
    pp=[[row(CC,good),row(ALT,profile(f=Z,coop=False))]]
    ck(not yes(pp,ft=Q(1,10)),'all pure firm margin required')
    ck(not indep(pp,ft=Q(1,10)),'independent universal firm constraint')
    pp=[[row(CC,profile(f=Q(3,10),worker=-Q(1,5)))]]
    ck(not yes(pp),'own signing deducted twice')
    ck(not indep(pp),'independent signing deducted twice')
    pp=[[row(CC,profile(j=Q(1,5)))]]
    ck(not yes(pp,jt=Q(3,20),fee=Q(1,10)),'true optimistic fee welfare check')
    ck(not indep(pp,jt=Q(3,20),fee=Q(1,10)),'independent fee welfare check')
    pp=[[row(CC,good,(),None,())]]
    ck(not yes(pp) and not indep(pp),'mandatory lower endpoint response')
    pp=[[row(CC,good,(),(),None)]]
    ck(not yes(pp) and not indep(pp),'mandatory upper endpoint response')
    l=((-Q(1,40),Z,O),);pp=[[row(CC,good,l,l,l)]]
    ck(yes(pp) and indep(pp),'positive team feasible')
    ck(not yes(pp,rate=Z) and not indep(pp,menu='zero'),'zero rate exactly restricted')
    # Actual robust witness, with a nonzero interior rate, from H3 linear case.
    z=next(r for r in m.read(m.HERE/'m13-results/frontier.csv') if r['group']=='H3_all_cost_uncertain' and r['technology']=='linear' and r['objective']=='firm' and r['level']=='old99')
    p,t,q=map(Q,(z['pool'],z['team_rate'],z['q0']))
    ck(Z<t<m.T,'interior positive actual rate')
    gs=m.setup()[z['group'],z['schedule']];tech=m.techs()[z['technology']];cap=Q(m.groups()[z['group']]['false_cap'])
    v=m.exact(gs,tech,cap,p,t,q)
    ck(v is not None and all(Q(z[k])==w for k,w in v.items()),'actual payoff and response equality')
    ck(m.solve(m.prepare(gs,q),q,m.n.fee(tech,q),v['firm'],v['joint'],cap) is not None,'outer retains actual contract')
    data=a.a.load();raw=a.a.games(data,m.groups()[z['group']],z['schedule'])
    got=a.a.actual(raw,tech,cap,p,t,q,v['signing'])
    ck(all(got[k]==v[k] for k in got),'independent actual margins')
    ck(not a.no_feasible(a.prepare(raw,q),q,a.a.fee(tech,q),v['firm'],v['joint'],cap),'independent outer retains actual')
    ck(m.exact(gs,tech,cap,p,O,q) is None,'team cap actual check')
    print(f'PASS {n} targeted semantic assertions')
    return n
if __name__=='__main__':run()
