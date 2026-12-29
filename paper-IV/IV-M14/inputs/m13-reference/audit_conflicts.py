"""Independent complete cover replay for simultaneous true-retention exclusions."""
from pathlib import Path
from fractions import Fraction as Q
from collections import defaultdict
from itertools import product
import sys,json
import audit13 as u
a=u.a;H=u.H;R=u.R
def run(path=R/'simultaneous99.csv'):
    d8=json.loads((a.M08/'inputs/design.json').read_text());d9=json.loads((a.M09/'inputs/design.json').read_text())
    groups={g['name']:g for g in d8['groups']};techs={t['name']:t for t in d9['technologies']};data=a.load()
    rr=u.key(u.read(R/'frontier.csv'),['group','technology','objective','level'])
    by=defaultdict(list)
    for z in u.read(path):by[z['group'],z['technology'],z['schedule']].append(z)
    total=0
    for g,t in product(d9['groups'],techs):
        ft=Q(99,100)*Q(rr[g,t,'firm','benchmark']['lower']);jt=Q(99,100)*Q(rr[g,t,'joint','benchmark']['lower']);cap=Q(groups[g]['false_cap']);tech=techs[t]
        for sch in d9['schedules']:
            gs=a.games(data,groups[g],sch);qmax=a.cap_quality(gs,tech,jt,cap)
            rs=u.key(by.pop((g,t,sch)),['path'])
            def check(z):
                u.eq(Q(z['firm_threshold']),ft,'firm LOWER benchmark threshold')
                u.eq(Q(z['joint_threshold']),jt,'welfare LOWER benchmark threshold')
            if qmax is None:
                u.eq(set(rs),{('',)},'empty cap cover');z=rs[('',)];check(z)
                u.eq(z['kind'],'NO_WELFARE_CAP','physical exclusion')
                u.check(not z['q_lo'] and not z['q_hi'],'empty cap has no fake endpoints');total+=1;continue
            todo=[('',u.B,qmax)]
            while todo:
                p,l,h=todo.pop();z=rs.pop((p,),None)
                if z is None:
                    u.check(any(k[0].startswith(p+'0') for k in rs) and any(k[0].startswith(p+'1') for k in rs),'both quality halves')
                    mid=(l+h)/2;todo.extend([(p+'0',l,mid),(p+'1',mid,h)]);continue
                check(z);u.eq(z['kind'],'EXCLUDED','no residual')
                u.eq(Q(z['q_lo']),l,'left');u.eq(Q(z['q_hi']),h,'right')
                u.check(u.no_feasible(u.prepare(gs,h),h,a.fee(tech,l),ft,jt,cap),'independent simultaneous conflict exclusion');total+=1
            u.check(not rs,'no orphan leaves')
    u.check(not by,'no extra conflict rows')
    print(f'PASS 15 simultaneous true-99% exclusions, {total} exact leaves, {u.N+a.N} independent assertions')
if __name__=='__main__':run(Path(sys.argv[1]) if len(sys.argv)>1 else R/'simultaneous99.csv')
