"""Independent bargaining intervals and finite-bank rival certificates."""
from pathlib import Path
from fractions import Fraction as Q
import json
from itertools import product
from functools import lru_cache
import audit16 as a
R=a.R;read=a.read;Z=a.Z;K=a.K
def run():
    old=json.loads((a.M15/'inputs/design.json').read_text());tiers={r['name']:r for r in old['tiers']}
    des8=json.loads((a.a.M08/'inputs/design.json').read_text());des9=json.loads((a.a.M09/'inputs/design.json').read_text())
    groups={g['name']:g for g in des8['groups']};techs={t['name']:t for t in des9['technologies']};data=a.a.load()
    cache={(g,s):a.a.games(data,groups[g],s) for g,s in product(des9['groups'],des9['schedules'])}
    oldrows=a.index(read(a.M15/'m15-results/tier-frontier.csv'),['group','technology','objective','tier','price'])
    keys=['group','technology','price','switch_cost','tier','transfer_mode','worker_floor']
    accepted=a.index([r for r in read(R/'alignment.csv') if r['verdict']=='ACCEPTED'],keys)
    intervals=a.index(read(R/'transfer-intervals.csv'),keys);rivals=a.index(read(R/'rival-witnesses.csv'),keys)
    a.eq(set(intervals),set(accepted),'bargaining interval exact roster')
    a.eq(set(rivals),set(accepted),'rival diagnostic exact roster')
    @lru_cache(maxsize=6000)
    def candidate(g,t,n,sch,p,s,q,c,low,wa,wb):
        # Obtain pre-transfer margins using the raw ledger directly.
        gs=cache[g,sch];d=Q(tiers[n]['radius']);tech=techs[t];cap=Q(groups[g]['false_cap'])
        if n=='off':a.eq(s,Z,'off rival rate')
        # All candidate contracts come from independent certified M15 lower
        # witnesses. Recompute worker pre-signing floors, no primary solver.
        rl=max(Z,s-d);rh=min(a.T,s+d);rect=tuple(dict.fromkeys(((p*q,rl),(p,rl),(p,rh),(p*q,rh))))
        ww=[[],[]];ff=[];jj=[]
        fee=a.a.fee(tech,q)
        for game in gs:
            cc=next(ab for ab,z in game.items() if z[7]);z=game[cc]
            for i in (0,1):
                v=z[i]
                ww[i].extend(v[0]+v[1]*p+v[2]*y+v[3]*r for y,r in rect)
            ff.extend(a.u.val(z[2],(p,r))-fee*z[4] for r in (rl,rh))
            jj.append(z[3]-fee*z[4])
        h=max(low,wa-min(ww[0]),wb-min(ww[1]))
        if h>K or min(ff)-2*h-c<Z or min(jj)-c<Z:return None
        return a.raw_actual(gs,tech,cap,p,s,q,d,h,low,wa,wb,c)
    for k,r in accepted.items():
        g,t,ps,ts,n,mode,wfloor=k;p=Q(ps);tau=Q(ts);c=Q(r['cost']);wa,wb=Q(r['worker_a_floor']),Q(r['worker_b_floor'])
        v=intervals[k];hlo=Q(r['transfer']);F=Q(r['firm_strong'])
        hhi=min(K,(Q(r['pre_firm'])-c-F)/2)
        a.check(hlo<=hhi,'nonempty signed feasible interval')
        charge=max(Z,-hhi*2)
        for field,val in [('h_min',hlo),('h_max',hhi),('min_total_contribution',charge),('excess_over_bill',max(Z,charge-c)),('firm_at_min_charge',Q(r['pre_firm'])-c-2*hhi),('worker_a_at_min_charge',Q(r['pre_worker_a'])+hhi),('worker_b_at_min_charge',Q(r['pre_worker_b'])+hhi)]:
            a.eq(Q(v[field]),val,'interval '+field)
        a.check(Q(v['firm_at_min_charge'])>=F and Q(v['worker_a_at_min_charge'])>=wa and Q(v['worker_b_at_min_charge'])>=wb,'least-charge offer participation')
        # Test ALL different tiers' two original fixed candidate contracts.
        options=[]
        for alt in tiers:
            if alt==n:continue
            ac=tau if alt=='off' else p*Q(tiers[alt]['weight'])
            low=max(-K,-ac/2) if mode=='bill_only' else -K
            for obj in ('firm','joint'):
                src=oldrows[g,t,obj,alt,ps]
                q=candidate(g,t,alt,src['schedule'],Q(src['pool']),Q(src['team_rate']),Q(src['q0']),ac,low,wa,wb)
                if q is not None:options.append((alt,obj,q))
        z=rivals[k]
        if not options:
            a.eq(z['verdict'],'NO_ADMITTED_RIVAL_IN_BANK','finite-bank absent')
            a.check(not z['rival_firm'] and not z['rival_tier'],'no invented rival');continue
        alt,obj,q=max(options,key=lambda row:row[2]['firm'])
        a.eq(z['rival_tier'],alt,'rival exact tier');a.eq(z['rival_source_objective'],obj,'rival exact provenance')
        for field,col in [('firm','rival_firm'),('joint','rival_joint'),('transfer','rival_transfer'),('worker_a','rival_worker_a'),('worker_b','rival_worker_b')]:
            a.eq(Q(z[col]),q[field],'raw rival '+field)
        diff=q['firm']-Q(r['firm'])
        a.eq(Q(z['gain_over_max_share_witness']),diff,'rival max-share comparison')
        a.eq(Q(z['gain_over_min_charge_offer']),q['firm']-Q(v['firm_at_min_charge']),'rival min-charge comparison')
        a.eq(z['verdict'],'RIVAL_DOMINATES_FIXED_WITNESS' if diff>0 else 'NO_DOMINANCE_IN_BANK','finite-bank interpretation')
    print(f'PASS {len(intervals)} exact bargaining intervals and {len(rivals)} finite-bank diagnostics; {a.N} independent assertions')
if __name__=='__main__':run()
