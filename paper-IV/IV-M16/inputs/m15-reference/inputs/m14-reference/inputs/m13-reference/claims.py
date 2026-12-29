"""Recompute the substantive exact research-note claims."""
from pathlib import Path
from fractions import Fraction as Q
import csv
H=Path(__file__).resolve().parent;R=H/'m13-results'
def read(p):
    with open(R/p,newline='') as f:return list(csv.DictReader(f))
r=read('frontier.csv');s=read('summary.csv');c=read('matched-old99.csv');b=read('frontier-bands.csv');k=read('simultaneous99.csv')
assert len(r)==165 and len(s)==15 and len(c)==15 and len(b)==105 and len(k)==68
assert all(z['verdict']=='GAP_CERTIFIED' and Q(z['gap'])<=Q('0.00001') and int(z['wide_leaves'])==0 for z in r)
assert all(z['all_cooperate']=='1' and z['schedule']=='low_burden' and Q(z['signing'])==0 and min(Q(z[v]) for v in ('firm','joint','worker'))>0 for z in r)
assert sum(int(z['leaves']) for z in r)==3918
assert sum(Q(z['joint_gain_lb'])>0 for z in s)==8
assert all(Q(z['firm_gain_lb'])==0 and Q(z['firm_gain_ub'])<Q('0.000010001') for z in s)
assert sum(z['zero_rate_at_new_w99']=='POSITIVE_RATE_NECESSARY' for z in s)==4
assert sum(z['zero_rate_at_new_w99']=='ZERO_RATE_SUFFICES' for z in s)==11
assert all(Q(z['zero_ratio_ub'])<Q('.99') for z in s if z['zero_rate_at_new_w99']=='POSITIVE_RATE_NECESSARY')
for field,count in [('joint_retention_at_firm_3_4',13),('joint_retention_at_firm_9_10',8),('joint_retention_at_firm_19_20',6),('joint_retention_at_firm_99_100',5)]:
    assert sum(Q(z[field])>=Q('0.95') for z in s)==count
wins=[z for z in c if Q(z['gain_lb'])>0]
assert {(z['group'],z['technology']) for z in wins}=={('H3_all_cost_uncertain','linear'),('H3_all_cost_uncertain','steep')}
by={(z['group'],z['technology']):z for z in s}
for z in wins:
    gain=Q(z['gain_lb'])/Q(by[z['group'],z['technology']]['old_firm_upper'])
    assert gain>Q('.4665' if z['technology']=='linear' else '.5989')
    print('Matched H3',z['technology'],'guaranteed gain %:',float(100*gain))
assert all(Q(z['gain_ub'])<=Q('.000014') for z in c if Q(z['gain_lb'])==0)
assert len({(z['group'],z['technology']) for z in k})==15 and all(z['kind'] in ('EXCLUDED','NO_WELFARE_CAP') for z in k)
print('PASS exact benchmark, compromise, positive-rate necessity, matched-menu and simultaneous-conflict claims')
