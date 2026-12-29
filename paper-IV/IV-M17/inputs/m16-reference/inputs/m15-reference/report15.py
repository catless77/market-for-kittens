"""Generate and validate the numerical research-note section."""
from pathlib import Path
from fractions import Fraction as Q
import csv,json,sys
H=Path(__file__).resolve().parent
R=H/'m15-results'
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def disp(p):
    if p=='':return '—'
    return f'{float(Q(p)):.5f}'
def generate():
    cfg=json.loads((H/'inputs/design.json').read_text())
    rows=read(R/'tier-frontier.csv');menu=read(R/'menu-frontier.csv')
    bands=read(R/'price-bands.csv');switch=read(R/'switches.csv')
    good=sum(z['verdict']=='GAP_CERTIFIED' for z in rows)
    conditional=sum(z['basis']=='CONDITIONAL_COVER' for z in rows)
    s='<!-- BEGIN COMPUTED RESULTS -->\n\n### 4. Quantitative findings\n\n'
    s+=f'**{good}/{len(rows)}** tier-price decisions certify an absolute gap at most 0.00001. {len(rows)-conditional} use the frozen unconditional bounds directly; {conditional} use new conditional covers ({sum(int(z["leaves"]) for z in rows):,} leaves). There are {len(menu)} menu envelopes, {len(bands)} continuous closed price bands, and {len(switch)} break-even accounts.\n\n'
    s+='At each price, the counts below report the sufficient strict comparison of the best precision-weight-positive class against the best free class. At price zero, all tiers are actually free; “precision strictly better” then means a technology comparison, not willingness to pay.\n\n'
    s+='| Price κ | Firm: precision better | Firm: free better | Firm: unresolved/tie | Welfare: precision better | Welfare: free better | Welfare: unresolved/tie |\n|---:|---:|---:|---:|---:|---:|---:|\n'
    for k in map(Q,cfg['prices']):
        cells=[]
        for o in ('firm','joint'):
            q=[r for r in menu if r['objective']==o and Q(r['price'])==k]
            cells.extend(str(sum(r['paid_status']==name for r in q)) for name in ('PAID_STRICT','FREE_STRICT','UNRESOLVED_OR_TIE'))
        s+='| '+disp(str(k))+' | '+' | '.join(cells)+' |\n'
    s+='\nUnique tier certificates (a strict interval dominance, not the tie-broken best feasible witness):\n\n'
    s+='| Price κ | Firm off | Welfare off | Welfare coarse | Welfare medium | Welfare fine | Welfare exact | Welfare unresolved/tie |\n|---:|---:|---:|---:|---:|---:|---:|---:|\n'
    for k in map(Q,cfg['prices']):
        qr=[r for r in menu if Q(r['price'])==k]
        ff=sum(r['objective']=='firm' and r['unique_tier']=='off' for r in qr)
        ww=[r for r in qr if r['objective']=='joint']
        counts=[sum(r['unique_tier']==n for r in ww) for n in ('off','coarse','medium','fine','exact','')]
        s+='| '+disp(str(k))+' | '+str(ff)+' | '+' | '.join(map(str,counts))+' |\n'
    s+='\nFor the joint-welfare objective, the region between the largest certified strictly positive precision-class gain and the smallest certified strict free-class dominance is an enclosing uncertainty interval for the sign change. The lower endpoint can be zero; no positive-price gain is inferred from that endpoint alone.\n\n'
    s+='| Group | Fee | Last certified precision gain | First certified free dominance |\n|---|---|---:|---:|\n'
    for r in switch:
        if r['objective']=='joint':s+=f'| {r["group"]} | {r["technology"]} | {disp(r["largest_tested_strict_paid_price"])} | {disp(r["smallest_tested_strict_free_price"])} |\n'
    s+='\n'
    for o,label in [('firm','Employer'),('joint','Welfare')]:
        rr=[r for r in bands if r['objective']==o]
        s+=f'- {label}: {sum(r["paid_status"]=="PAID_STRICT" for r in rr)} of {len(rr)} entire price bands certify precision-class dominance, {sum(r["paid_status"]=="FREE_STRICT" for r in rr)} certify free-class dominance, and {sum(r["paid_status"]=="UNRESOLVED_OR_TIE" for r in rr)} remain unresolved or span a tie/switch. {sum(bool(r["unique_tier"]) for r in rr)} bands certify a unique tier throughout.\n'
    s+='\n<!-- END COMPUTED RESULTS -->'
    return s
if __name__=='__main__':
    s=generate()
    if '--check' in sys.argv:
        assert s in (H/'RESEARCH-NOTE.md').read_text(),'computed findings mismatch'
        print('PASS research-note computed findings correspondence')
    else:print(s)
