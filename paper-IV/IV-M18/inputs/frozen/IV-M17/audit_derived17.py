"""Independent exact bracket and comparison replay from source and audited policy."""
from audit17 import *
def run_derived():
    refs,src=reference();rows=a.index(read(R/'policy.csv'),DK)
    br=a.index(read(R/'cost-brackets.csv'),KEYS)
    roster=set(product(D9['groups'],TECH,CFG['prices'],CFG['switch_costs'],CFG['worker_floors']))
    eq(set(br),roster,'bracket roster')
    for k,r in br.items():
        best=None;hi=None
        for sv in CFG['verification_costs']:
            d=rows[(*k,sv)];v=Q(sv);ref=refs[k[:4]]
            if d['verdict']=='ADOPT':
                # Cost change applies only to firm and joint; participation
                # is fixed. Both net inequalities must hold at the endpoint.
                cap=v+min(Q(d['firm_net'])-Q(ref['firm_upper'])-EPS,Q(d['joint_net'])-A*Q(ref['joint_upper']))
                check(cap>=v,'endpoint supports actual tested cost')
                if best is None or cap>best[0]:best=(cap,sv,d['tier'])
            if d['basis']=='ALL_TIER_COVER':
                check(d['verdict']=='NO_ADOPT','direct exclusion source')
                if hi is None or v<hi:hi=v
        if best is not None:
            eq(Q(r['adopt_through']),best[0],'strong lower endpoint')
            eq(r['witness_cost'],best[1],'witness origin');eq(r['witness_tier'],best[2],'witness tier')
        else:check(not(r['adopt_through'] or r['witness_cost'] or r['witness_tier']),'no invented lower')
        if hi is not None:eq(Q(r['exclude_from']),hi,'weak upper endpoint')
        else:check(not r['exclude_from'],'no invented upper')
        if best is not None and hi is not None:
            check(best[0]<hi,'nonoverlapping verified intervals');eq(Q(r['gap']),hi-best[0],'bracket width')
        else:check(not r['gap'],'no invented interval')
    legacy=a.index(read(R/'legacy-anchor.csv'),REFKEY);eq(set(legacy),set(refs),'anchor roster')
    for k,r in legacy.items():
        x=refs[k];J=x['legacy_joint'];gate=A*Q(x['joint_upper'])
        eq(r['tier'],x['legacy_tier'],'actual selected legacy contract')
        eq(Q(r['legacy_joint']),J,'raw selected legacy joint');eq(Q(r['gate']),gate,'same welfare gate')
        eq(Q(r['welfare_gap']),gate-J,'legacy welfare gap');eq(int(r['passes_gate']),int(J>=gate),'legacy comparison')
    prev=a.index(read(R/'previous-rivals.csv'),(*KEYS,'target_tier'))
    source=[r for r in read(REF/'m16-results/rival-witnesses.csv') if r['verdict']!='NO_ADMITTED_RIVAL_IN_BANK']
    eq(set(prev),{(*[r[f] for f in KEYS],r['tier']) for r in source},'prior admitted rival roster')
    for s in source:
        r=prev[(*[s[f] for f in KEYS],s['tier'])];k=tuple(r[f] for f in REFKEY)
        n=s['rival_tier'];g,t,ps,ts=k;q=src[g,t,s['rival_source_objective'],n,ps];wa,wb=(Z,Z) if s['worker_floor']=='reservation' else (Q(refs[k]['worker_a_ref']),Q(refs[k]['worker_b_ref']))
        x=exact(g,t,n,q['schedule'],*[Q(q[f]) for f in ('pool','team_rate','q0')],Q(s['rival_transfer']),inside(n,Q(ps),Q(ts)),-K,wa,wb)
        eq(Q(s['rival_joint']),x['joint'],'prior admitted rival raw joint')
        gate=A*Q(refs[k]['joint_upper'])
        eq(r['rival_tier'],n,'rival tier');eq(Q(r['rival_joint']),x['joint'],'actual rival ledger')
        eq(Q(r['gate']),gate,'rival welfare gate');eq(int(r['passes_gate']),int(x['joint']>=gate),'previous rivals need not all be harmful')
    print(f'PASS {len(br)} cost brackets, {len(legacy)} legacy anchors, {len(prev)} prior rival gates; {a.N} independent assertions',flush=True)
if __name__=='__main__':run_derived()
