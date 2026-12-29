"""Semantic fixtures for signed transfers, actor floors, common-transfer
compatibility and raw/primary correspondence."""
from fractions import Fraction as Q
import model16 as m,audit16 as a
from itertools import product
Z=Q(0);O=Q(1);B=Q(3,4);CC=m.CC;BAD=('harm','harm');D=Q(1,400)
def run(x=m,u=a):
    n=0
    def ck(v,label):
        nonlocal n
        assert v,label;n+=1
    c=Q(1,100);low=-Q(1,200);pc=x.pieces('medium',D)[1]
    ck(x.lower_transfer('bill_only',c)==low,'half total bill per worker')
    ck(x.lower_transfer('bill_only',Q(1))==-x.K,'contribution capacity')
    ck(x.lower_transfer('bill_only',Z)==Z,'zero bill no negative transfer')
    ck(x.lower_transfer('surplus',c)==-x.K,'unrestricted signed transfer cap')
    ck(x.pieces('off',Z)==(('off',Z,Z,(Z,Z),(Z,Z)),),'hard off exact zero')
    w=(Q(1,20),Q(2,25));wa=Q(1,25);wb=Q(1,50)
    h=x.min_transfer(w,wa,wb,-Q(1,50));ck(h==-Q(1,100),'actor A constrains signed transfer')
    ck(x.min_transfer(w,Z,Q(7,100),-Q(1,50))==-Q(1,100),'actor B constrains signed transfer')
    ck(x.min_transfer(w,Z,Z,low)==low,'bill cap constrains signed transfer')
    ck(x.project_account(Q(1,10),Q(1,4),w,h,c)==(Q(11,100),Q(24,100),Q(4,100),Q(7,100)),'budget-balanced single cost and two workers')
    def profile(f=O,j=O,aw=Z,bw=Z,prod=True,harm=False,coop=True,err=Z,team=Z):
        return ((aw,Z,Z,Z),(bw,Z,Z,Z),(f,Z,-team),j,O,prod,harm,coop,err)
    def row(ab,z,proj=(),ep=((),(),(),())):return ab,z,proj,ep
    def yes(pp,f=Z,j=Z,c=Z,l=Z,wa=Z,wb=Z,coop=False):return x.solve(pp,B,pc,Z,f,j,Q(1,50),l,wa,wb,c,coop) is not None
    def indep(pp,f=Z,j=Z,c=Z,l=Z,wa=Z,wb=Z):return not u.no_feasible(pp,B,pc,Z,f,j,Q(1,50),c,l,wa,wb)
    def both(pp,result,label,**kw):
        ck(yes(pp,**kw)==result,'primary '+label);ck(indep(pp,**kw)==result,'raw '+label)
    good=[[row(CC,profile(f=Q(1,10),aw=Q(1,20),bw=Q(1,20)))]]
    both(good,True,'signed transfer admits otherwise excluded floor',f=Q(3,20),l=-Q(1,20))
    both(good,False,'bill bound limits negative transfer',f=Q(3,20),l=low,c=c)
    both(good,False,'resource cost must be charged to firm',f=Q(1,10),c=c)
    both(good,False,'resource cost must be charged to joint',j=O,c=c)
    # Two distinct viable optional-profile candidates with identical
    # local deficits: checking only the optimistic pre-transfer condition
    # cannot prove the true corner firm floor after its expense.
    opt=profile(f=Q(3,20),aw=-Q(1,20),bw=-Q(1,20))
    pp=[[row(CC,opt),row(('improve','cooperate'),opt)]]
    both(pp,False,'optional corner resource cost with positive required transfer',f=Q(1,20),c=c)
    pp=[[row(CC,profile(f=Q(1,10),aw=Q(1,10),bw=Q(1,100)))]]
    both(pp,False,'separate actor B guarantee',f=Q(1,50),c=c,wa=Q(9,100),wb=Q(1,20),l=-x.K)
    pp=[[row(CC,profile(f=Q(1,10),aw=Q(1,100),bw=Q(1,10)))]]
    both(pp,False,'separate actor A guarantee',f=Q(1,50),c=c,wa=Q(1,20),wb=Q(9,100),l=-x.K)
    pp=[[row(CC,profile(f=Q(1,10),aw=Q(3,50),bw=Q(3,50)))],[row(CC,profile(f=Q(2,5)))]]
    both(pp,False,'one transfer across forced corners and scenarios',f=Q(1,20),wa=Q(1,20),wb=Q(1,20),l=-x.K)
    pp=[[row(CC,profile()),row(BAD,profile(harm=True),ep=(None,)*4)]]
    both(pp,False,'interior harmful weak pure profile excluded',l=-x.K)
    for i in range(4):
        corners=[()]*4;corners[i]=None
        both([[row(CC,profile(),ep=tuple(corners))]],False,'mandatory corner '+str(i))
    # Actual complete games, no hidden profile ties. Constant worker payoffs,
    # nonnegative team incidence; joint ledger is conserved at every outcome.
    def make_game(tie=False):
        game={}
        for ab in product(u.a.ROLES,repeat=2):
            aw=Q(1,10) if ab[0]==CC[0] or tie else -O
            bw=Q(1,10) if ab[1]==CC[1] or tie else -O
            f=Q(1,5)
            game[ab]=((aw,Z,Z,Z),(bw,Z,Z,Z),(f,Z,Z),f+aw+bw,O,True,False,ab==CC,Z)
        return game
    tech=x.m.techs()['linear'];gs=[make_game()];wa=Q(3,50);wb=Q(7,100)
    z=x.evaluate(gs,tech,Q(1,50),O,Q(1,40),B,D,-x.K,wa,wb,c)
    ck(z and z['transfer']==-Q(3,100),'actual actor B binding')
    ck(z['firm']==Q(1,4) and z['joint']==Q(39,100),'actual net surplus')
    v=u.raw_actual(gs,tech,Q(1,50),O,Q(1,40),B,D,z['transfer'],-x.K,wa,wb,c)
    ck(all(z[k]==q for k,q in v.items()),'independent exact actor margins')
    ck(x.evaluate([make_game(True)],tech,Q(1,50),O,Q(1,40),B,D,-x.K,wa,wb,c) is None,'actual weak tie rejected')
    ck(x.evaluate(gs,tech,Q(1,50),O,Q(1,40),B,D,low,Z,Z,c,h_fixed=-Q(1,100)) is None,'actual fixed contribution cap')
    ck(x.evaluate(gs,tech,Q(1,50),O,Q(1,40),B,D,-x.K,wa,wb,c,h_fixed=-Q(1,20)) is None,'actual actor floor checked')
    print(f'PASS {n} targeted IV-M16 semantic assertions')
if __name__=='__main__':run()
