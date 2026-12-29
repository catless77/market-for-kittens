"""Recompute the finite low-welfare rival bank from pinned raw ledger and
replay any all-tier challenges under independent geometry."""
from audit17 import *
CK=(*KEYS,'tier')
def run_counter():
    refs,src=reference()
    roster=set(product(D9['groups'],TECH,CFG['prices'],CFG['switch_costs'],CFG['worker_floors']))
    rows=a.index(read(R/'ungated.csv'),KEYS);eq(set(rows),roster,'counterfactual complete roster')
    decisions=a.index(read(R/'policy.csv'),DK)
    ats=a.index(read(R/'ungated-attempts.csv'),CK);by=defaultdict(dict);proof=defaultdict(list)
    for k,z in ats.items():
        check(k[:-1] in rows and k[-1] in TIERS,'challenge valid key');by[k[:-1]][k[-1]]=z
    for z in read(R/'ungated-covers.csv'):proof[tuple(z[f] for f in CK)].append(z)
    total=Counter();nleaves=0
    for k,z in rows.items():
        g,t,ps,ts,w=k;ref=refs[k[:4]];_,_,_,_,wa,wb,gate=bounds(ref,w,Z)
        eq(Q(z['gate']),gate,'fixed gate provenance')
        best=None
        for n in TIERS:
            c=inside(n,Q(ps),Q(ts))
            for obj in ('firm','joint'):
                s=src[g,t,obj,n,ps];vals=tuple(Q(s[f]) for f in ('pool','team_rate','q0'))
                # Original signed h is nonnegative. Every source witness has
                # baseline participation, independently verified. Recompute
                # raw pre-payment ledger then test new equal signed transfer.
                x=exact(g,t,n,s['schedule'],*vals,Q(s['signing']),c,Z,Z,Z)
                h=max(-K,wa-x['pre_worker_a'],wb-x['pre_worker_b'])
                F=x['pre_firm']-c-2*h;J=x['pre_joint']-c
                if h>K or F<Z or J<Z:continue
                if J>=gate:continue
                candidate=exact(g,t,n,s['schedule'],*vals,h,c,-K,wa,wb)
                if best is None or F>best[2]['firm']:best=(n,obj,candidate)
        aa=by.pop(k,{})
        if best is None:
            eq(z['verdict'],'NO_LOW_RIVAL_IN_BANK','finite bank only')
            eq(z['basis'],'FINITE_BANK','no candidate');check(not aa,'no challenge without rival')
            check(not any(z[f] for f in ('rival_tier','rival_objective','rival_firm','rival_joint','rival_transfer','rival_worker_a','rival_worker_b')),'no invented rival')
        else:
            n,obj,x=best
            eq(z['rival_tier'],n,'best low rival tier');eq(z['rival_objective'],obj,'best low rival objective')
            for f in ('firm','joint','transfer','worker_a','worker_b'):eq(Q(z['rival_'+f]),x[f],'raw best low rival '+f)
            F=x['firm'];check(x['joint']<gate,'strictly subfloor unrestricted rival')
            if z['basis']=='POLICY_WITNESS':
                d=decisions[(*k,'0')];eq(d['verdict'],'ADOPT','certified gate witness')
                eq(z['verdict'],'LOW_RIVAL_BEATEN','known low rival beaten only')
                eq(z['challenge_tier'],d['tier'],'source witness tier');eq(Q(z['challenge_firm']),Q(d['firm_net']),'source firm');eq(Q(z['challenge_joint']),Q(d['joint_net']),'source joint')
                check(Q(d['firm_net'])>=F+EPS and Q(d['joint_net'])>=gate,'strict rival comparison');check(not aa,'no extra challenge rows')
            else:
                eq(z['basis'],'CONTINUOUS_CHALLENGE','direct global challenge')
                fw=F;jw=max(gate,F+wa+wb);fs=F+EPS;js=max(gate,fs+wa+wb)
                wins=[]
                for tier,r in aa.items():
                    c=inside(tier,Q(ps),Q(ts));d=Q(TIERS[tier]['radius']);kk=(*k,tier)
                    for f,val in [('firm_weak',fw),('joint_weak',jw),('firm_strong',fs),('joint_strong',js),('cost',c),('radius',d),('transfer_lower',-K),('worker_a_floor',wa),('worker_b_floor',wb),('source_upper',Q(src[g,t,'firm',tier,ps]['source_upper']))]:eq(Q(r[f]),val,'challenge '+f)
                    if r['verdict']=='ACCEPTED':
                        check(r['basis'] in ('REOPTIMIZED_TRANSFER','COOPERATIVE_CELL'),'valid direct witness')
                        x=exact(g,t,tier,r['schedule'],*[Q(r[f]) for f in ('pool','team_rate','q0','transfer')],c,-K,wa,wb)
                        for f,val in x.items():eq(Q(r[f]),val,'raw challenger '+f)
                        check(x['firm']>=fs and x['joint']>=js,'direct gate witness beats known low rival')
                        eq(int(r['leaves']),0,'no accepted leaves');eq(int(r['open_leaves']),0,'no accepted open leaves');check(kk not in proof,'no spurious positive cover')
                        wins.append((tier,x))
                    else:
                        eq(r['basis'],'WEAK_COVER','continuous proof only')
                        check(not r['schedule'] and not r['transfer'],'no invented witness')
                        ll=proof.pop(kk);nleaves+=len(ll)
                        verify_cover((*k,'0',tier),r,ll,fw,jw,wa,wb,c,d)
                if wins:
                    eq(len(wins),1,'one admitted challenge');tier,x=wins[0]
                    eq(z['verdict'],'LOW_RIVAL_BEATEN','known rival beaten');eq(z['challenge_tier'],tier,'challenge tier')
                    eq(Q(z['challenge_firm']),x['firm'],'actual challenge firm');eq(Q(z['challenge_joint']),x['joint'],'actual challenge joint')
                else:
                    eq(set(aa),set(TIERS),'challenge complete all-tier roster')
                    if all(r['verdict']=='EXCLUDED' for r in aa.values()):
                        eq(z['verdict'],'LOW_RIVAL_DOMINATES_ALL_GATED','even a tie impossible')
                    else:
                        check(any(r['verdict']=='UNRESOLVED' for r in aa.values()),'explicit open tier')
                        eq(z['verdict'],'UNRESOLVED','challenge unresolved')
        if z['verdict']!='LOW_RIVAL_BEATEN':check(not any(z[f] for f in ('challenge_tier','challenge_firm','challenge_joint')),'no fictional challenger')
        total[z['verdict']]+=1
    check(not by and not proof,'no orphan challenge rows')
    print(f'PASS {len(rows)} unrestricted rival diagnostics; {dict(sorted(total.items()))}; {len(ats)} direct tier attempts; {nleaves} exact leaves; {a.N} independent assertions',flush=True)
if __name__=='__main__':run_counter()
