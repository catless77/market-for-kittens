"""Finite-menu envelopes and exact uniform price-band implications."""
from pathlib import Path
from fractions import Fraction as Q
import csv,json,sys
H=Path(__file__).resolve().parent
CFG=json.loads((H/'inputs/design.json').read_text())
NAMES=[t['name'] for t in CFG['tiers']];W={t['name']:Q(t['weight']) for t in CFG['tiers']}
FREE=[t for t in NAMES if not W[t]];PAID=[t for t in NAMES if W[t]]
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def write(p,rr):
    with p.open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rr[0]),lineterminator='\n');w.writeheader();w.writerows(rr)
def generate(r):
    rows=read(r/'tier-frontier.csv')
    by={(z['group'],z['technology'],z['objective'],z['tier'],Q(z['price'])):z for z in rows}
    keys=list(dict.fromkeys((z['group'],z['technology'],z['objective']) for z in rows))
    prices=list(map(Q,CFG['prices']));menu=[];bands=[];switches=[]
    for k in keys:
        g,t,o=k;base=dict(group=g,technology=t,objective=o)
        def pair(n,p):return by[(*k,n,p)]
        proved_gain=[];proved_loss=[]
        for p in prices:
            ll={n:Q(pair(n,p)['net_lower']) for n in NAMES}
            uu={n:Q(pair(n,p)['net_upper']) for n in NAMES}
            best=max(NAMES,key=lambda n:ll[n]);L=ll[best];U=max(uu.values())
            candidates=[n for n in NAMES if uu[n]>=L]
            freeL=max(ll[n] for n in FREE);freeU=max(uu[n] for n in FREE)
            paidL=max(ll[n] for n in PAID);paidU=max(uu[n] for n in PAID)
            gainL=paidL-freeU;gainU=paidU-freeL
            vstatus='PAID_STRICT' if gainL>0 else 'FREE_STRICT' if gainU<0 else 'UNRESOLVED_OR_TIE'
            if gainL>0:proved_gain.append(p)
            if gainU<0:proved_loss.append(p)
            menu.append(dict(**base,price=p,menu_lower=L,menu_upper=U,gap=U-L,best_witness=best,possible_tiers='|'.join(candidates),unique_tier=candidates[0] if len(candidates)==1 else '',free_lower=freeL,free_upper=freeU,paid_lower=paidL,paid_upper=paidU,paid_gain_lower=gainL,paid_gain_upper=gainU,paid_status=vstatus))
        for lo,hi in zip(prices,prices[1:]):
            # At any intermediate price x, a feasible high-price witness
            # remains feasible and has objective gross_L(hi)-w*x. Low-price
            # gross_U(lo)-w*x bounds all feasible intermediate contracts.
            def difference(j,n,x):return Q(pair(j,hi)['gross_lower'])-Q(pair(n,lo)['gross_upper'])+(W[n]-W[j])*x
            possible=[];witnesses=[]
            for n in NAMES:
                killers=[j for j in NAMES if j!=n and min(difference(j,n,lo),difference(j,n,hi))>0]
                if not killers:possible.append(n)
                else:witnesses.append(n+':'+killers[0])
            assert possible
            paid='PAID_STRICT' if all(n in PAID for n in possible) else 'FREE_STRICT' if all(n in FREE for n in possible) else 'UNRESOLVED_OR_TIE'
            bands.append(dict(**base,price_lo=lo,price_hi=hi,possible_tiers='|'.join(possible),excluded_by='|'.join(witnesses),unique_tier=possible[0] if len(possible)==1 else '',paid_status=paid))
        # Gain of best paid alternative over best free cannot increase with
        # price (net paid surplus and feasible set are both nonincreasing).
        a=max(proved_gain,default=None);b=min(proved_loss,default=None)
        assert a is None or b is None or a<b
        switches.append(dict(**base,largest_tested_strict_paid_price='' if a is None else a,smallest_tested_strict_free_price='' if b is None else b,verdict='BRACKETED' if a is not None and b is not None else 'ONLY_FREE_BOUND' if b is not None else 'ONLY_PAID_BOUND' if a is not None else 'UNRESOLVED'))
    write(r/'menu-frontier.csv',menu);write(r/'price-bands.csv',bands);write(r/'switches.csv',switches)
    print(f'PASS {len(menu)} menus, {len(bands)} continuous price bands, {len(switches)} break-even threshold rows',flush=True)
if __name__=='__main__':generate(Path(sys.argv[1]) if len(sys.argv)>1 else H/'m15-results')
