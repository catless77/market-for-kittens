"""Finite semantic fixtures are complementary to full exact certificate replay."""
from fractions import Fraction as Q
import model14 as m
import audit14 as u
from itertools import product
Z=Q(0);O=Q(1);B=Q(3,4);D=Q(1,400);T=Q(1,20);CC=m.CC;BAD=('harm','harm')
def run(x=m,a=u):
    n=0
    def ck(v,label):
        nonlocal n
        assert v,label;n+=1
    pcs=x.pieces(D);apcs=a.pieces(D)
    for i,pc in enumerate(pcs):
        ck(pc==apcs[i],'primary and independent piece endpoints')
        _,l,h,rl,rh=pc
        for s in (l,(l+h)/2,h):
            expected=(max(Z,s-D),min(T,s+D))
            ck(x.delivered(s,D)==expected,'physical clipping')
            ck((rl[0]+rl[1]*s,rh[0]+rh[1]*s)==expected,'piece exact rate interval')
    ck(x.pieces(Z)==(('middle',Z,T,(Z,O),(Z,O)),),'zero reduction')
    pc=pcs[1];rl,rh=pc[3:];box=x.domain(pc)
    def both(ls,point,expect,label):
        z=x.eliminate_rate(ls,rl,rh);w=a.project_rate(ls,rl,rh)
        ck(all(x.g.aff(l,point)>=0 for l in z)==expect,'primary '+label)
        ck(all(a.val(l,point)>=0 for l in w)==expect,'independent '+label)
    s=Q(1,40)
    both([(-s-D,Z,O)],(O,s),True,'upper endpoint equality')
    both([(-s-D-Q(1,10000),Z,O)],(O,s),False,'upper hull excludes excess')
    both([(s-D,Z,-O)],(O,s),True,'lower endpoint equality')
    both([(s-D-Q(1,10000),Z,-O)],(O,s),False,'lower hull excludes deficit')
    both([(-O,Z,Z)],(O,s),False,'vertical constraint retained')
    both([(-s,Z,O),(s-Q(1,10000),Z,-O)],(O,s),False,'crossed incompatible bounds')
    both([(-s,Z,O),(s,Z,-O)],(O,s),True,'singleton pure tie')
    # y and r must exist jointly, not independently at different corners.
    dev=((Z,-B,Z,O),(Z,B,Z,-O),(-s,Z,O,Z),(s,Z,-O,Z))
    raw=tuple((a0,b,e,c) for a0,b,c,e in dev)
    ck(x.geometry(dev,B,pc) is not None and a.geometry(raw,B,pc) is not None,'double projection retains singleton')
    bad=((-s-D-Q(1,10),Z,O,Z),)
    ck(x.geometry(bad,B,pc) is None and a.geometry(tuple((a0,b,e,c) for a0,b,c,e in bad),B,pc) is None,'double projection excludes impossible rate')
    def profile(f=O,j=O,prod=True,harm=False,coop=True,err=Z,worker=Z,team=Z):
        return ((worker,Z,Z,Z),(worker,Z,Z,Z),(f,Z,-team),j,O,prod,harm,coop,err)
    def row(ab,z,proj=(),ep=((),(),(),())):return ab,z,proj,ep
    def yes(pp,ft=Z,jt=Z,fee=Z,coop=False):return x.solve(pp,B,pc,fee,ft,jt,Q(1,50),coop) is not None
    def indep(pp,ft=Z,jt=Z,fee=Z):return not a.no_feasible(pp,B,pc,fee,ft,jt,Q(1,50))
    good=profile()
    ck(yes([[row(CC,good)]]) and indep([[row(CC,good)]]),'safe game')
    for corner in range(4):
        ep=[()]*4;ep[corner]=None;pp=[[row(CC,good,ep=tuple(ep))]]
        ck(not yes(pp),'primary mandatory corner '+str(corner))
        ck(not indep(pp),'independent mandatory corner '+str(corner))
    for poison in (profile(harm=True),profile(prod=False),profile(err=O)):
        pp=[[row(CC,good),row(BAD,poison,ep=(None,)*4)]]
        ck(not yes(pp),'primary interior bad response')
        ck(not indep(pp),'independent interior bad response')
    pp=[[row(CC,profile(f=Q(3,10),worker=-Q(1,5)))]]
    ck(not yes(pp) and not indep(pp),'signing twice')
    pp=[[row(CC,profile(j=Q(1,5)))]]
    ck(not yes(pp,jt=Q(3,20),fee=Q(1,10)) and not indep(pp,jt=Q(3,20),fee=Q(1,10)),'welfare fee subtraction')
    pp=[[row(CC,good),row(BAD,profile(f=Z,coop=False),ep=(None,)*4)]]
    ck(not yes(pp,ft=Q(1,10)) and not indep(pp,ft=Q(1,10)),'interior firm implication')
    # At the smallest nominal rate even the upper delivered rate is 2D
    # (middle region); team liability at r_high must not be omitted.
    pp=[[row(CC,profile(f=Q(3,1000),team=O))]]
    ck(not yes(pp) and not indep(pp),'high-rate liability at corner')
    # Synthetic actual full games; use strict dominant CC or a weak tied game.
    roles=a.a.ROLES
    def make_game(tie=False,worker=Q(1,10),team=Q(1),firm=Q(1,5)):
        game={}
        for ab in product(roles,repeat=2):
            aw=(worker if ab[0]==CC[0] or tie else -O,Z,Z,Z)
            bw=(worker if ab[1]==CC[1] or tie else -O,Z,Z,Z)
            game[ab]=(aw,bw,(firm,Z,-team),Q(1),O,True,False,ab==CC,Z)
        return game
    tech=x.techs()['linear'];q=B
    gs=[make_game()]
    stat,v=x.evaluate(gs,tech,Q(1,50),O,s,q,D)
    ck(stat=='PASS' and v['firm']==Q(1,5)-(s+D),'actual worst high rate')
    stat,w=a.actual(gs,tech,Q(1,50),O,s,q,D,Z)
    ck(stat=='PASS' and w['firm']==v['firm'],'independent worst high rate')
    ck(x.evaluate([make_game(tie=True)],tech,Q(1,50),O,s,q,D)[0]=='OTHER_WEAK_PURE','weak ties rejected')
    ck(a.actual([make_game(tie=True)],tech,Q(1,50),O,s,q,D,Z)[0]=='OTHER_WEAK_PURE','independent weak ties rejected')
    gs=[make_game(worker=-Q(1,10),firm=Q(1))]
    ck(x.evaluate(gs,tech,Q(1,50),O,s,q,D,k_fixed=Z)[0]=='PARTICIPATION','fixed signing not reoptimized')
    ck(x.evaluate(gs,tech,Q(1,50),O,s,q,D)[1]['signing']==Q(1,10),'endogenous signing deficit')
    ck(a.actual(gs,tech,Q(1,50),O,s,q,D,Z)[0]=='PARTICIPATION','independent insufficient signing')
    ck(x.evaluate(gs,tech,Q(1,50),O,T+D,q,D)[0]=='DOMAIN','nominal physical cap')
    ck(a.actual(gs,tech,Q(1,50),O,T+D,q,D,Z)[0]=='DOMAIN','independent nominal cap')
    print(f'PASS {n} targeted IV-M14 semantic assertions')
if __name__=='__main__':run()
