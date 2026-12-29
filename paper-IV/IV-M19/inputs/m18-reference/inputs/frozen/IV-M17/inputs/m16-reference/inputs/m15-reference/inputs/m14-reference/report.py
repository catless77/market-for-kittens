"""Generate and validate the quantitative research-note section from exact CSVs."""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys,json
H=Path(__file__).resolve().parent
R=H/'m14-results'
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def display(z,upper=False,places=6):
    v=Q(z)*10**places
    k=-((-v)//1) if upper else v//1
    return f'{k/10**places:.{places}f}'
def generate():
    cfg=json.loads((H/'inputs/design.json').read_text())
    loss=read(R/'matched-loss.csv');front=read(R/'frontier.csv');surv=read(R/'survival-summary.csv');conf=read(R/'simultaneous99.csv')
    key=lambda r:(r['group'],r['technology'],r['objective'],r['level'],r['radius'])
    f={key(r):r for r in front};ls={key(r):r for r in loss};d=cfg['main_radius'];s='<!-- BEGIN COMPUTED RESULTS -->\n\n'
    s+='### 4. Quantitative findings\n\n'
    good=sum(r['verdict']=='GAP_CERTIFIED' for r in front)
    excluded=sum(r['verdict']=='EXCLUDED' for r in front)
    s+=f'**{good}/{len(front)}** optimization decisions have certified gaps at most 0.00001; {excluded} are exact exclusions and {len(front)-good-excluded} have residual bounds. Total quality-cover leaves: {sum(int(r["leaves"]) for r in front):,}; wide-bound leaves: {sum(int(r["wide_leaves"]) for r in front):,}.\n\n'
    s+='| Radius (absolute coefficient) | Old fixed witnesses still cooperative and feasible | Strict firm benchmark loss | Strict welfare benchmark loss | Strict loss at same pointwise 99% welfare floor |\n|---:|---:|---:|---:|---:|\n'
    for r in surv:
        dd=r['radius']
        if dd=='0':
            s+=f'| 0 | {r["passed"]}/{r["total"]} | — | — | — |\n';continue
        def count(obj,lev):
            rr=[z for z in loss if z['radius']==dd and z['objective']==obj and z['level']==lev]
            return f'{sum(z["strict_loss"]=="1" for z in rr)}/{len(rr)}'
        s+=f'| {float(Q(dd)):.4f} | {r["passed"]}/{r["total"]} | {count("firm","benchmark")} | {count("joint","benchmark")} | {count("firm","pointwise99")} |\n'
    s+='\nThe strict loss count requires the robust upper to lie below the pointwise lower. Fixed-witness failures are failures of the cooperative screen, not proof that no productive equilibrium survives.\n\n'
    s+='At the main radius 0.0025, the following table shows absolute loss brackets (normalized discounted surplus units). Each is computed from identical objective and floor; values are rounded for display.\n\n'
    s+='| Group | Fee | Firm max loss [L,U] | Welfare max loss [L,U] | Firm loss, fixed pointwise welfare floor [L,U] |\n|---|---|---:|---:|---:|\n'
    pairs=list(dict.fromkeys((r['group'],r['technology']) for r in front))
    def band(r):
        if not (r['loss_lower'] and r['loss_upper']):return 'not bracketed'
        return f'{display(r["loss_lower"])}–{display(r["loss_upper"],True)}'
    for g,t in pairs:
        s+=f'| {g} | {t} | {band(ls[g,t,"firm","benchmark",d])} | {band(ls[g,t,"joint","benchmark",d])} | {band(ls[g,t,"firm","pointwise99",d])} |\n'
    s+='\n'
    fr=[ls[g,t,'firm','benchmark',d] for g,t in pairs];jr=[ls[g,t,'joint','benchmark',d] for g,t in pairs]
    for label,rr in [('Firm',fr),('Joint welfare',jr)]:
        rel_lo=min(Q(r['loss_lower'])/Q(r['pointwise_upper']) for r in rr)*100
        rel_hi=max(Q(r['loss_upper'])/Q(r['pointwise_lower']) for r in rr)*100
        s+=f'- {label} benchmark loss across cases spans an enclosing relative range of {display(rel_lo,False,3)}%–{display(rel_hi,True,3)}% of the corresponding pointwise optimum.\n'
    for ratio in ('3/4','9/10'):
        n=sum(bool(f[g,t,'joint',ratio,d]['lower']) and Q(f[g,t,'joint',ratio,d]['lower'])>=Q(19,20)*Q(f[g,t,'joint','benchmark',d]['upper']) for g,t in pairs)
        s+=f'- {n}/15 cases constructively retain {float(Q(ratio))*100:.0f}% of the robust firm optimum AND at least 95% of the robust welfare optimum. These are sufficient witnesses, not exclusions for the remaining cases.\n'
    closed=sum(not any(z['kind']=='UNRESOLVED' for z in conf if (z['group'],z['technology'])==(g,t)) for g,t in pairs)
    s+=f'- {closed}/15 simultaneous true-99%-of-both robust optimum challenges are certified exclusions ({len(conf):,} cover leaves); remaining challenges, if any, are unresolved.\n'
    s+='\n<!-- END COMPUTED RESULTS -->'
    return s
if __name__=='__main__':
    s=generate()
    if '--check' in sys.argv:
        note=(H/'RESEARCH-NOTE.md').read_text();assert s in note,'Computed research findings do not match exact evidence'
        print('PASS research-note computed findings correspondence')
    else:print(s)
