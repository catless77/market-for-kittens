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
M13=H/'inputs/m13-reference'
_sys_path=sys.path[:]
sys.path.insert(0,str(M13))
import audit13 as u
sys.path[:]=_sys_path
a=u.a # frozen independent raw ledger and sequential convex clipper
Z=Q(0);O=Q(1);B=Q(3,4);P=Q(6,5);T=Q(1,20);K=Q(1,5)
BOX=((Z,Z),(P,Z),(P,T),(Z,T));ZERO=(Z,Z,Z)
R=H/'m14-results';N=0;LEAVES=0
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
def simplify(ls,box):
    out=set()
    for l in ls:
        v=[val(l,p) for p in box]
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
def pieces(d):
    assert Z<d<T/2
    return (('left',Z,d,(Z,Z),(d,O)),('middle',d,T-d,(-d,O),(d,O)),('right',T-d,T,(-d,O),(T,Z)))
def domain(pc):
    _,l,h,_,_=pc
    return ((Z,l),(P,l),(P,h),(Z,h))
def substitute(line,r):
    a0,b,c=line;return (a0+c*r[0],b,c*r[1])
def project_rate(ls,rl,rh):
    # Positive combinations of halfplanes, no division by signed numbers.
    ls=[(a,b,Z,c) for a,b,c in ls]+[(-rl[0],Z,-rl[1],O),(rh[0],Z,rh[1],-O)]
    pos=[l for l in ls if l[3]>0];neg=[l for l in ls if l[3]<0]
    out=[l[:3] for l in ls if l[3]==0]
    for l,r in product(pos,neg):
        z=plus(mul(l,-r[3]),mul(r,l[3]));assert z[3]==0;out.append(z[:3])
    return out
@lru_cache(maxsize=60000)
def geometry(ls,h,pc):
    box=domain(pc);_,_,_,rl,rh=pc
    proj=simplify(project_rate(project(ls,h),rl,rh),box)
    if proj is None or not a.intersect(box,proj):return None
    ep=tuple(simplify((substitute(endpoint(l,q),r) for l in ls),box) for q,r in ((h,rl),(h,rh),(O,rl),(O,rh)))
    return proj,ep
def prepare(gs,h,pc):
    by=[]
    for game in gs:
        pp=[]
        for ab,z in game.items():
            geom=geometry(devs(game,ab),h,pc)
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
def no_feasible(pp,h,pc,fee,ft,jt,cap):
    """Independent necessary relaxation. Endpoint profile OR clauses plus
    implications from projected existence over whole mandatory quality band.
    A nonempty relaxed set is NOT an admitted contract.
    """
    box=domain(pc);_,_,_,rl,rh=pc;st=(box,())
    ep=[];imp=[]
    for game in pp:
        good=[z for z in game if allowed(z[1],fee,jt,cap)]
        if not good:return True
        for e,(q,r) in enumerate(((h,rl),(h,rh),(O,rl),(O,rh))):
            opts=[]
            for ab,z,proj,ee in good:
                ls=ee[e]
                if ls is None:continue
                deficits=[ZERO,mul(substitute(a.at(z[0],q),r),-1),mul(substitute(a.at(z[1],q),r),-1)]
                f=substitute(fline(z,fee),r)
                lines=simplify([*ls,*[sub((K,Z,Z),d) for d in deficits],*[sub(f,plus((ft,Z,Z),mul(d,2))) for d in deficits]],box)
                if lines is not None and a.intersect(box,lines):opts.append(lines)
            if not opts:return True
            opts=tuple(sorted(set(opts)))
            if len(opts)==1:
                st=conjunction(st,opts[0])
                if st is None:return True
            else:ep.append(opts)
        for ab,z,proj,*_ in game:
            f=sub(substitute(fline(z,fee),rl),(ft,Z,Z)) if allowed(z,fee,jt,cap) else None
            if f is None or min(val(f,p) for p in box)<0:imp.append((proj,f))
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
def actual(gs,tech,cap,p,s,q,d,k):
    if not (Z<=p<=P and Z<=s<=T and B<=q<=O and Z<=d<T/2):return 'DOMAIN',None
    rl=max(Z,s-d);rh=min(T,s+d);rect=tuple(dict.fromkeys(((p*q,rl),(p,rl),(p,rh),(p*q,rh))))
    price=a.fee(tech,q);ww=[];ff=[];jj=[];err=[]
    for game in gs:
        cc=next(ab for ab,z in game.items() if z[7])
        z=game[cc]
        if not allowed(z,price,Z,cap):return 'COOP_STATIC',None
        def value(l,y,r):return l[0]+l[1]*p+l[2]*y+l[3]*r
        if any(value(l,y,r)<0 for l in devs(game,cc) for y,r in rect):return 'CC_NOT_UNIVERSAL',None
        for ab in game:
            if ab==cc:continue
            if a.intersect(rect,[(l[0]+l[1]*p,l[2],l[3]) for l in devs(game,ab)]):return 'OTHER_WEAK_PURE',None
        ww.extend(value(l,y,r) for l in z[:2] for y,r in rect)
        ff.extend(val(z[2],(p,r))-price*z[4] for r in (rl,rh))
        jj.append(z[3]-price*z[4]);err.append(z[8])
    if not Z<=k<=K or min(ww)+k<0 or min(ff)-2*k<0:return 'PARTICIPATION',None
    return 'PASS',dict(rate_lo=rl,rate_hi=rh,firm=min(ff)-2*k,joint=min(jj),worker=min(ww)+k,false_victims=max(err),all_cooperate=1)
def main():
    des=json.loads((H/'inputs/design.json').read_text())
    d8=json.loads((a.M08/'inputs/design.json').read_text());d9=json.loads((a.M09/'inputs/design.json').read_text())
    groups={g['name']:g for g in d8['groups']};techs={t['name']:t for t in d9['technologies']};data=a.load()
    cache={(gn,sch):a.games(data,groups[gn],sch) for gn,sch in product(d9['groups'],d9['schedules'])}
    @lru_cache(maxsize=1800)
    def pr(gn,sch,h,pc):return prepare(cache[gn,sch],h,pc)
    fields=['group','technology','objective','level'];rf=fields+['radius']
    prior=key(read(M13/'m13-results/frontier.csv'),fields)
    survival=key(read(R/'survival.csv'),rf)
    eq(len(prior),165,'frozen M13 decisions')
    for kk,r in prior.items():
        gn,tn,_,_=kk;tech=techs[tn];cap=Q(groups[gn]['false_cap'])
        if not r['lower']:continue
        for d in [Z,*map(Q,des['radii'])]:
            p,s,q,k=(Q(r[n]) for n in ('pool','team_rate','q0','signing'))
            v=survival.pop((*kk,str(d)))
            status,w=actual(cache[gn,r['schedule']],tech,cap,p,s,q,d,k)
            eq(v['status'],status,'frozen witness survival status')
            eq(Q(v['rate_lo']),max(Z,s-d),'clipped delivered low');eq(Q(v['rate_hi']),min(T,s+d),'clipped delivered high')
            if not d:
                eq(status,'PASS','zero radius reduction')
                for m in ('firm','joint','worker','false_victims','all_cooperate'):eq(w[m],Q(r[m]),'pointwise exact margin')
            for m in ('firm','joint','worker'):eq(v[m],str(w[m]) if w else '','survival margin')
    check(not survival,'exact survival roster')
    print('PASS frozen M13 zero-radius witnesses and all fixed-contract stress tests',flush=True)
    result=key(read(R/'frontier.csv'),rf);expected={}
    for gn,tn,delta in product(d9['groups'],techs,map(Q,des['radii'])):
        dd=str(delta)
        expected[gn,tn,'firm','benchmark',dd]=Z;expected[gn,tn,'joint','benchmark',dd]=Z
        expected[gn,tn,'firm','pointwise99',dd]=Q(prior[gn,tn,'firm',des['matched_pointwise_welfare']]['floor'])
        if delta==Q(des['main_radius']):
            for obj,other,ratios in [('joint','firm',des['retention_firm']),('firm','joint',des['retention_welfare'])]:
                for ratio in map(Q,ratios):expected[gn,tn,obj,str(ratio),dd]=ratio*Q(result[gn,tn,other,'benchmark',dd]['upper'])
    eq(set(result),set(expected),'complete frontier roster')
    covers=defaultdict(list)
    for r in read(R/'quality-cover.csv'):covers[tuple(r[k] for k in rf)+ (r['schedule'],r['piece'])].append(r)
    leaves=wide=0
    for kk,r in result.items():
        gn,tn,obj,l,dd=kk;delta=Q(dd);w=expected[kk];tech=techs[tn];cap=Q(groups[gn]['false_cap'])
        eq(Q(r['floor']),w,'absolute floor provenance')
        status=r['verdict'];ub=Q(r['upper']);lb=Q(r['lower']) if r['lower'] else None
        if lb is not None:
            v,got=actual(cache[gn,r['schedule']],tech,cap,*(Q(r[n]) for n in ('pool','team_rate','q0')),delta,Q(r['signing']))
            eq(v,'PASS','actual rectangle witness')
            for n,z in got.items():eq(Q(r[n]),z,'exact witness '+n)
            check(got[obj]==lb and got['firm' if obj=='joint' else 'joint']>=w,'objective and floor')
            eq(Q(r['gap']),ub-lb,'exact gap');check(ub>=lb,'nonnegative gap')
            eq(status,'GAP_CERTIFIED' if ub-lb<=Q(des['absolute_gap']) else 'BOUNDED_GAP','truthful qualification')
        else:
            check(not r['schedule'] and not r['gap'],'no invented witness')
            eq(status,'EXCLUDED' if ub==0 else 'NO_WITNESS_BOUND','truthful no-witness verdict')
        thresholds=[];nc=nwide=0
        for sch,pc in product(d9['schedules'],pieces(delta)):
            gs=cache[gn,sch];by=key(covers.pop((*kk,sch,pc[0])),['path'])
            qmax=a.cap_quality(gs,tech,w if obj=='firm' else Z,cap)
            if qmax is None:
                eq(set(by),{('',)},'empty-cap schedule root')
                z=by[('',)];eq(z['kind'],'NO_WELFARE_CAP','physical exclusion')
                check(all(not z[k] for k in ('q_lo','q_hi','threshold')),'no spurious leaf fields')
                eq(Q(z['floor']),w,'leaf floor');nc+=1;continue
            todo=[('',B,qmax)]
            while todo:
                path,lo,hi=todo.pop();z=by.pop((path,),None)
                if z is None:
                    check(any(k[0].startswith(path+'0') for k in by) and any(k[0].startswith(path+'1') for k in by),'both closed quality halves covered')
                    mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)]);continue
                eq(Q(z['floor']),w,'leaf floor')
                eq(Q(z['q_lo']),lo,'exact quality left');eq(Q(z['q_hi']),hi,'exact quality right')
                check(z['kind'] in ('BOUND','WIDE_BOUND'),'leaf proof kind');nwide+=z['kind']=='WIDE_BOUND'
                target=Q(z['threshold']);check(Z<=target<=ub,'leaf upper dominated by decision upper')
                ft,jt=(target,w) if obj=='firm' else (w,target)
                check(no_feasible(pr(gn,sch,hi,pc),hi,pc,a.fee(tech,lo),ft,jt,cap),'independent necessary-set emptiness')
                thresholds.append(target);nc+=1
            check(not by,'no orphaned cover leaves')
        eq(nc,int(r['leaves']),'cover count');eq(nwide,int(r['wide_leaves']),'wide bound count');eq(ub,max([lb if lb is not None else Z,*thresholds]),'global upper aggregation')
        leaves+=nc;wide+=nwide
        print('PASS',*kk,status,nc,flush=True)
    check(not covers,'no extra cover records')
    cf=defaultdict(list)
    for r in read(R/'simultaneous99.csv'):cf[r['group'],r['technology'],r['schedule'],r['piece']].append(r)
    delta=Q(des['main_radius']);closed=0;cleaves=0
    for gn,tn in product(d9['groups'],techs):
        tech=techs[tn];cap=Q(groups[gn]['false_cap']);dd=str(delta)
        ft=Q(99,100)*Q(result[gn,tn,'firm','benchmark',dd]['lower'])
        jt=Q(99,100)*Q(result[gn,tn,'joint','benchmark',dd]['lower']);unresolved=0
        for sch,pc in product(d9['schedules'],pieces(delta)):
            by=key(cf.pop((gn,tn,sch,pc[0])),['path'])
            gs=cache[gn,sch];qh=a.cap_quality(gs,tech,jt,cap)
            for r in by.values():
                eq(Q(r['radius']),delta,'conflict radius')
                eq(Q(r['firm_threshold']),ft,'conflict firm benchmark lower')
                eq(Q(r['joint_threshold']),jt,'conflict welfare benchmark lower')
            if qh is None:
                eq(set(by),{('',)},'empty welfare conflict root')
                eq(by[('',)]['kind'],'NO_WELFARE_CAP','conflict cap')
                check(not by[('',)]['q_lo'] and not by[('',)]['q_hi'],'empty conflict bounds')
                cleaves+=1;continue
            todo=[('',B,qh)]
            while todo:
                path,lo,hi=todo.pop();r=by.pop((path,),None)
                if r is None:
                    check(any(k[0].startswith(path+'0') for k in by) and any(k[0].startswith(path+'1') for k in by),'both conflict cover halves')
                    mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)]);continue
                eq(Q(r['q_lo']),lo,'conflict left');eq(Q(r['q_hi']),hi,'conflict right')
                if r['kind']=='EXCLUDED':check(no_feasible(pr(gn,sch,hi,pc),hi,pc,a.fee(tech,lo),ft,jt,cap),'conflict certified')
                else:eq(r['kind'],'UNRESOLVED','no unproved conflict exclusion');unresolved+=1
                cleaves+=1
            check(not by,'no orphan conflict cover leaves')
        closed+=unresolved==0
    check(not cf,'no extra conflict rows')
    print(f'PASS simultaneous-99%: {closed}/15 certified exclusions, {cleaves} cover leaves',flush=True)
    print(f'PASS {len(result)} focused decisions, {leaves} exact covers, {wide} wide bounds; {N+a.N} independent assertions')
if __name__=='__main__':main()
