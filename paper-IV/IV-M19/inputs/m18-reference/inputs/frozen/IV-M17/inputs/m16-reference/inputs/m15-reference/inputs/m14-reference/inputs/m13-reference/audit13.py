"""Independent exact raw-ledger verifier, no primary optimizer or geometry.
Cross-multiplied elimination in delivered payout coordinate, separate
sequential clipping and recursive mixed-open disjunction check.
"""
from pathlib import Path
from fractions import Fraction as Q
from functools import lru_cache
from collections import defaultdict
from itertools import product
from math import gcd,lcm
import csv,json,sys
H=Path(__file__).resolve().parent
M12=H/'inputs/m12-reference';M11=M12/'inputs/m11-reference';M10=M11/'inputs/m10-reference'
sys.path.insert(0,str(M12))
import audit12 as a # frozen independent raw and exact actual-witness checker
Z=Q(0);O=Q(1);B=Q(3,4);P=Q(6,5);T=Q(1,20);K=Q(1,5)
BOX=((Z,Z),(P,Z),(P,T),(Z,T));ZERO=(Z,Z,Z)
R=H/'m13-results';N=0;LEAVES=0
def eq(x,y,label):
    global N
    assert x==y,(label,x,y);N+=1
def check(x,label):eq(bool(x),True,label)
def read(p):return a.read(p)
def key(rs,fields):
    d={}
    for r in rs:
        k=tuple(r[f] for f in fields);check(k not in d,'unique row');d[k]=r
    return d
def mul(l,b):return tuple(b*x for x in l)
def sub(l,r):return tuple(x-y for x,y in zip(l,r))
def plus(l,r):return tuple(x+y for x,y in zip(l,r))
def val(l,p):return l[0]+l[1]*p[0]+l[2]*p[1]
def normal(l):
    den=lcm(*(Q(x).denominator for x in l))
    ints=tuple(int(x*den) for x in l);d=gcd(*ints)
    return tuple(x//d for x in ints) if d else ints
def simplify(ls):
    out=set()
    for l in ls:
        v=[val(l,p) for p in BOX]
        if max(v)<0:return None
        if min(v)<0:out.add(normal(l))
    return tuple(sorted(out))
def endpoint(l,q):return l[0],l[1]+q*l[2],l[3]
def devs(game,ab):
    return tuple(sorted(set([sub(game[ab][0],game[r,ab[1]][0]) for r in a.ROLES]+[sub(game[ab][1],game[ab[0],r][1]) for r in a.ROLES])))
def project(ls,h):
    """Use pairs of original inequalities with opposite y coefficients.
    Their positive weighted sum eliminates y without any division."""
    ls=(*ls,(Z,-h,O,Z),(Z,O,-O,Z))
    pos=[l for l in ls if l[2]>0];neg=[l for l in ls if l[2]<0]
    zero=[(l[0],l[1],l[3]) for l in ls if l[2]==0]
    for l,u in product(pos,neg):
        z=plus(mul(l,-u[2]),mul(u,l[2]));assert z[2]==0
        zero.append((z[0],z[1],z[3]))
    return zero
@lru_cache(maxsize=40000)
def geometry(ls,h):
    proj=simplify(project(ls,h))
    if proj is None or not a.intersect(BOX,proj):return None
    return proj,simplify(endpoint(l,h) for l in ls),simplify(endpoint(l,O) for l in ls)
def prepare(gs,h):
    by=[]
    for game in gs:
        pp=[]
        for ab,z in game.items():
            geom=geometry(devs(game,ab),h)
            if geom is not None:pp.append((ab,z,*geom))
        by.append(pp)
    return by
def conjunction(st,weak=(),strong=()):
    poly,old=st
    p=a.intersect(poly,tuple(weak)+tuple(strong))
    if not p:return None
    strict=tuple(sorted(set((*old,*strong))))
    # The average of ALL vertices satisfies all nonnegative halfplanes;
    # every strict constraint must be strictly positive at SOME vertex.
    if any(max(val(l,x) for x in p)<=0 for l in strict):return None
    return p,strict
def allowed(z,price,w,cap):return a.allowed(z,price,w,cap)
def fline(z,price):return (z[2][0]-price*z[4],z[2][1],z[2][2])
def no_feasible(pp,h,fee,ft,jt,cap,menu='continuous'):
    """Independent necessary relaxation. Endpoint profile OR clauses plus
    implications from projected existence over whole mandatory quality band.
    A nonempty relaxed set is NOT an admitted contract.
    """
    st=(BOX if menu=='continuous' else ((Z,Z),(P,Z)),())
    ep=[];imp=[]
    for game in pp:
        good=[z for z in game if allowed(z[1],fee,jt,cap)]
        if not good:return True
        for e,q in enumerate((h,O)):
            opts=[]
            for ab,z,proj,lq,l1 in good:
                ls=(lq,l1)[e]
                if ls is None:continue
                deficits=[ZERO,mul(a.at(z[0],q),-1),mul(a.at(z[1],q),-1)]
                f=fline(z,fee)
                lines=simplify([*ls,*[sub((K,Z,Z),d) for d in deficits],*[sub(f,plus((ft,Z,Z),mul(d,2))) for d in deficits]])
                if lines is not None and a.intersect(BOX,lines):opts.append(lines)
            if not opts:return True
            opts=tuple(sorted(set(opts)))
            if len(opts)==1:
                st=conjunction(st,opts[0])
                if st is None:return True
            else:ep.append(opts)
        for ab,z,proj,*_ in game:
            f=sub(fline(z,fee),(ft,Z,Z)) if allowed(z,fee,jt,cap) else None
            if f is None or min(val(f,p) for p in BOX)<0:imp.append((proj,f))
    ep=sorted(set(ep),key=lambda l:(len(l),l))
    imp=sorted(set(imp),key=lambda l:(l[1] is not None,len(l[0]),l[0],l[1] or ZERO))
    def legal_imp(i,st):
        while i<len(imp):
            proj,f=imp[i]
            # Split the implication into a globally sufficient firm branch
            # and the strict failed-firm branch; only the latter needs
            # exclusion of the projected pure relation.
            if f is not None:
                yes=conjunction(st,(f,))
                if yes is not None:
                    if yes==st:i+=1;continue
                    if legal_imp(i+1,yes):return True
                st=conjunction(st,strong=(mul(f,-1),))
                if st is None:return False
            if conjunction(st,proj) is None:i+=1;continue
            prefix=st
            for line in proj:
                outside=conjunction(prefix,strong=(mul(line,-1),))
                if outside is not None and legal_imp(i+1,outside):return True
                prefix=conjunction(prefix,(line,))
                if prefix is None:break
            return False
        return True
    def legal_ep(i,st):
        while i<len(ep):
            opts=[]
            for ls in ep[i]:
                z=conjunction(st,ls)
                if z is not None:
                    if z==st:opts=[st];break
                    opts.append(z)
            if not opts:return False
            if len(opts)==1:st=opts[0];i+=1;continue
            return any(legal_ep(i+1,z) for z in opts)
        return legal_imp(0,st)
    return not legal_ep(0,st)
def actual(gs,tech,cap,row,old=False):
    got=a.actual(gs,tech,cap,Q(row['pool']),Q(row['team_rate']),Q(row['q0']),Q(row['signing']))
    for k,v in got.items():
        name={'worker':'worker_margin','firm':'firm_margin','joint':'joint_margin'}.get(k,k) if old else k
        eq(Q(row[name]),v,'actual '+k)
    return got
def main():
    des=json.loads((H/'inputs/design.json').read_text())
    d8=json.loads((a.M08/'inputs/design.json').read_text());d9=json.loads((a.M09/'inputs/design.json').read_text())
    groups={g['name']:g for g in d8['groups']};techs={t['name']:t for t in d9['technologies']};data=a.load()
    cache={(gn,sch):a.games(data,groups[gn],sch) for gn,sch in product(d9['groups'],d9['schedules'])}
    @lru_cache(maxsize=1400)
    def pr(gn,sch,h):return prepare(cache[gn,sch],h)
    old10=read(M10/'m10-results/selection.csv');old11=read(M11/'m11-results/frontier.csv')
    old12=[r for r in read(M12/'m12-results/frontier.csv') if r['verdict']=='GAP_CERTIFIED']
    eq(len(old10),60,'M10 witness roster');eq(len(old11),410,'M11 witness roster');eq(len(old12),26,'M12 witness roster')
    for r in old10+old11:
        gn,tn=r['group'],r['technology'];actual(cache[gn,r['schedule']],techs[tn],Q(groups[gn]['false_cap']),r,True)
    for r in old12:
        gn,tn='H3_all_cost_uncertain','convex';actual(cache[gn,r['schedule']],techs[tn],Q(groups[gn]['false_cap']),r)
    print('PASS 496 frozen M10/M11/M12 actual witness records revalidated',flush=True)
    prior={(r['group'],r['technology']):r for r in old11 if r['screen']=='cooperative' and r['direction']=='welfare_floor' and r['level']=='99/100'}
    result=key(read(R/'frontier.csv'),['group','technology','objective','level'])
    expected={}
    for gn,tn in product(d9['groups'],techs):
        expected[gn,tn,'firm','benchmark']=Z;expected[gn,tn,'joint','benchmark']=Z
        for obj,other,ratios in [('joint','firm',des['retention_firm']),('firm','joint',des['retention_welfare'])]:
            ub=Q(result[gn,tn,other,'benchmark']['upper'])
            for ratio in map(Q,ratios):expected[gn,tn,obj,str(ratio)]=ratio*ub
        expected[gn,tn,'firm','old99']=Q(prior[gn,tn]['floor']);expected[gn,tn,'joint','zero_benchmark']=Z
    eq(set(result),set(expected),'complete frontier and counterfactual roster')
    covers=defaultdict(list)
    for r in read(R/'quality-cover.csv'):covers[r['group'],r['technology'],r['objective'],r['level'],r['schedule']].append(r)
    leaves=0;wide=0
    for kk,r in result.items():
        gn,tn,obj,l=kk;w=expected[kk];tech=techs[tn];cap=Q(groups[gn]['false_cap'])
        eq(Q(r['floor']),w,'absolute floor provenance')
        menu='zero' if l=='zero_benchmark' else 'continuous';eq(r['menu'],menu,'exact rate menu')
        status=r['verdict'];ub=Q(r['upper']);lb=Q(r['lower']) if r['lower'] else None
        check(status in ('GAP_CERTIFIED','BOUNDED_GAP','EXCLUDED','NO_WITNESS_BOUND'),'known verdict')
        if lb is not None:
            v=actual(cache[gn,r['schedule']],tech,cap,r)
            check(v['all_cooperate'] and v[obj]==lb and v['firm' if obj=='joint' else 'joint']>=w,'actual cooperative witness and correct floor')
            check(menu=='continuous' or Q(r['team_rate'])==0,'zero menu witness')
            eq(Q(r['gap']),ub-lb,'exact gap');check(ub>=lb,'nonnegative gap')
            eq(status,'GAP_CERTIFIED' if ub-lb<=Q(des['absolute_gap']) else 'BOUNDED_GAP','truthful qualification')
        else:
            check(not r['schedule'] and not r['gap'],'no invented witness')
            eq(status,'EXCLUDED' if ub==0 else 'NO_WITNESS_BOUND','truthful no-witness verdict')
        thresholds=[];nc=nwide=0
        for sch in d9['schedules']:
            gs=cache[gn,sch];by=key(covers.pop((*kk,sch)),['path'])
            qmax=a.cap_quality(gs,tech,w if obj=='firm' else Z,cap)
            if qmax is None:
                eq(set(by),{('',)},'empty-cap schedule root')
                z=by[('',)];eq(z['kind'],'NO_WELFARE_CAP','physical exclusion')
                check(all(not z[k] for k in ('q_lo','q_hi','threshold')),'no spurious leaf fields')
                eq(Q(z['floor']),w,'leaf floor');eq(z['menu'],menu,'leaf menu')
                nc+=1;continue
            todo=[('',B,qmax)]
            while todo:
                path,lo,hi=todo.pop();z=by.pop((path,),None)
                if z is None:
                    check(any(k[0].startswith(path+'0') for k in by) and any(k[0].startswith(path+'1') for k in by),'both closed quality halves covered')
                    mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)])
                    continue
                eq(Q(z['floor']),w,'leaf floor');eq(z['menu'],menu,'leaf rate menu')
                eq(Q(z['q_lo']),lo,'exact quality left');eq(Q(z['q_hi']),hi,'exact quality right')
                check(z['kind'] in ('BOUND','WIDE_BOUND'),'leaf proof kind');nwide+=z['kind']=='WIDE_BOUND'
                target=Q(z['threshold']);check(Z<=target<=ub,'leaf upper dominated by decision upper')
                ft,jt=(target,w) if obj=='firm' else (w,target)
                check(no_feasible(pr(gn,sch,hi),hi,a.fee(tech,lo),ft,jt,cap,menu),'independent necessary-set emptiness')
                thresholds.append(target);nc+=1
            check(not by,'no orphaned cover leaves')
        eq(nc,int(r['leaves']),'cover count');eq(nwide,int(r['wide_leaves']),'wide bound count');eq(ub,max([lb if lb is not None else Z,*thresholds]),'global upper aggregation')
        leaves+=nc;wide+=nwide
        print('PASS',*kk,status,nc,flush=True)
    check(not covers,'no extra cover records')
    print(f'PASS {len(result)} focused decisions, {leaves} exact covers, {wide} wide bounds; {N+a.N} independent assertions; {a.CLIPS} independent clipping steps')
if __name__=='__main__':main()
