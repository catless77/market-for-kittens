"""Generate quantitative research findings from exact CSV evidence."""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys,json
H=Path(__file__).resolve().parent;R=H/'m16-results'
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def disp(p):return f'{float(Q(p)):.5f}'
def out(v,upper=False,places=6):
    v=Q(v)*10**places;k=-((-v)//1) if upper else v//1
    return f'{k/10**places:.{places}f}'
def generate():
    cfg=json.loads((H/'inputs/design.json').read_text())
    refs=read(R/'reference.csv');rows=read(R/'alignment.csv');trans=read(R/'transfer-intervals.csv')
    rv=read(R/'rival-witnesses.csv');ch=read(R/'global-challenge.csv')
    s='<!-- BEGIN COMPUTED RESULTS -->\n\n### 4. Quantitative findings\n\n'
    s+=f'**{len(refs)}** no-sharing sensitivity references; **{len(rows)}** conditional acceptance decisions; **{len(ch)}** additional known-rival challenges. All dispositions use exact rational evidence.\n\n'
    s+='Positive tested prices only (7 per group–technology combination; 105 cases per switch cost):\n\n'
    s+='| Off-switch cost τ | Off unique employer tier | Coarse unique | Medium unique | Fine unique | Exact unique | Unresolved/tied tier |\n|---:|---:|---:|---:|---:|---:|---:|\n'
    for tau in cfg['switch_costs']:
        rr=[r for r in refs if Q(r['switch_cost'])==Q(tau) and Q(r['price'])>0]
        s+='| '+disp(tau)+' | '+' | '.join(str(sum(r['firm_unique_tier']==n for r in rr)) for n in ('off','coarse','medium','fine','exact',''))+' |\n'
    s+='\nConditional acceptance, across all candidate welfare tiers at the two main prices and three main off costs:\n\n'
    s+='| Transfer rule | Worker floor | Accepted | Excluded | Unresolved |\n|---|---|---:|---:|---:|\n'
    for mode in cfg['transfer_modes']:
        for w in cfg['worker_floors']:
            rr=[r for r in rows if r['transfer_mode']==mode and r['worker_floor']==w]
            s+='| '+mode+' | '+w+' | '+' | '.join(str(sum(r['verdict']==v for r in rr)) for v in ('ACCEPTED','EXCLUDED','UNRESOLVED'))+' |\n'
    s+='\nThe 90 group–technology–price–cost contexts generate 93 welfare-candidate-tier cases, because a pair of tiers cannot be separated in one context per main off cost. Each candidate is tested independently; this is not 93 independent observations.\n\n'
    s+='| Price κ | Off cost τ | Surplus sharing with incumbent worker floors: accepted | Excluded | Unresolved |\n|---:|---:|---:|---:|---:|\n'
    for p in cfg['alignment_prices']:
        for tau in cfg['alignment_switch_costs']:
            rr=[r for r in rows if Q(r['price'])==Q(p) and Q(r['switch_cost'])==Q(tau) and r['transfer_mode']=='surplus' and r['worker_floor']=='incumbent']
            s+='| '+disp(p)+' | '+disp(tau)+' | '+' | '.join(str(sum(r['verdict']==v for r in rr)) for v in ('ACCEPTED','EXCLUDED','UNRESOLVED'))+' |\n'
    s+='\n'
    s+=f'- {sum(r["basis"]=="GROSS_CAP" for r in rows)} analytical bill-only exclusions; {sum(int(r["leaves"]) for r in rows):,} independent weak-cover leaves for the remaining acceptance tests.\n'
    s+=f'- Among the {len(trans)} accepted contracts, the least required total worker contribution for the specific admitted contract ranges from {out(min(Q(r["min_total_contribution"]) for r in trans))} to {out(max(Q(r["min_total_contribution"]) for r in trans),True)} normalized units. {sum(Q(r["excess_over_bill"])>0 for r in trans)}/{len(trans)} require more than the reliability bill even at the least-charge endpoint of the specific contract. This is not a global minimum contribution across all possible contracts.\n'
    s+=f'- {sum(r["verdict"]=="RIVAL_DOMINATES_FIXED_WITNESS" for r in rv)}/{len(rv)} accepted fixed witnesses are strictly dominated on employer surplus by an admitted alternative tier under the same transfer rule and identical actor-specific floors.\n'
    s+=f'- Reoptimizing over the entire welfare-candidate tier at the weaker inherited welfare threshold and a firm floor equal to the admitted rival produces {sum(r["verdict"]=="EXCLUDED" for r in ch)}/{len(ch)} exact exclusions, {sum(r["verdict"]=="ACCEPTED" for r in ch)} witnesses beating the known rival, and {sum(r["verdict"]=="UNRESOLVED" for r in ch)} unresolved challenges ({sum(int(r["leaves"]) for r in ch):,} cover leaves). Thus the rival finding is not merely a comparison of fixed witnesses.\n'
    s+='\n<!-- END COMPUTED RESULTS -->'
    return s
if __name__=='__main__':
    s=generate()
    if '--check' in sys.argv:
        assert s in (H/'RESEARCH-NOTE.md').read_text(),'computed findings mismatch'
        print('PASS research-note computed findings correspondence')
    else:print(s)
