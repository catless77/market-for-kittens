"""Generate and validate the computed subsection of the milestone note."""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys
from collections import Counter
H=Path(__file__).resolve().parent;R=H/'m17-results';P=H/'inputs/m16-reference/m16-results'
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def line():
    z=read(R/'policy.csv');at=read(R/'attempts.csv');c=read(R/'covers.csv');u=read(R/'ungated.csv');ua=read(R/'ungated-attempts.csv');uc=read(R/'ungated-covers.csv');b=read(R/'cost-brackets.csv');l=read(R/'legacy-anchor.csv');r=read(R/'previous-rivals.csv')
    ks=('group','technology','price','switch_cost');k=lambda x:tuple(x[f] for f in ks)
    refs={k(x):x for x in read(P/'reference.csv')}
    p=Counter(x['verdict'] for x in z);q=Counter(x['verdict'] for x in u)
    lines=['### 4. Computed results','',f'**{len(z):,}** policy decisions: **{p["ADOPT"]:,}** certified voluntary adoption, **{p["NO_ADOPT"]:,}** certified nonadoption, **{p["UNRESOLVED"]:,}** unresolved. {len(at):,} direct tier attempts and {len(c):,} exact cover leaves; {sum(x["basis"]=="ALL_TIER_COVER" for x in z):,} direct global exclusions and {sum(x["basis"]=="MONOTONE_EXCLUSION" for x in z):,} monotonic exclusion consequences.','',
    '| Verification cost | Reservation adopt | Reservation no-adopt | Reservation unresolved | Incumbent adopt | Incumbent no-adopt | Incumbent unresolved |','|---:|---:|---:|---:|---:|---:|---:|']
    for v in sorted({Q(x['verification_cost']) for x in z}):
        rr=[Counter(x['verdict'] for x in z if Q(x['verification_cost'])==v and x['worker_floor']==w) for w in ('reservation','incumbent')]
        lines.append('| '+f'{float(v):.4f}'+' | '+' | '.join(str(d[f]) for d in rr for f in ('ADOPT','NO_ADOPT','UNRESOLVED'))+' |')
    lines+=['','Each row contains 90 context cases for each guarantee regime. This is a fixed constructed roster, not 90 empirical observations.','']
    for w in ('reservation','incumbent'):
        bb=[x for x in b if x['worker_floor']==w]
        mn=min(Q(x['adopt_through']) for x in bb);mx=max(Q(x['adopt_through']) for x in bb);gap=max(Q(x['gap']) for x in bb)
        lines.append(f'- {w.capitalize()} guarantee: certified witness cost endpoints range from {float(mn):.9f} to {float(mx):.9f}, with maximum gap to the first certified global exclusion of {float(gap):.9f}.')
    prev=[x for x in read(P/'alignment.csv') if x['transfer_mode']=='surplus' and x['worker_floor']=='incumbent' and x['verdict']=='ACCEPTED']
    old=len({k(x) for x in prev});new=[x for x in z if x['worker_floor']=='incumbent' and x['verification_cost']=='0' and x['verdict']=='ADOPT']
    outside=sum(x['tier'] not in refs[k(x)]['joint_possible_tiers'].split('|') for x in new)
    lines+=['',f'At zero cost, the incumbent-floor accepted-context count rises from {old}/90 in the IV-M16 target-tier roster to {len(new)}/90 under the all-tier program; {outside} of the selected new witnesses use a tier outside the frozen exact-welfare-candidate set. This comparison does not imply only those particular tiers could work.','',
    f'The selected legacy employer anchor passes the new gate in {sum(int(x["passes_gate"]) for x in l)}/{len(l)} contexts. Of the admitted prior IV-M16 rivals, {sum(int(x["passes_gate"]) for x in r)}/{len(r)} already pass the new welfare gate. Thus selection of a tier different from a reference welfare-maximizing tier is not by itself evidence that a 99%-welfare threshold is violated.','',
    f'**Ungated counterfactual:** {len(u)} context-floor cases, {q["LOW_RIVAL_BEATEN"]} known low-welfare rivals beaten, {q["LOW_RIVAL_DOMINATES_ALL_GATED"]} low-welfare rivals strictly dominate every gate-compliant contract, {q["NO_LOW_RIVAL_IN_BANK"]} no low rival in the bank, {q["UNRESOLVED"]} unresolved. {len(ua)} direct tier attempts and {len(uc)} exact cover leaves.','',
    '| Worker floor | Known low-welfare rival beaten | Low rival dominates every compliant contract | No low rival in bank | Unresolved |','|---|---:|---:|---:|---:|']
    for w in ('reservation','incumbent'):
        cc=Counter(x['verdict'] for x in u if x['worker_floor']==w)
        lines.append('| '+w.capitalize()+' | '+' | '.join(str(cc[f]) for f in ('LOW_RIVAL_BEATEN','LOW_RIVAL_DOMINATES_ALL_GATED','NO_LOW_RIVAL_IN_BANK','UNRESOLVED'))+' |')
    dom=[x for x in u if x['verdict']=='LOW_RIVAL_DOMINATES_ALL_GATED']
    lines+=['',f'The {len(dom)} decisions occur in {len(set(k(x) for x in dom))} distinct physical-price contexts across scenario groups '+', '.join(sorted({x['group'] for x in dom}))+'. The strong result in those cases is not that every unrestricted optimal contract has been found, but that any attained unrestricted optimum must have welfare below the gate. The other cases are finite-bank comparisons only.']
    return '\n'.join(lines)
if __name__=='__main__':
    s=line();a='<!-- BEGIN COMPUTED RESULTS -->';b='<!-- END COMPUTED RESULTS -->';p=H/'RESEARCH-NOTE.md'
    if '--check' in sys.argv:
        assert p.read_text().split(a)[1].split(b)[0].strip()==s.strip(),'computed note mismatch'
        print('PASS research-note computed findings correspondence')
    elif '--write' in sys.argv:
        old=p.read_text();p.write_text(old.split(a)[0]+a+'\n\n'+s+'\n\n'+b+old.split(b)[1])
    else:print(s)
