"""Small exact fixtures for the policy coordinate transform and boundary cases."""
from fractions import Fraction as Q
import model17 as m
N=0
def eq(x,y):
    global N
    assert x==y,(x,y);N+=1
def run(mod=m):
    global N
    N=0;z=Q(0);v=Q(1,1000);eps=Q(1,1000000)
    ref=dict(firm_lower=Q(2,10),firm_upper=Q(21,100),joint_upper=Q(1,2),joint_lower=Q(4,10),worker_a_ref=Q(3,10),worker_b_ref=Q(1,10))
    eq(mod.ALPHA,Q(99,100));eq(mod.EPS,eps)
    eq(mod.floors(ref,'reservation'),(z,z));eq(mod.floors(ref,'incumbent'),(Q(3,10),Q(1,10)))
    eq(mod.thresholds(ref,'reservation',v),(Q(201,1000),Q(496,1000),Q(211,1000)+eps,Q(496,1000),z,z))
    eq(mod.thresholds(ref,'incumbent',v),(Q(201,1000),Q(601,1000),Q(211,1000)+eps,Q(611,1000)+eps,Q(3,10),Q(1,10)))
    eq(mod.thresholds(ref,'reservation',z)[:4],(Q(1,5),Q(495,1000),Q(21,100)+eps,Q(495,1000)))
    for w in ('reservation','incumbent'):
        a=mod.adapter(ref,w,v);wa,wb=mod.floors(ref,w)
        eq(a['firm_lower']+eps,Q(201,1000));eq(a['firm_upper']+eps,Q(211,1000)+eps)
        eq(mod.ALPHA*a['joint_lower'],Q(496,1000));eq(mod.ALPHA*a['joint_upper'],Q(496,1000))
        eq(a['worker_a_ref'],Q(3,10));eq(a['worker_b_ref'],Q(1,10))
        eq((a['firm_lower']+eps,max(mod.ALPHA*a['joint_lower'],a['firm_lower']+eps+wa+wb),a['firm_upper']+eps,max(mod.ALPHA*a['joint_upper'],a['firm_upper']+eps+wa+wb),wa,wb),mod.thresholds(ref,w,v))
    x=dict(firm=Q(22,100),joint=Q(1,2))
    eq(mod.net(x,v),(Q(219,1000),Q(499,1000)))
    eq(mod.net(x,z),(x['firm'],x['joint']))
    eq(mod.surplus_before(x,ref,'reservation'),Q(5,1000))
    eq(mod.surplus_before(x,ref,'incumbent'),-Q(110001,1000000))
    xx=dict(firm=Q(21,100)+eps+Q(1,1000),joint=Q(6,10))
    eq(mod.surplus_before(xx,ref,'reservation'),v)
    tiers=('off','coarse','medium','fine','exact')
    eq(mod.classify({'off':'ACCEPTED'},tiers),'ADOPT')
    eq(mod.classify({'off':'EXCLUDED'},tiers),'UNRESOLVED')
    eq(mod.classify({n:'EXCLUDED' for n in tiers},tiers),'NO_ADOPT')
    eq(mod.classify(dict.fromkeys(tiers,'UNRESOLVED'),tiers),'UNRESOLVED')
    eq(mod.classify(dict(dict.fromkeys(tiers,'EXCLUDED'),exact='UNRESOLVED'),tiers),'UNRESOLVED')
    eq(mod.classify({},tiers),'UNRESOLVED')
    eq(mod.classify(dict(dict.fromkeys(tiers,'EXCLUDED'),exact='ACCEPTED'),tiers),'ADOPT')
    eq(mod.classify(dict(dict.fromkeys(tiers,'EXCLUDED'),alien='EXCLUDED'),tiers),'UNRESOLVED')
    return N
if __name__=='__main__':print('PASS',run(),'targeted exact policy assertions')
