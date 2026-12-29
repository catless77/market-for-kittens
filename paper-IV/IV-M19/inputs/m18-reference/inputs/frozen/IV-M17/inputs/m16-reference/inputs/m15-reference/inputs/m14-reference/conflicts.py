"""Simultaneous 99%-of-true robust optima: lower thresholds are necessary.
An unresolved leaf never counts as exclusion."""
from fractions import Fraction as Q
import model14 as x
import experiment as e
def run():
    rows=[];delta=Q(x.cfg()['main_radius'])
    rr={(r['group'],r['technology'],r['objective']):r for r in x.read(e.R/'frontier.csv') if r['level']=='benchmark' and Q(r['radius'])==delta}
    for gn in x.n.design()['groups']:
        for tn,tech in x.techs().items():
            f=Q(99,100)*Q(rr[gn,tn,'firm']['lower']);j=Q(99,100)*Q(rr[gn,tn,'joint']['lower'])
            cap=Q(x.groups()[gn]['false_cap']);key=dict(group=gn,technology=tn,radius=delta,firm_threshold=f,joint_threshold=j)
            start=len(rows)
            for sch in e.SCH:
                gs=e.GAMES[gn,sch];qh=x.qcap(gs,tech,j,cap)
                for pc in x.pieces(delta):
                    base=dict(**key,schedule=sch,piece=pc[0])
                    if qh is None:
                        rows.append(dict(**base,path='',q_lo='',q_hi='',kind='NO_WELFARE_CAP'));continue
                    stack=[('',x.B,qh)];nodes=0
                    while stack:
                        path,lo,hi=stack.pop();nodes+=1
                        if x.solve(e.prep(gn,sch,hi,pc),hi,pc,x.n.fee(tech,lo),f,j,cap) is None:
                            rows.append(dict(**base,path=path,q_lo=lo,q_hi=hi,kind='EXCLUDED'));continue
                        if len(path)>=20 or nodes+len(stack)>=512 or lo==hi:
                            rows.append(dict(**base,path=path,q_lo=lo,q_hi=hi,kind='UNRESOLVED'));continue
                        mid=(lo+hi)/2
                        stack.extend([(path+'0',lo,mid),(path+'1',mid,hi)])
            print(gn,tn,'conflict',len(rows)-start,'unresolved',sum(r['kind']=='UNRESOLVED' for r in rows[start:]),flush=True)
    e.write('simultaneous99.csv',rows)
if __name__=='__main__':run()
