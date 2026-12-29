"""Fixed-witness bargaining intervals and same-rule rival counterexamples.
No global maximizing tier is inferred from a finite rival bank."""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys
import experiment16 as p
R=p.R;Z=p.Z;K=p.K
def run():
    reference=p.m.read(R/'reference.csv');rows=p.m.read(R/'alignment.csv')
    transfers=[];rivals=[];keyfields=('group','technology','price','switch_cost','tier','transfer_mode','worker_floor')
    for r in rows:
        if r['verdict']!='ACCEPTED':continue
        key={k:r[k] for k in keyfields};g,t,n=r['group'],r['technology'],r['tier'];price,tau=Q(r['price']),Q(r['switch_cost'])
        c=Q(r['cost']);wa,wb=Q(r['worker_a_floor']),Q(r['worker_b_floor'])
        f=Q(r['firm_strong']);hlo=Q(r['transfer'])
        hhi=min(K,(Q(r['pre_firm'])-c-f)/2)
        assert hlo<=hhi
        contribution=max(Z,-2*hhi)
        transfers.append(dict(**key,h_min=hlo,h_max=hhi,min_total_contribution=contribution,excess_over_bill=max(Z,contribution-c),firm_at_min_charge=Q(r['pre_firm'])-c-2*hhi,worker_a_at_min_charge=Q(r['pre_worker_a'])+hhi,worker_b_at_min_charge=Q(r['pre_worker_b'])+hhi))
        # Uniform availability of the same transfer rule in a different
        # tier can undermine the conditional offer. A finite bank suffices
        # for counterexamples but cannot certify absence of a better rival.
        best=None; bestn=bestobj=''
        for alt in p.NAMES:
            if alt==n:continue
            ac=p.cost(alt,price,tau);al=p.e.lower_transfer(r['transfer_mode'],ac)
            for obj in ('firm','joint'):
                src=p.P[g,t,obj,alt,price]
                v=p.exact(g,t,alt,src,ac,al,wa,wb)
                if v and (best is None or v['firm']>best['firm']):
                    best=v;bestn=alt;bestobj=obj
        row=dict(**key,rival_tier=bestn,rival_source_objective=bestobj)
        if best:
            diff=best['firm']-Q(r['firm'])
            row.update(rival_firm=best['firm'],rival_joint=best['joint'],rival_transfer=best['transfer'],rival_worker_a=best['worker_a'],rival_worker_b=best['worker_b'],gain_over_max_share_witness=diff,gain_over_min_charge_offer=best['firm']-(Q(r['pre_firm'])-c-2*hhi),verdict='RIVAL_DOMINATES_FIXED_WITNESS' if diff>0 else 'NO_DOMINANCE_IN_BANK')
        else:row.update(rival_firm='',rival_joint='',rival_transfer='',rival_worker_a='',rival_worker_b='',gain_over_max_share_witness='',gain_over_min_charge_offer='',verdict='NO_ADMITTED_RIVAL_IN_BANK')
        rivals.append(row)
    p.write('transfer-intervals.csv',transfers);p.write('rival-witnesses.csv',rivals)
    print(f'PASS {len(transfers)} bargaining intervals and {len(rivals)} same-rule finite-bank rival diagnostics')
if __name__=='__main__':
    if len(sys.argv)>1:p.R=Path(sys.argv[1]);R=p.R
    run()
