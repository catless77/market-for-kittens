"""Exact continuous certification-cost bracket using policy witnesses and
first all-tier exclusion; plus predecessor rival and anchor diagnostics."""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys,json
from collections import defaultdict
H=Path(__file__).resolve().parent;P=H/'inputs/m16-reference';R=Path(sys.argv[1]) if len(sys.argv)>1 else H/'m17-results'
C=json.loads((H/'inputs/design.json').read_text());EPS=Q(C['strict_employer_improvement']);ALPHA=Q(C['welfare_retention'])
K=('group','technology','price','switch_cost','worker_floor')
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def write(name,rows):
    with (R/name).open('w',newline='') as f:
        out=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');out.writeheader();out.writerows(rows)
def run():
    groups=defaultdict(list)
    for r in read(R/'policy.csv'):groups[tuple(r[k] for k in K)].append(r)
    brackets=[]
    for k,rr in groups.items():
        best=None;upper=None
        for r in rr:
            v=Q(r['verification_cost'])
            if r['verdict']=='ADOPT':
                cap=min(Q(r['firm_net'])+v-Q(r['legacy_upper'])-EPS,Q(r['joint_net'])+v-Q(r['gate']))
                assert cap>=v
                if best is None or cap>best[0]:best=(cap,v,r['tier'])
            if r['verdict']=='NO_ADOPT' and r['basis']=='ALL_TIER_COVER':
                if upper is None or v<upper:upper=v
        assert best is None or upper is None or best[0]<upper
        row=dict(zip(K,k));row.update(adopt_through=best[0] if best else '',witness_cost=best[1] if best else '',witness_tier=best[2] if best else '',exclude_from=upper if upper is not None else '',gap=upper-best[0] if upper is not None and best else '')
        brackets.append(row)
    write('cost-brackets.csv',brackets)
    refs={tuple(r[k] for k in K[:4]):r for r in read(P/'m16-results/reference.csv')}
    m15=P/'inputs/m15-reference';src={(r['group'],r['technology'],r['objective'],r['tier'],r['price']):r for r in read(m15/'m15-results/tier-frontier.csv')}
    tiers={r['name']:r for r in json.loads((m15/'inputs/design.json').read_text())['tiers']}
    legacy=[]
    for k in dict.fromkeys(k[:4] for k in groups):
        g,t,p,tau=k;ref=refs[k];n=ref['firm_witness_tier'];z=src[g,t,'firm',n,p]
        c=Q(tau) if n=='off' else Q(p)*Q(tiers[n]['weight'])
        J=Q(z['joint'])-c;gate=ALPHA*Q(ref['joint_upper'])
        legacy.append(dict(zip(K[:4],k),tier=n,legacy_joint=J,gate=gate,welfare_gap=gate-J,passes_gate=int(J>=gate)))
    write('legacy-anchor.csv',legacy)
    prev=[]
    for z in read(P/'m16-results/rival-witnesses.csv'):
        if z['verdict']=='NO_ADMITTED_RIVAL_IN_BANK':continue
        k=tuple(z[k] for k in K);gate=ALPHA*Q(refs[k[:4]]['joint_upper']);J=Q(z['rival_joint'])
        prev.append(dict(zip(K,k),target_tier=z['tier'],rival_tier=z['rival_tier'],rival_joint=J,gate=gate,passes_gate=int(J>=gate)))
    write('previous-rivals.csv',prev)
    print(f'PASS {len(brackets)} cost brackets, {len(legacy)} legacy anchor diagnostics, {len(prev)} previous rivals')
if __name__=='__main__':run()
