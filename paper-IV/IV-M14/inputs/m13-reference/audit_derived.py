"""Independent exact reconstruction of all derived result tables."""
from fractions import Fraction as Q
from pathlib import Path
import csv
H=Path(__file__).resolve().parent
R=H/'m13-results';M11=H/'inputs/m12-reference/inputs/m11-reference';M10=M11/'inputs/m10-reference'
Z=Q(0);O=Q(1)
def read(p):
    with open(p,newline='') as f:return list(csv.DictReader(f))
def keyed(rows,fields):
    d={}
    for r in rows:
        k=tuple(r[z] for z in fields);assert k not in d;d[k]=r
    return d
def run():
    rr=keyed(read(R/'frontier.csv'),['group','technology','objective','level'])
    prev=keyed([r for r in read(M10/'m10-results/selection.csv') if r['screen']=='cooperative'],['group','technology','objective'])
    old=keyed([r for r in read(M11/'m11-results/frontier.csv') if r['screen']=='cooperative' and r['direction']=='welfare_floor' and r['level']=='99/100'],['group','technology'])
    s=keyed(read(R/'summary.csv'),['group','technology'])
    matches=keyed(read(R/'matched-old99.csv'),['group','technology'])
    bands=keyed(read(R/'frontier-bands.csv'),['group','technology','objective','low_level','high_level'])
    assert set(s)==set(matches)==set(old)
    count=0
    for g,t in old:
        row=s[g,t]
        b={o:tuple(Q(rr[g,t,o,'benchmark'][k]) for k in ('lower','upper')) for o in ('firm','joint')}
        ob={o:tuple(Q(prev[g,t,o][k]) for k in ('lower','upper')) for o in ('firm','joint')}
        for o in b:
            l,u=b[o];ol,ou=ob[o]
            assert u>=ol and l<=u
            for field,value in [(o+'_lower',l),(o+'_upper',u),('old_'+o+'_lower',ol),('old_'+o+'_upper',ou),(o+'_gain_lb',max(Z,l-ou)),(o+'_gain_ub',u-ol)]:
                assert Q(row[field])==value;count+=1
        z=rr[g,t,'joint','zero_benchmark'];zl,zu=Q(z['lower']),Q(z['upper']);jl,ju=b['joint']
        assert Q(row['zero_joint_lower'])==zl and Q(row['zero_joint_upper'])==zu and zl<=ju
        assert Q(row['zero_ratio_lb'])==zl/ju and Q(row['zero_ratio_ub'])==min(O,zu/jl)
        w=Q(rr[g,t,'firm','99/100']['floor']);assert Q(row['new_w99_floor'])==w
        assert row['zero_rate_at_new_w99']==('POSITIVE_RATE_NECESSARY' if zu<w else 'ZERO_RATE_SUFFICES' if zl>=w else 'UNRESOLVED');count+=6
        for o,other,levels in [('firm','joint',['benchmark','9/10','19/20','99/100']),('joint','firm',['benchmark','3/4','9/10','19/20','99/100'])]:
            for lo,hi in zip(levels,levels[1:]):
                a,c=rr[g,t,o,lo],rr[g,t,o,hi];v=bands.pop((g,t,o,lo,hi))
                assert Q(v['floor_lo'])==Q(a['floor'])<Q(v['floor_hi'])==Q(c['floor'])
                l,u=Q(c['lower']),Q(a['upper'])
                assert Q(v['lower'])==l<=u==Q(v['upper']) and Q(v['width'])==u-l
                assert Q(row[o+'_retention_at_'+other+'_'+hi.replace('/','_')])==l/b[o][1];count+=5
        a,c=old[g,t],rr[g,t,'firm','old99'];m=matches[g,t];ol,ou=Q(a['lower']),Q(a['upper']);nl,nu=Q(c['lower']),Q(c['upper']);fl,fu=ob['firm']
        assert Q(m['welfare_floor'])==Q(a['floor'])==Q(c['floor'])
        expected={'old_lower':ol,'old_upper':ou,'new_lower':nl,'new_upper':nu,'gain_lb':max(Z,nl-ou),'gain_ub':nu-ol,'old_firm_retention_lb':ol/fu,'new_firm_retention_lb':nl/fu,'new_firm_retention_ub':nu/fl}
        for field,value in expected.items():assert Q(m[field])==value;count+=1
    assert not bands
    print(f'PASS all 15 summary rows, 15 matched comparisons, 105 monotone bands; {count} independent derived-field checks')
if __name__=='__main__':run()
