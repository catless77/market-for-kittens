"""Recompute the substantive research-note claims from the exact records."""
from pathlib import Path
from fractions import Fraction as Q
import csv
H=Path(__file__).resolve().parent
def read(p):
    with open(p,newline='') as f:return list(csv.DictReader(f))
rs=read(H/'m12-results/frontier.csv')
by={(r['level'],r['menu']):r for r in rs}
get=lambda l:by[l,'continuous']
c={r['level']:r for r in read(H/'m12-results/comparison.csv')}
a,b=c['497/500'],c['199/200'];fl=Q(a['old_firm_benchmark_lower']);fu=Q(a['old_firm_benchmark_upper'])
old_drop=(Q(a['old_lower'])-Q(b['old_upper']))/fu
new_drop_lb=(Q(a['new_lower'])-Q(b['new_upper']))/fu
new_drop_ub=(Q(a['new_upper'])-Q(b['new_lower']))/fl
gain=(Q(b['new_lower'])-Q(b['old_upper']))/fu
assert old_drop>Q('0.51') and Q('0.0299')<new_drop_lb<=new_drop_ub<Q('0.0304')
assert gain>Q('0.4808') and Q(b['new_share_lb'])>Q('0.7811') and Q(b['new_share_ub'])<Q('0.78157')
assert Q(b['old_share_ub'])<Q('0.30035')
assert Q('0.002')<Q(get('199/200')['team_rate'])<Q('0.0021')
assert Q('0.042')<Q(get('999/1000')['team_rate'])<Q('0.0421')
assert by['2487/2500','0']['verdict']=='GAP_CERTIFIED'
assert Q(by['2487/2500','0']['team_rate'])==0
assert by['9949/10000','0']['verdict']=='EXCLUDED'
for l,m in [('M10_WELFARE_UPPER_EXCLUSION','continuous'),('W995_LOW_RATE_EXCLUSION','0..1/500'),('W999_LOW_RATE_EXCLUSION','0..21/500')]:
    assert by[l,m]['verdict']=='EXCLUDED'
assert len(rs)==36 and sum(r['verdict']=='GAP_CERTIFIED' for r in rs)==26 and sum(r['verdict']=='EXCLUDED' for r in rs)==10
assert all(int(r['residuals'])==0 for r in rs) and sum(int(r['leaves']) for r in rs)==378
assert all(Q(r['gap'])<=Q('0.00001') and Q(r['signing'])==0 and Q(r['worker'])>0 and Q(r['firm'])>0 and Q(r['joint'])>0 and r['schedule']=='low_burden' and r['all_cooperate']=='1' for r in rs if r['verdict']=='GAP_CERTIFIED')
bands=read(H/'m12-results/frontier-bands.csv')
assert len(bands)==20
fine=[z for z in bands if Q('0.994')<=Q(z['level_lo'])<=Q('0.9949')]
assert len(fine)==10 and max(Q(z['width']) for z in fine)<Q('0.00054')
assert len(c)==12 and all(Q(z['new_lower'])>=Q(z['old_lower']) for z in c.values())
print('Old cliff lower / new cliff lower and upper (% of frozen firm maximum):',*[f'{100*float(z):.6f}' for z in (old_drop,new_drop_lb,new_drop_ub)])
print('99.5% welfare, new objective retention bracket (% of frozen firm maximum):',f"{100*float(Q(b['new_share_lb'])):.6f}",f"{100*float(Q(b['new_share_ub'])):.6f}")
print('PASS exact nested-menu, cliff, improvement, team-necessity, welfare benchmark and monotone-band claims')
