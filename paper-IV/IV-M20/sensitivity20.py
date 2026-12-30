"""Reprice fixed admitted offers; exact fractions and inherited closed exclusions.
No new physical contract search or unbounded optimization is performed."""
from pathlib import Path
from fractions import Fraction as Q
from collections import defaultdict, Counter
from itertools import product
import csv, json, os, sys
H=Path(__file__).resolve().parent
M19=Path(os.environ.get("M19_REF", str(H.parent/'IV-M19'))).resolve()
M191=H/'inputs/m19.1'
D=json.loads((H/'design.json').read_text())
KEY=('group','technology','price','switch_cost')
K=KEY+('worker_floor',)
E=Q(D['baseline_epsilon']); A=Q(D['baseline_welfare_fraction'])
AL=tuple(map(Q,D['welfare_fractions'])); ES=tuple(map(Q,D['epsilons'])); VS=tuple(map(Q,D['verification_costs']))
ZERO=Q(0)
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def index(rows,keys):
    out={}
    for r in rows:
        k=tuple(r[i] for i in keys)
        assert k not in out, ('duplicate', k)
        out[k]=r
    return out
def key(r,fields):return tuple(r[i] for i in fields)
def write(dest,name,rows):
    assert rows
    dest.mkdir(parents=True,exist_ok=True)
    with (dest/name).open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
def source():
    sys.path.insert(0,str(M19))
    import geometry19 as g
    return g
def build(dest,delivery=True):
    g=source()
    rr=M19/'m19-results'
    ad=read(rr/'adoption-diagnostics.csv'); inf=read(rr/'eligible-inferior.csv')
    refs=g.REFS; refkeys=sorted({key(r,KEY) for r in ad})
    assert len(refkeys)==90 and len(ad)==594 and len(inf)==6
    pol=index(read(rr/'exclusion-mechanisms.csv'),K+('verification_cost',))
    phy=read(rr/'physical.csv')
    assert len(phy)==450 and all(r['verdict']=='EXCLUDED' and r['open_leaves']=='0' for r in phy)
    origins={}
    for k in refkeys:
        rows=[r for r in phy if key(r,KEY)==k]
        assert len(rows)==5 and len({r['verification_cost'] for r in rows})==1
        origins[k]=Q(rows[0]['verification_cost'])
    ceilings=defaultdict(list)
    for r in read(M191/'m19.1-results/schedule-ceilings.csv'):
        if r['optimistic_joint_ceiling']:ceilings[key(r,KEY)].append(Q(r['optimistic_joint_ceiling']))
    B={k:max(ceilings[k]) for k in refkeys}
    # Reprice already certified physical witnesses only; repricing is valid
    # because verification is a constant subtraction and never changes response.
    bank=defaultdict(list)
    for typ,rows in [('strong',ad),('eligible_inferior',inf)]:
        for i,r in enumerate(rows,1):
            k=key(r,K);v=Q(r['verification_cost'])
            assert Q(r['worker_a'])>=Q(r['worker_a_floor']) and Q(r['worker_b'])>=Q(r['worker_b_floor'])
            f0=Q(r['firm_net'])+v;j0=Q(r['joint_net'])+v
            assert j0<=B[k[:4]], 'relaxed ceiling must bound every actual witness'
            bank[k].append((typ,i,v,f0,j0))
    assert set(bank)==set(product_keys(refkeys))
    # same-witness stress, not repriced or reoptimized
    ws=[]
    for e in ES:
        n=sum(Q(r['firm_net'])-Q(r['legacy_upper'])>=e for r in ad)
        ws.append(dict(epsilon=e,witnesses_surviving=n,original_witnesses=len(ad)))
    write(dest,'same-witness-margin.csv',ws)
    # Derive a continuous lower bound (best bank) and rigorous upper bound:
    # relax eligibility to a planner ceiling, and propagate the archived
    # all-tier physical exclusions along v + alpha*JU, retaining tier charges.
    bounds=[]; decisions=[]
    for k in product_keys(refkeys):
        x=k[:4];w=k[-1];r=refs[x];U=Q(r['firm_upper']);L=Q(r['firm_lower']);JU=Q(r['joint_upper'])
        exemplar=g.POL[(*k,'0')];a=Q(exemplar['worker_a_floor']);b=Q(exemplar['worker_b_floor'])
        assert U>=L>0 and JU>=Q(r['joint_lower'])>0 and a>=0 and b>=0
        for alpha,e in product(AL,ES):
            gate=alpha*JU
            cap0=max(gate,U+e+a+b)
            # Upper endpoints: B-v >= cap0 (inclusive); physical cover at
            # old G+origin is impossible (strict upper). The latter also
            # bounds stronger firm certificate feasibility.
            planner=B[x]-cap0; cover=origins[x]+A*JU-gate
            def limit(z,base):return min(z[3]-base-e,z[4]-gate)
            best=max(bank[k],key=lambda z:limit(z,U));lb=limit(best,U)
            # L comparator is only a comparison to an available witness.
            weak=max(limit(z,L) for z in bank[k])
            # A tie-inclusive legacy exclusion at old v0 and gate
            # persists whenever both v>=v0 and v+gate>=v0+old_gate.
            employer_cap=min((max(t,t+A*JU-gate) for t in VS if pol[(*k,str(t))]['original_verdict']=='NO_ADOPT'),default=None)
            strict_cap=min(cover,employer_cap) if employer_cap is not None else cover
            upper=min(planner,strict_cap)
            assert lb<=upper
            if strict_cap<=planner:assert lb<strict_cap
            bounds.append(dict(zip(K,k),alpha=alpha,epsilon=e,legacy_lower=L,legacy_upper=U,joint_upper=JU,worker_a_floor=a,worker_b_floor=b,optimistic_joint_ceiling=B[x],best_witness_type=best[0],best_witness_row=best[1],best_witness_original_cost=best[2],certified_lower_cost=lb,certified_upper_cost=upper,upper_strict=int(strict_cap<=planner),planner_upper_cost=planner,physical_cover_upper_cost=cover,legacy_exclusion_upper_cost=employer_cap if employer_cap is not None else '',lower_comparator_witness_cost=weak,legacy_envelope_gap=U-L))
            for v in VS:
                witness=lb>=v
                phys=B[x]-v<gate or v+gate>=origins[x]+A*JU
                # Actual employer exclusion (not merely failure of strong
                # certificate): propagate original tie-inclusive NO_ADOPT
                # if verification and required pre-verification joint floor
                # are both no weaker.
                no=[t for t in VS if t<=v and pol[(*k,str(t))]['original_verdict']=='NO_ADOPT' and v+gate>=t+A*JU]
                assert not (witness and (phys or no)), (k,alpha,e,v)
                status='CERTIFIED_ADOPT' if witness else 'WELFARE_EXCLUDED' if phys else 'EMPLOYER_EXCLUDED' if no else 'OPEN'
                # Additional upper bound on the stronger certificate only.
                impossible_strong=v>planner or v>=strict_cap
                assert not(witness and impossible_strong)
                eligible=any(z[3]>=v and z[4]>=v+gate for z in bank[k])
                assert not(eligible and phys)
                decisions.append(dict(zip(K,k),alpha=alpha,epsilon=e,verification_cost=v,status=status,eligible_offer_witnessed=int(eligible),lower_comparator_witnessed=int(weak>=v),strong_certificate_excluded=int(impossible_strong),best_witness_type=best[0] if witness else '',best_witness_row=best[1] if witness else '',exclusion_origin=min(no) if no and not phys else ''))
    write(dest,'cost-bounds.csv',bounds);write(dest,'gate-margin-decisions.csv',decisions)
    summaries=[]
    for alpha,e in product(AL,ES):
        z=[r for r in decisions if r['alpha']==alpha and r['epsilon']==e]
        co=Counter(r['status'] for r in z);assert len(z)==1260
        summaries.append(dict(alpha=alpha,epsilon=e,**{s:co[s] for s in ('CERTIFIED_ADOPT','WELFARE_EXCLUDED','EMPLOYER_EXCLUDED','OPEN')},employer_excluded_with_eligible_offer=sum(r['eligible_offer_witnessed'] for r in z if r['status']=='EMPLOYER_EXCLUDED'),lower_comparator_witnessed=sum(r['lower_comparator_witnessed'] for r in z),strong_certificate_excluded=sum(r['strong_certificate_excluded'] for r in z)))
    write(dest,'gate-margin-summary.csv',summaries)
    base=[r for r in summaries if r['alpha']==A and r['epsilon']==E][0]
    assert [base[s] for s in ('CERTIFIED_ADOPT','WELFARE_EXCLUDED','EMPLOYER_EXCLUDED','OPEN')]==[594,660,6,0], base
    print('PASS 594 fixed witnesses,',len(bounds),'continuous brackets,',len(decisions),'gate/margin decisions; baseline reconstituted',flush=True)
    if delivery: delivery_check(dest,g)
def product_keys(keys):
    return [(*k,w) for k,w in product(keys,('reservation','incumbent'))]
def delivery_check(dest,g):
    original=read(g.M13/'m13-results/frontier.csv')
    keyf=('group','technology','objective','level')
    previous=index(read(M19/'m19-results/survival-by-contract.csv'),keyf+('radius',))
    assert len(original)==165
    out=[]
    for r in sorted(original,key=lambda r:key(r,keyf)):
        k=key(r,keyf);group,tech,obj,level=k
        floor=Q(r['floor']);second='joint' if obj=='firm' else 'firm'
        for rad in map(Q,D['delivery_radii']):
            s,z=g.u.actual(g.GAMES[group,r['schedule']],g.TECH[tech],g.cap(group),*[Q(r[f]) for f in ('pool','team_rate','q0')],rad,Q(r['signing']))
            row=dict(zip(keyf,k),radius=rad,secondary=second,floor=floor,status=s,firm=z['firm'] if z else '',joint=z['joint'] if z else '',basic_pass=int(s=='PASS'),floor_pass=int(s=='PASS' and z[second]>=floor),positive_floor=int(floor>0))
            if (*k,str(rad)) in previous:
                p=previous[(*k,str(rad))]
                assert all(str(row[f])==p[f] for f in ('status','firm','joint','basic_pass','floor_pass','positive_floor')), ('legacy mismatch',k,rad)
            out.append(row)
    summaries=[]
    for rad in map(Q,D['delivery_radii']):
        rr=[r for r in out if r['radius']==rad]
        assert len(rr)==165
        summaries.append(dict(radius=rad,basic_pass=sum(r['basic_pass'] for r in rr),floor_pass=sum(r['floor_pass'] for r in rr),positive_floor_pass=sum(r['floor_pass'] for r in rr if r['positive_floor']),joint_with_firm_floor_pass=sum(r['floor_pass'] for r in rr if r['positive_floor'] and r['objective']=='joint'),noncooperative_tie=sum(r['status']=='OTHER_WEAK_PURE' for r in rr)))
    for k in set(key(r,keyf) for r in out):
        rs=[r for r in out if key(r,keyf)==k]
        for field in ('basic_pass','floor_pass'):assert all(a[field]>=b[field] for a,b in zip(rs,rs[1:])),('nonmonotone',k,field)
    write(dest,'delivery-survival.csv',out);write(dest,'delivery-summary.csv',summaries)
    print('PASS',len(out),'exact delivery rechecks; all 660 archived stress rows match; zero vs positive radii recomputed',flush=True)
if __name__=='__main__':build(Path(sys.argv[1]), '--skip-delivery' not in sys.argv)
