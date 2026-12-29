"""Independently replay known-rival challenge using exact admitted rival floors."""
from fractions import Fraction as Q
import json
from itertools import product
from functools import lru_cache
from collections import defaultdict
import audit16 as a
R=a.R;read=a.read;Z=a.Z;B=a.B;K=a.K
KEYS=['group','technology','price','switch_cost','tier','transfer_mode','worker_floor']
def run():
    old=json.loads((a.M15/'inputs/design.json').read_text())
    tiers={r['name']:r for r in old['tiers']}
    des8=json.loads((a.a.M08/'inputs/design.json').read_text());des9=json.loads((a.a.M09/'inputs/design.json').read_text())
    groups={g['name']:g for g in des8['groups']};techs={t['name']:t for t in des9['technologies']};data=a.a.load()
    cache={(g,s):a.a.games(data,groups[g],s) for g,s in product(des9['groups'],des9['schedules'])}
    @lru_cache(maxsize=3200)
    def pr(g,s,h,pc):return a.u.prepare(cache[g,s],h,pc)
    src=a.index(read(a.M15/'m15-results/tier-frontier.csv'),['group','technology','objective','tier','price'])
    refs=a.index(read(R/'reference.csv'),KEYS[:4])
    origin=a.index([r for r in read(R/'alignment.csv') if r['verdict']=='ACCEPTED'],KEYS)
    rv=a.index([r for r in read(R/'rival-witnesses.csv') if r['verdict']!='NO_ADMITTED_RIVAL_IN_BANK'],KEYS)
    rows=a.index(read(R/'global-challenge.csv'),KEYS)
    a.eq(set(rows),set(origin)&set(rv),'complete known-rival challenge roster')
    cover=defaultdict(list)
    for r in read(R/'global-cover.csv'):cover[tuple(r[k] for k in KEYS)].append(r)
    leaves=ac=ex=un=0
    for k,z in rows.items():
        g,t,ps,ts,n,mode,wfloor=k;reference=refs[k[:4]];rival=rv[k]
        p,tau=Q(ps),Q(ts);c=tau if n=='off' else p*Q(tiers[n]['weight']);d=Q(tiers[n]['radius'])
        low=max(-K,-c/2) if mode=='bill_only' else -K
        wa,wb=(Z,Z) if wfloor=='reservation' else (Q(reference['worker_a_ref']),Q(reference['worker_b_ref']))
        eps=Q(a.CFG['strict_employer_improvement']);alpha=Q(a.CFG['welfare_retention'])
        fw=Q(rival['rival_firm']);fs=fw+eps
        jw=max(alpha*Q(reference['joint_lower']),fw+wa+wb)
        js=max(alpha*Q(reference['joint_upper']),fs+wa+wb)
        a.eq(z['known_rival_tier'],rival['rival_tier'],'rival tier provenance')
        a.eq(z['known_rival_source'],rival['rival_source_objective'],'rival source provenance')
        a.check(z['known_rival_tier']!=n,'different admitted rival tier')
        for field,value in [('known_rival_firm',fw),('firm_weak',fw),('firm_strong',fs),('joint_weak',jw),('joint_strong',js),('cost',c),('radius',d),('transfer_lower',low),('worker_a_floor',wa),('worker_b_floor',wb),('source_upper',Q(src[g,t,'firm',n,ps]['source_upper']))]:
            a.eq(Q(z[field]),value,'challenge '+field)
        tech=techs[t];cap=Q(groups[g]['false_cap'])
        if z['verdict']=='ACCEPTED':
            a.check(z['basis'] in ('REOPTIMIZED_TRANSFER','COOPERATIVE_CELL'),'challenge actual witness basis')
            pool,s,q,h=(Q(z[v]) for v in ('pool','team_rate','q0','transfer'))
            if n=='off':a.eq(s,Z,'off exact zero')
            v=a.raw_actual(cache[g,z['schedule']],tech,cap,pool,s,q,d,h,low,wa,wb,c)
            for name,val in v.items():a.eq(Q(z[name]),val,'actual challenge '+name)
            a.check(v['firm']>=fs and v['joint']>=js,'beats known rival with welfare and consent floors')
            a.eq(int(z['leaves']),0,'no accepted cover');a.eq(int(z['open_leaves']),0,'no accepted open leaves')
            a.check(k not in cover,'no spurious rows');ac+=1;continue
        a.check(z['verdict'] in ('EXCLUDED','UNRESOLVED'),'truthful challenge status')
        a.check(not z['schedule'] and not z['transfer'],'no invented witness')
        if z['basis']=='GROSS_CAP':
            a.eq(mode,'bill_only','gross cap only bill sharing')
            a.check(Q(z['source_upper'])<fw,'unconditional gross employer cap below admitted rival')
            a.eq(z['verdict'],'EXCLUDED','analytic exclusion');a.eq(int(z['leaves']),0,'no cover')
            a.eq(int(z['open_leaves']),0,'no open analytic leaf');a.check(k not in cover,'no analytic cover rows');ex+=1;continue
        a.eq(z['basis'],'WEAK_COVER','exact weak challenge cover')
        rs=cover.pop(k);a.eq(len(rs),int(z['leaves']),'cover count');leaves+=len(rs)
        per=defaultdict(list)
        for leaf in rs:per[leaf['schedule'],leaf['piece']].append(leaf)
        opened=0
        for sch,pc in product(des9['schedules'],a.pieces(n,d)):
            by=a.index(per.pop((sch,pc[0])),['path']);qh=a.a.cap_quality(cache[g,sch],tech,jw+c,cap)
            if qh is None:
                a.eq(set(by),{('',)},'empty welfare root')
                r=by[('',)];a.eq(r['kind'],'NO_WELFARE_CAP','physical exclusion')
                a.check(not r['q_lo'] and not r['q_hi'],'empty root endpoints');continue
            todo=[('',B,qh)]
            while todo:
                path,lo,hi=todo.pop();v=by.pop((path,),None)
                if v is None:
                    a.check(any(key[0].startswith(path+'0') for key in by) and any(key[0].startswith(path+'1') for key in by),'both closed quality halves')
                    mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)]);continue
                a.eq(Q(v['q_lo']),lo,'exact left endpoint');a.eq(Q(v['q_hi']),hi,'exact right endpoint')
                empty=a.no_feasible(pr(g,sch,hi,pc),hi,pc,a.a.fee(tech,lo),fw,jw,cap,c,low,wa,wb)
                if v['kind']=='EXCLUDED':a.check(empty,'independent weak challenge exclusion')
                else:a.eq(v['kind'],'OPEN','unresolved leaf');a.check(not empty,'optimistic set survives');opened+=1
            a.check(not by,'no orphan leaves')
        a.check(not per,'no orphan schedule pieces')
        a.eq(int(z['open_leaves']),opened,'open leaf count')
        a.eq(z['verdict'],'UNRESOLVED' if opened else 'EXCLUDED','truthful challenge status')
        if opened:un+=1
        else:ex+=1
    a.check(not cover,'no orphan challenge covers')
    print(f'PASS {len(rows)} known-rival challenges ({ac} beat known rival, {ex} excluded, {un} unresolved); {leaves} exact covers; {a.N} independent assertions')
if __name__=='__main__':run()
