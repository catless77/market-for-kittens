"""Independent raw-ledger verifier, no primary optimizer or experiment imports.
Frozen bounds are used only from exact identified M13/M14 benchmark rows.
New conditional quality covers are independently replayed using audit14.
"""
from pathlib import Path
from fractions import Fraction as Q
import sys,json,csv
from collections import defaultdict
from functools import lru_cache
from itertools import product
H=Path(__file__).resolve().parent
REF=H/'inputs/m14-reference'
saved=sys.path[:];sys.path.insert(0,str(REF));import audit14 as u;sys.path[:]=saved
a=u.a
Z,O,B,P,T,K=u.Z,u.O,u.B,u.P,u.T,u.K
R=H/'m15-results';CFG=json.loads((H/'inputs/design.json').read_text())
N=0
def eq(x,y,label):
    global N
    assert x==y,(label,x,y);N+=1
def check(x,label):eq(bool(x),True,label)
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def index(rows,keys):
    out={}
    for r in rows:
        k=tuple(r[z] for z in keys);check(k not in out,'unique row');out[k]=r
    return out
def pieces(name,d):
    if name=='off':return (('off',Z,Z,(Z,Z),(Z,Z)),)
    if d==Z:return (('middle',Z,T,(Z,O),(Z,O)),)
    return u.pieces(d)
def prior(gn,tn,obj,mode,d,p13,p14):
    if mode=='off':return p13[gn,tn,obj,'zero_benchmark' if obj=='joint' else 'benchmark'],'M13'
    if mode=='exact':return p13[gn,tn,obj,'benchmark'],'M13'
    return p14[gn,tn,obj,str(d)],'M14'
def main():
    des8=json.loads((a.M08/'inputs/design.json').read_text());des9=json.loads((a.M09/'inputs/design.json').read_text())
    groups={g['name']:g for g in des8['groups']};techs={t['name']:t for t in des9['technologies']};data=a.load()
    cache={(g,s):a.games(data,groups[g],s) for g,s in product(des9['groups'],des9['schedules'])}
    @lru_cache(maxsize=1800)
    def pr(g,s,h,pc):return u.prepare(cache[g,s],h,pc)
    p13=index(read(REF/'inputs/m13-reference/m13-results/frontier.csv'),['group','technology','objective','level'])
    p14=index([r for r in read(REF/'m14-results/frontier.csv') if r['level']=='benchmark'],['group','technology','objective','radius'])
    names=['group','technology','objective','tier','price']
    rows=index(read(R/'tier-frontier.csv'),names)
    tiers={t['name']:t for t in CFG['tiers']};prices=[str(Q(p)) for p in CFG['prices']]
    expected=set(product(des9['groups'],techs,('firm','joint'),tiers,prices))
    eq(set(rows),expected,'complete tier-price roster')
    cover=defaultdict(list)
    for r in read(R/'conditional-cover.csv'):cover[tuple(r[k] for k in names)].append(r)
    leaves=0;conditional=0
    # Duplicate lower contracts may appear at several prices. Cache raw
    # evaluations; phase-specific net participation is still checked each time.
    @lru_cache(maxsize=4000)
    def witness(g,t,s,p,nom,q,d,k):
        return u.actual(cache[g,s],techs[t],Q(groups[g]['false_cap']),p,nom,q,d,k)
    for kk,r in rows.items():
        g,t,obj,mode,ps=kk;price=Q(ps);d=Q(tiers[mode]['radius']);w=Q(tiers[mode]['weight']);c=price*w
        eq(Q(r['radius']),d,'radius provenance');eq(Q(r['weight']),w,'weight provenance');eq(Q(r['cost']),c,'resource cost provenance')
        src,source=prior(g,t,obj,mode,d,p13,p14)
        eq(r['source'],source,'frozen source');eq(r['source_level'],src['level'],'frozen source decision');eq(Q(r['source_upper']),Q(src['upper']),'frozen gross bound')
        eq(src['verdict'],'GAP_CERTIFIED','frozen certificate disposition')
        # M13 may name its source floor differently, but every reused source
        # is the corresponding unconstrained benchmark (or fixed zero menu).
        eq(Q(src['floor']),Z,'unconstrained source floor')
        upper=Q(src['upper']);p,nom,q,k=[Q(r[z]) for z in ('pool','team_rate','q0','signing')]
        if mode=='off':eq(nom,Z,'hard off nominal');eq(d,Z,'hard off error')
        st,got=witness(g,t,r['schedule'],p,nom,q,d,k)
        eq(st,'PASS','cooperative witness')
        for field in ('rate_lo','rate_hi','firm','joint','worker','false_victims','all_cooperate'):
            eq(Q(r[field]),got[field],'actual raw '+field)
        check(got['firm']>=c and got['joint']>=c,'participation AFTER resource overhead')
        L=got[obj];eq(Q(r['gross_lower']),L,'gross lower objective')
        eq(Q(r['net_lower']),L-c,'net lower single charge')
        U=Q(r['gross_upper'])
        eq(Q(r['net_upper']),U-c,'net upper single charge');eq(Q(r['gap']),U-L,'exact gap');check(L<=U<=upper,'valid gap order')
        eq(r['verdict'],'GAP_CERTIFIED' if U-L<=Q(CFG['absolute_gap']) else 'BOUNDED_GAP','truthful qualification')
        if r['basis']=='FROZEN_UPPER':
            eq(U,upper,'inherited upper aggregation');eq(int(r['leaves']),0,'no new leaves')
            check(kk not in cover,'no unexpected cover');continue
        eq(r['basis'],'CONDITIONAL_COVER','known proof basis');conditional+=1
        rs=cover.pop(kk);eq(len(rs),int(r['leaves']),'cover count');leaves+=len(rs)
        per=defaultdict(list)
        for z in rs:per[z['schedule'],z['piece']].append(z)
        thresholds=[];tech=techs[t];cap=Q(groups[g]['false_cap'])
        for sch,pc in product(des9['schedules'],pieces(mode,d)):
            by=index(per.pop((sch,pc[0])),['path']);gs=cache[g,sch]
            qmax=a.cap_quality(gs,tech,c if obj=='firm' else Z,cap)
            if qmax is None:
                eq(set(by),{('',)},'empty welfare root')
                z=by[('',)];eq(z['kind'],'NO_WELFARE_CAP','physical exclusion')
                check(all(not z[k] for k in ('q_lo','q_hi','threshold')),'no spurious leaf values');continue
            todo=[('',B,qmax)]
            while todo:
                path,lo,hi=todo.pop();z=by.pop((path,),None)
                if z is None:
                    check(any(k[0].startswith(path+'0') for k in by) and any(k[0].startswith(path+'1') for k in by),'both closed quality halves')
                    mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)]);continue
                eq(Q(z['q_lo']),lo,'exact left endpoint');eq(Q(z['q_hi']),hi,'exact right endpoint')
                target=Q(z['threshold']);check(target>=c,'gross threshold covers participation')
                if z['kind']=='FROZEN':eq(target,upper,'valid inherited bound leaf')
                else:
                    eq(z['kind'],'BOUND','conditional leaf')
                    ft,jt=(target,c) if obj=='firm' else (c,target)
                    check(u.no_feasible(pr(g,sch,hi,pc),hi,pc,a.fee(tech,lo),ft,jt,cap),'raw necessary-set emptiness at cost floor')
                thresholds.append(target)
            check(not by,'no orphan leaves')
        check(not per,'no orphan schedules or pieces')
        eq(U,min(upper,max([L,*thresholds])),'aggregate conditional upper with inherited cap')
    check(not cover,'no orphan conditional covers')
    print(f'PASS {len(rows)} exact tier-price decisions; {conditional} conditional certificates; {leaves} exact covers; {N} independent assertions',flush=True)
if __name__=='__main__':main()
