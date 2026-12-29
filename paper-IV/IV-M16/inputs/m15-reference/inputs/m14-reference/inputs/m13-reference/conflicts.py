"""Simultaneous 99%-of-TRUE-optimum exclusion via lower benchmark thresholds.
All schedules and continuous team rates/pools are covered.
"""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys
import model13 as x
H=x.HERE;R=H/'m13-results'
def run(out=R/'simultaneous99.csv'):
    rr={(z['group'],z['technology'],z['objective'],z['level']):z for z in x.read(R/'frontier.csv')}
    data=x.setup();rows=[]
    for gn in x.n.design()['groups']:
        for tn,tech in x.techs().items():
            f=Q(99,100)*Q(rr[gn,tn,'firm','benchmark']['lower']);j=Q(99,100)*Q(rr[gn,tn,'joint','benchmark']['lower'])
            cap=Q(x.groups()[gn]['false_cap']);key=dict(group=gn,technology=tn,firm_threshold=f,joint_threshold=j);count=0
            for sch in x.n.design()['schedules']:
                games=data[gn,sch];qh=x.qcap(games,tech,j,cap)
                if qh is None:
                    rows.append(dict(**key,schedule=sch,path='',q_lo='',q_hi='',kind='NO_WELFARE_CAP'));count+=1;continue
                stack=[('',x.B,qh)]
                while stack:
                    path,lo,hi=stack.pop()
                    if x.solve(x.prepare(games,hi),hi,x.n.fee(tech,lo),f,j,cap) is None:
                        rows.append(dict(**key,schedule=sch,path=path,q_lo=lo,q_hi=hi,kind='EXCLUDED'));count+=1;continue
                    # An unclosed branch is not permitted to masquerade as
                    # an exclusion. The predeclared depth was sufficient.
                    assert len(path)<20 and lo<hi,('unresolved conflict',gn,tn,sch,path)
                    mid=(lo+hi)/2
                    stack.extend([(path+'0',lo,mid),(path+'1',mid,hi)])
            print('PASS simultaneous 99%',gn,tn,count,flush=True)
    with open(out,'w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
    print('PASS all 15 simultaneous-threshold exclusions;',len(rows),'exact cover leaves')
if __name__=='__main__':run(Path(sys.argv[1]) if len(sys.argv)>1 else R/'simultaneous99.csv')
