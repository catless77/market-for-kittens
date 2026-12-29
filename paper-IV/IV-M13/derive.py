"""Reproducible exact comparison and monotonic continuum summaries."""
from pathlib import Path
from fractions import Fraction as Q
import csv
H=Path(__file__).resolve().parent
R=H/'m13-results';M11=H/'inputs/m12-reference/inputs/m11-reference';M10=M11/'inputs/m10-reference'
Z=Q(0);O=Q(1)
def read(p):
    with open(p,newline='') as f:return list(csv.DictReader(f))
def write(name,rows):
    with open(R/name,'w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
def run():
    rs=read(R/'frontier.csv');r={(z['group'],z['technology'],z['objective'],z['level']):z for z in rs}
    old={(z['group'],z['technology'],z['objective']):z for z in read(M10/'m10-results/selection.csv') if z['screen']=='cooperative'}
    old99={(z['group'],z['technology']):z for z in read(M11/'m11-results/frontier.csv') if z['screen']=='cooperative' and z['direction']=='welfare_floor' and z['level']=='99/100'}
    summary=[];bands=[];matched=[]
    for gn,tn in sorted(old99):
        f,j,e=(r[gn,tn,obj,lev] for obj,lev in [('firm','benchmark'),('joint','benchmark'),('joint','zero_benchmark')])
        fl,fu=Q(f['lower']),Q(f['upper']);jl,ju=Q(j['lower']),Q(j['upper']);el,eu=Q(e['lower']),Q(e['upper'])
        of,oj=old[gn,tn,'firm'],old[gn,tn,'joint'];ofl,ofu=Q(of['lower']),Q(of['upper']);ojl,oju=Q(oj['lower']),Q(oj['upper'])
        # Compare feasibility at the conservative 99%-of-upper floor.
        w=Q(r[gn,tn,'firm','99/100']['floor'])
        threshold='POSITIVE_RATE_NECESSARY' if eu<w else 'ZERO_RATE_SUFFICES' if el>=w else 'UNRESOLVED'
        s=dict(group=gn,technology=tn,firm_lower=fl,firm_upper=fu,joint_lower=jl,joint_upper=ju,old_firm_lower=ofl,old_firm_upper=ofu,old_joint_lower=ojl,old_joint_upper=oju,
               firm_gain_lb=max(Z,fl-ofu),firm_gain_ub=fu-ofl,joint_gain_lb=max(Z,jl-oju),joint_gain_ub=ju-ojl,zero_joint_lower=el,zero_joint_upper=eu,
               zero_ratio_lb=el/ju,zero_ratio_ub=min(O,eu/jl),new_w99_floor=w,zero_rate_at_new_w99=threshold)
        for obj,other,ls,U in [('joint','firm',['3/4','9/10','19/20','99/100'],ju),('firm','joint',['9/10','19/20','99/100'],fu)]:
            levels=[r[gn,tn,obj,'benchmark']]+[r[gn,tn,obj,l] for l in ls]
            for z in levels[1:]:
                # A genuine witness's objective relative to the expanded
                # unconstrained benchmark (not the old M10 denominator).
                s[obj+'_retention_at_'+other+'_'+z['level'].replace('/','_')]=Q(z['lower'])/U if z['lower'] else ''
            for a,b in zip(levels,levels[1:]):
                lo=Q(b['lower']) if b['lower'] else Z;hi=Q(a['upper'])
                # If the tighter floor has no witness, there is no certified
                # lower on a nonempty frontier interval; record blank.
                bands.append(dict(group=gn,technology=tn,objective=obj,low_level=a['level'],high_level=b['level'],floor_lo=a['floor'],floor_hi=b['floor'],lower=lo if b['lower'] else '',upper=hi,width=hi-lo if b['lower'] else ''))
        summary.append(s)
        o=old99[gn,tn];new=r[gn,tn,'firm','old99'];ol,ou=Q(o['lower']),Q(o['upper']);nl,nu=Q(new['lower']),Q(new['upper'])
        matched.append(dict(group=gn,technology=tn,welfare_floor=Q(o['floor']),old_lower=ol,old_upper=ou,new_lower=nl,new_upper=nu,gain_lb=max(Z,nl-ou),gain_ub=nu-ol,old_firm_retention_lb=ol/ofu,new_firm_retention_lb=nl/ofu,new_firm_retention_ub=nu/ofl))
    write('summary.csv',summary);write('frontier-bands.csv',bands);write('matched-old99.csv',matched)
if __name__=='__main__':run()
