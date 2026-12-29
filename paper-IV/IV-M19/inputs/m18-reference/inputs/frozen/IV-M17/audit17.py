"""Independent audit of policy roster, reference envelopes, raw witnesses,
continuous exclusions and monotone propagation. Inherits raw-ledger geometry
only; no imports from model17 or experiment17."""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys,json
from collections import defaultdict,Counter
from itertools import product
from functools import lru_cache
H=Path(__file__).resolve().parent;R=H/'m17-results';REF=H/'inputs/m16-reference'
sys.path.insert(0,str(REF));import audit16 as a;sys.path.pop(0)
Z,B,K=a.Z,a.B,a.K;eq=a.eq;check=a.check;read=a.read
CFG=json.loads((H/'inputs/design.json').read_text())
OLD=json.loads((a.M15/'inputs/design.json').read_text())
D8=json.loads((a.a.M08/'inputs/design.json').read_text())
D9=json.loads((a.a.M09/'inputs/design.json').read_text())
GROUPS={g['name']:g for g in D8['groups']};TECH={t['name']:t for t in D9['technologies']};TIERS={t['name']:t for t in OLD['tiers']}
GAMES=a.a.load()
CACHE={(g,s):a.a.games(GAMES,GROUPS[g],s) for g,s in product(D9['groups'],D9['schedules'])}
KEYS=('group','technology','price','switch_cost','worker_floor')
DK=(*KEYS,'verification_cost');AK=(*DK,'tier')
REFKEY=KEYS[:4]
A=Q(CFG['welfare_retention']);EPS=Q(CFG['strict_employer_improvement'])
def inside(n,p,t):
    return t if n=='off' else p*Q(TIERS[n]['weight'])
def reference():
    src=a.index(read(a.M15/'m15-results/tier-frontier.csv'),('group','technology','objective','tier','price'))
    ref=a.index(read(REF/'m16-results/reference.csv'),REFKEY)
    roster=set(product(D9['groups'],TECH,CFG['prices'],CFG['switch_costs']))
    out={}
    for k in sorted(roster):
        g,t,ps,ts=k;pr=Q(ps);tau=Q(ts);r=ref[k];base={}
        for obj in ('firm','joint'):
            lo={};hi={}
            for n in TIERS:
                s=src[g,t,obj,n,ps];eq(s['verdict'],'GAP_CERTIFIED','frozen eligible source')
                c=inside(n,pr,tau)
                lo[n]=Q(s['gross_lower'])-c;hi[n]=Q(s['gross_upper'])-c
            best=max(TIERS,key=lambda n:lo[n])
            eq(Q(r[obj+'_lower']),lo[best],'legacy envelope lower')
            eq(Q(r[obj+'_upper']),max(hi.values()),'legacy envelope upper')
            eq(r[obj+'_witness_tier'],best,'legacy selected anchor')
            w=src[g,t,obj,best,ps]
            vv=exact(g,t,best,w['schedule'],*[Q(w[x]) for x in ('pool','team_rate','q0','signing')],inside(best,pr,tau),Z,Z,Z)
            eq(vv[obj],lo[best],'raw anchor attained')
            if obj=='firm':
                eq(Q(r['worker_a_ref']),vv['worker_a'],'actor A frozen anchor')
                eq(Q(r['worker_b_ref']),vv['worker_b'],'actor B frozen anchor')
                base.update(legacy_joint=vv['joint'],legacy_tier=best)
        out[k]=dict(**r,**base)
    return out,src
@lru_cache(maxsize=6000)
def exact(g,t,n,sch,p,s,q,h,c,low,wa,wb):
    if n=='off':eq(s,Z,'off is physically zero')
    return a.raw_actual(CACHE[g,sch],TECH[t],Q(GROUPS[g]['false_cap']),p,s,q,Q(TIERS[n]['radius']),h,low,wa,wb,c)
@lru_cache(maxsize=4000)
def prep(g,s,h,pc):return a.u.prepare(CACHE[g,s],h,pc)
def bounds(ref,w,v):
    wa,wb=(Z,Z) if w=='reservation' else (Q(ref['worker_a_ref']),Q(ref['worker_b_ref']))
    L,U=Q(ref['firm_lower']),Q(ref['firm_upper']);gate=A*Q(ref['joint_upper'])
    # Derive from NET accounting (not from M16 adapter).
    return L+v,max(gate, L+wa+wb)+v,U+EPS+v,max(gate,U+EPS+wa+wb)+v,wa,wb,gate
def verify_cover(k,r,rows,fw,jw,wa,wb,c,d):
    g,t,ps,ts,w,vs,n=k;tech=TECH[t];cap=Q(GROUPS[g]['false_cap'])
    eq(len(rows),int(r['leaves']),'cover cardinality');parts=defaultdict(list)
    for leaf in rows:parts[leaf['schedule'],leaf['piece']].append(leaf)
    opened=0
    for sch,pc in product(D9['schedules'],a.pieces(n,d)):
        by=a.index(parts.pop((sch,pc[0])),('path',));qh=a.a.cap_quality(CACHE[g,sch],tech,jw+c,cap)
        if qh is None:
            eq(set(by),{('',)},'empty welfare root');z=by[('',)]
            eq(z['kind'],'NO_WELFARE_CAP','physical root impossible')
            check(not z['q_lo'] and not z['q_hi'],'empty root endpoints');continue
        todo=[('',B,qh)]
        while todo:
            path,lo,hi=todo.pop();z=by.pop((path,),None)
            if z is None:
                check(any(k[0].startswith(path+'0') for k in by) and any(k[0].startswith(path+'1') for k in by),'both closed quality halves')
                mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)]);continue
            eq(Q(z['q_lo']),lo,'exact left endpoint');eq(Q(z['q_hi']),hi,'exact right endpoint')
            empty=a.no_feasible(prep(g,sch,hi,pc),hi,pc,a.a.fee(tech,lo),fw,jw,cap,c,-K,wa,wb)
            if z['kind']=='EXCLUDED':check(empty,'independent weak exclusion')
            else:
                eq(z['kind'],'OPEN','truthful open leaf');check(not empty,'optimistic set survives');opened+=1
        check(not by,'no orphan leaves')
    check(not parts,'no orphan schedule/rate pieces')
    eq(int(r['open_leaves']),opened,'open leaf count')
    eq(r['verdict'],'UNRESOLVED' if opened else 'EXCLUDED','continuous cover disposition')
def run():
    refs,src=reference()
    decisions=a.index(read(R/'policy.csv'),DK);attempts=a.index(read(R/'attempts.csv'),AK)
    expected=set(product(D9['groups'],TECH,CFG['prices'],CFG['switch_costs'],CFG['worker_floors'],CFG['verification_costs']))
    eq(set(decisions),expected,'complete policy roster')
    grouped=defaultdict(dict);proof=defaultdict(list)
    for k,r in attempts.items():
        check(k[:-1] in decisions and k[-1] in TIERS,'attempt belongs to known case and tier')
        grouped[k[:-1]][k[-1]]=r
    for r in read(R/'covers.csv'):proof[tuple(r[x] for x in AK)].append(r)
    count=Counter();leaf_count=0;direct={}
    for k,d in decisions.items():
        g,t,ps,ts,w,vs=k;v=Q(vs);ref=refs[k[:4]];fw,jw,fs,js,wa,wb,gate=bounds(ref,w,v)
        for f,val in [('gate',gate),('legacy_lower',Q(ref['firm_lower'])),('legacy_upper',Q(ref['firm_upper'])),('worker_a_floor',wa),('worker_b_floor',wb)]:eq(Q(d[f]),val,'policy '+f)
        aa=grouped.pop(k,{})
        if d['basis']=='MONOTONE_EXCLUSION':
            check(not aa and d['verdict']=='NO_ADOPT','monotone result with no new attempts')
            ancestor=(*k[:-1],d['origin_cost']);check(ancestor in direct,'earlier direct actual proof')
            eq(direct[ancestor],'NO_ADOPT','direct all-tier source must exclude')
            check(Q(d['origin_cost'])<v,'strictly greater expense')
        else:
            eq(Q(d['origin_cost']),v,'direct cost provenance')
            accepted=[]
            for n,r in aa.items():
                kk=(*k,n);c=inside(n,Q(ps),Q(ts));rad=Q(TIERS[n]['radius'])
                for f,val in [('firm_weak',fw),('joint_weak',jw),('firm_strong',fs),('joint_strong',js),('cost',c),('radius',rad),('transfer_lower',-K),('worker_a_floor',wa),('worker_b_floor',wb),('source_upper',Q(src[g,t,'firm',n,ps]['source_upper']))]:eq(Q(r[f]),val,'attempt '+f)
                count['attempts']+=1
                if r['verdict']=='ACCEPTED':
                    check(r['basis'] in ('BANK','REOPTIMIZED_TRANSFER','COOPERATIVE_CELL'),'valid witness basis')
                    x=exact(g,t,n,r['schedule'],*[Q(r[f]) for f in ('pool','team_rate','q0','transfer')],c,-K,wa,wb)
                    for f,val in x.items():eq(Q(r[f]),val,'raw witness '+f)
                    # Direct NET constraints: verify real cost once in each ledger.
                    F=x['firm']-v;J=x['joint']-v
                    check(F>=Q(ref['firm_upper'])+EPS and J>=gate,'strict opt-in beats every legacy option and passes gate')
                    check(x['worker_a']>=wa and x['worker_b']>=wb and F+x['worker_a']+x['worker_b']<=J,'net consent and conservation')
                    eq(x['transfer'],max(-K,wa-x['pre_worker_a'],wb-x['pre_worker_b']),'optimal common fixed transfer')
                    eq(int(r['leaves']),0,'no accepted leaves');eq(int(r['open_leaves']),0,'no accepted open leaves')
                    check(kk not in proof,'no spurious positive proof')
                    accepted.append((n,F,J));count['witnesses']+=1
                else:
                    eq(r['basis'],'WEAK_COVER','continuous proof only')
                    check(all(not r[f] for f in ('schedule','transfer','firm','joint')),'no invented witness')
                    rows=proof.pop(kk);leaf_count+=len(rows)
                    verify_cover(kk,r,rows,fw,jw,wa,wb,c,rad)
                    count[r['verdict']]+=1
            if accepted:
                eq(len(accepted),1,'single explicit witness');n,F,J=accepted[0]
                eq(d['verdict'],'ADOPT','adoption');eq(d['basis'],'STRONG_WITNESS','adoption proof basis')
                eq(d['tier'],n,'witness tier');eq(Q(d['firm_net']),F,'net firm');eq(Q(d['joint_net']),J,'net joint')
            else:
                eq(set(aa),set(TIERS),'all five tiers tested when no positive witness')
                if all(r['verdict']=='EXCLUDED' for r in aa.values()):
                    eq(d['verdict'],'NO_ADOPT','even tie with legacy lower impossible')
                    eq(d['basis'],'ALL_TIER_COVER','global exclusion');direct[k]='NO_ADOPT'
                else:
                    check(any(r['verdict']=='UNRESOLVED' for r in aa.values()),'open tier')
                    eq(d['verdict'],'UNRESOLVED','global gap');eq(d['basis'],'OPEN_TIER_COVER','global open cover')
        if d['verdict']!='ADOPT':check(not(d['tier'] or d['firm_net'] or d['joint_net']),'no invented policy witness')
        count[d['verdict']]+=1
    check(not grouped and not proof,'no orphan attempts or proofs')
    print(f'PASS {len(decisions)} policy decisions; {count["ADOPT"]} adopt, {count["NO_ADOPT"]} no-adopt, {count["UNRESOLVED"]} unresolved; {count["attempts"]} tier attempts; {leaf_count} exact leaves; {len(direct)} direct global exclusions; {a.N} independent assertions',flush=True)
if __name__=='__main__':run()
