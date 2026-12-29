"""Independent checks for finite menus, uniform affine dominance and break-even."""
from pathlib import Path
from fractions import Fraction as Q
import csv,json
import audit15 as a
H=a.H;R=a.R;read=a.read
def run():
    cfg=json.loads((H/'inputs/design.json').read_text())
    weights={r['name']:Q(r['weight']) for r in cfg['tiers']};names=list(weights);prices=[Q(p) for p in cfg['prices']]
    keys=['group','technology','objective']
    tr=a.index(read(R/'tier-frontier.csv'),keys+['tier','price'])
    menus=a.index(read(R/'menu-frontier.csv'),keys+['price'])
    bands=a.index(read(R/'price-bands.csv'),keys+['price_lo','price_hi'])
    switches=a.index(read(R/'switches.csv'),keys)
    expect={k[:3] for k in tr}
    a.eq(set(switches),expect,'exact break-even roster')
    a.eq(set(menus),{(*k,str(p)) for k in expect for p in prices},'exact menu roster')
    a.eq(set(bands),{(*k,str(l),str(h)) for k in expect for l,h in zip(prices,prices[1:])},'exact price-band roster')
    for k in expect:
        def z(n,p):return tr[(*k,n,str(p))]
        paid_pos=[];free_pos=[]
        for p in prices:
            m=menus[(*k,str(p))]
            lower={n:Q(z(n,p)['net_lower']) for n in names};upper={n:Q(z(n,p)['net_upper']) for n in names}
            L=max(lower.values());U=max(upper.values())
            a.eq(Q(m['menu_lower']),L,'max of feasible lower contracts')
            a.eq(Q(m['menu_upper']),U,'max of mode upper bounds')
            a.eq(Q(m['gap']),U-L,'exact menu gap')
            a.eq(m['best_witness'],next(n for n in names if lower[n]==L),'deterministic best witness')
            # Exclusion is strict; ties remain possible.
            can=[n for n in names if not upper[n]<L]
            a.eq(m['possible_tiers'],'|'.join(can),'no false unique mode')
            a.eq(m['unique_tier'],can[0] if len(can)==1 else '','unique tier')
            fl=max(lower[n] for n in names if weights[n]==0)
            fu=max(upper[n] for n in names if weights[n]==0)
            pl=max(lower[n] for n in names if weights[n]>0)
            pu=max(upper[n] for n in names if weights[n]>0)
            for field,value in [('free_lower',fl),('free_upper',fu),('paid_lower',pl),('paid_upper',pu),('paid_gain_lower',pl-fu),('paid_gain_upper',pu-fl)]:a.eq(Q(m[field]),value,field)
            if pl>fu:paid_pos.append(p);status='PAID_STRICT'
            elif pu<fl:free_pos.append(p);status='FREE_STRICT'
            else:status='UNRESOLVED_OR_TIE'
            a.eq(m['paid_status'],status,'paid-vs-free bracket')
        for low,high in zip(prices,prices[1:]):
            b=bands[(*k,str(low),str(high))]
            possible=[];reject=[]
            for n in names:
                # At each endpoint, reuse HIGH-price gross witness and
                # LOW-price gross bound. Same two affine expressions at
                # both endpoints exclude n uniformly, never by sampling.
                ok=[]
                for j in names:
                    if n==j:continue
                    margins=[]
                    for x in (low,high):
                        lj=Q(z(j,high)['gross_lower'])-weights[j]*x
                        un=Q(z(n,low)['gross_upper'])-weights[n]*x
                        margins.append(lj-un)
                    if all(v>0 for v in margins):ok.append(j)
                if ok:reject.append(n+':'+ok[0])
                else:possible.append(n)
            a.check(possible,'nonempty price-band candidate set')
            a.eq(b['possible_tiers'],'|'.join(possible),'uniform price-band candidates')
            a.eq(b['excluded_by'],'|'.join(reject),'uniform strict dominance provenance')
            a.eq(b['unique_tier'],possible[0] if len(possible)==1 else '','uniform unique tier')
            status='PAID_STRICT' if all(weights[n]>0 for n in possible) else 'FREE_STRICT' if all(weights[n]==0 for n in possible) else 'UNRESOLVED_OR_TIE'
            a.eq(b['paid_status'],status,'uniform investment class')
        s=switches[k];lo=max(paid_pos,default=None);hi=min(free_pos,default=None)
        a.eq(s['largest_tested_strict_paid_price'],'' if lo is None else str(lo),'largest certified positive gain')
        a.eq(s['smallest_tested_strict_free_price'],'' if hi is None else str(hi),'smallest certified negative gain')
        a.check(lo is None or hi is None or lo<hi,'monotone break-even bracket')
        a.eq(s['verdict'],'BRACKETED' if lo is not None and hi is not None else 'ONLY_FREE_BOUND' if hi is not None else 'ONLY_PAID_BOUND' if lo is not None else 'UNRESOLVED','break-even classification')
    print(f'PASS {len(menus)} exact menus, {len(bands)} continuous price bands, {len(switches)} break-even rows; {a.N} independent assertions')
if __name__=='__main__':run()
