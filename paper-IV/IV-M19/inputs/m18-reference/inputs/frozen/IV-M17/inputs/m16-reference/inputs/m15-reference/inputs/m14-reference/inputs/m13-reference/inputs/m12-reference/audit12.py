"""Independent raw-ledger and exact certificate verifier.
No model/optimizer imports. Sequential oriented clipping and independent
quality-interval witness proof; exact closed disjunctions preserve ties.
"""
from pathlib import Path
from fractions import Fraction as Q
from collections import defaultdict
from itertools import product
import csv,json
H=Path(__file__).resolve().parent
M11=H/'inputs/m11-reference';M10=M11/'inputs/m10-reference'
M09=M10/'inputs/m09-reference';M08=M09/'inputs/m08-reference'
M07=M08/'inputs/m07-reference'
R=H/'m12-results'
Z=Q(0);O=Q(1);B=Q(3,4);P=Q(6,5);T=Q(1,20);K=Q(1,5)
ROLES=('neutral','improve','cooperate','harm')
N=0;CLIPS=0
def eq(a,b,label):
    global N
    assert a==b,(label,a,b);N+=1
def check(b,label):eq(bool(b),True,label)
def read(p):
    with open(p,newline='') as f:return list(csv.DictReader(f))
def keyed(rows,fields):
    d={}
    for r in rows:
        k=tuple(r[z] for z in fields);check(k not in d,'unique key');d[k]=r
    return d
def aff(l,x):return l[0]+l[1]*x[0]+l[2]*x[1]
def sub(a,b):return tuple(x-y for x,y in zip(a,b))
def scale(a,s):return tuple(x*s for x in a)
def clip(poly,line):
    global CLIPS
    CLIPS+=1
    if not poly:return ()
    vals=[aff(line,p) for p in poly]
    if min(vals)>=0:return poly
    if max(vals)<0:return ()
    pts=[]
    for i,x in enumerate(poly):
        y=poly[(i+1)%len(poly)];u=vals[i];v=vals[(i+1)%len(poly)]
        if u>=0:pts.append(x)
        if u*v<0:pts.append(tuple((v*a-u*b)/(v-u) for a,b in zip(x,y)))
    return tuple(dict.fromkeys(pts))
def intersect(poly,lines):
    active=[]
    for l in set(lines):
        vals=[aff(l,p) for p in poly]
        if max(vals)<0:return ()
        if min(vals)<0:active.append((min(vals),l))
    for _,l in sorted(active):
        poly=clip(poly,l)
        if not poly:break
    return poly
def fee(tech,q):
    a,b=map(Q,tech['slopes_in_x']);f=4*q-3
    return a*min(f,Q(1,2))+b*max(Z,f-Q(1,2))
def inv(tech,maxfee):
    a,b=map(Q,tech['slopes_in_x'])
    if maxfee<0:return None
    if maxfee<=a/2:return B+maxfee/(4*a)
    return min(O,Q(7,8)+(maxfee-a/2)/(4*b))
def load():
    data=defaultdict(dict)
    for r in read(M07/'m07-results/profile-moments.csv'):
        k=r['schedule'],(r['world'],int(r['H']),r['institution']);ab=r['A_rule'],r['B_rule']
        check(ab not in data[k],'unique physical moment')
        d={k:Q(r[k]) for k in ('worker_A_before_bonus','worker_B_before_bonus','firm_before_bonus','joint_nominal','worker_reservation','firm_reservation','team_output','monitor_review_cost','raw_A','raw_B','credit_A','credit_B','eligible_discounted_slots','expected_false_victims')}
        d.update(prod=int(r['productive']),harm=int(r['harm']),coop=int(r['mutual_cooperation']))
        eq(d['worker_A_before_bonus']+d['worker_B_before_bonus']+d['firm_before_bonus'],d['joint_nominal'],'nominal ledger')
        eq(d['raw_A']+d['raw_B'],d['eligible_discounted_slots'],'raw transfer')
        eq(d['credit_A']+d['credit_B'],d['eligible_discounted_slots'],'credited transfer')
        check(d['eligible_discounted_slots']>0 and d['team_output']>=0,'nonnegative fee and team incidence')
        data[k][ab]=d
    eq(sum(map(len,data.values())),640,'raw inventory')
    return data
def games(data,group,sch):
    cs=group['contexts']
    if isinstance(cs,str):
        cs=[ct for s,ct in data if s=='reviewed' and (ct[1]==3 if cs=='H3_all' else ct[1]==5 and ct[2]=='private_free')]
    out=[]
    for ct,c0 in product(map(tuple,cs),group['cost_scale']):
        c=Q(c0);game={}
        for ab,r in data[sch,ct].items():
            uf=r['worker_reservation'];ff=r['firm_reservation'];tm=r['team_output'];d=r['eligible_discounted_slots']
            cost=(c-1)*r['monitor_review_cost']
            aw=(r['worker_A_before_bonus']-uf,r['raw_A'],r['credit_A']-r['raw_A'],tm/2)
            bw=(r['worker_B_before_bonus']-uf,r['raw_B'],r['credit_B']-r['raw_B'],tm/2)
            f=(r['firm_before_bonus']-ff-cost,-d,-tm)
            j=r['joint_nominal']-cost-2*uf-ff
            eq(aw[0]+bw[0]+f[0],j,'surplus ledger')
            eq(aw[3]+bw[3]+f[2],Z,'team transfer cancellation')
            game[ab]=(aw,bw,f,j,d,r['prod'],r['harm'],r['coop'],r['expected_false_victims'])
        out.append(game)
    return out
def at(w,q):return (w[0],w[1]+q*w[2],w[3])
def deviations(g,ab,q):
    a,b,*_=g[ab]
    return [sub(at(a,q),at(g[r,ab[1]][0],q)) for r in ROLES]+[sub(at(b,q),at(g[ab[0],r][1],q)) for r in ROLES]
def allowed(z,price,w,cap):return bool(z[5] and not z[6] and z[8]<=cap and z[3]-price*z[4]>=w)
def cap_quality(gs,tech,w,cap):
    mc=[]
    for g in gs:
        qs=[inv(tech,z[3]/z[4]-w/z[4]) for z in g.values() if z[5] and not z[6] and z[8]<=cap]
        qs=[q for q in qs if q is not None]
        if not qs:return None
        mc.append(max(qs))
    return min(mc)
def no_feasible(gs,tech,w,cap,lo,hi,rate,target):
    # All actual q0 within [lo,hi] deliver hi and 1; each game must have at
    # least one weak pure profile at each. Use the undercharged fee at lo.
    # A single welfare-eligible profile is mandatory; its deficits matter
    # simultaneously across all forced scenarios and both quality endpoints.
    rl,rh=rate
    poly=tuple(dict.fromkeys(((Z,rl),(P,rl),(P,rh),(Z,rh))))
    price=fee(tech,lo);endpoints=sorted({hi,O})
    forced=[];optional=[];constraints=[];deficits={(Z,Z,Z)}
    for g in gs:
        possible=[ab for ab,z in g.items() if allowed(z,price,w,cap)]
        if not possible:return True
        if len(possible)==1:
            ab=possible[0];z=g[ab]
            forced.append(sub(z[2],(price*z[4],Z,Z)))
            for q in endpoints:
                constraints.extend(deviations(g,ab,q))
                deficits.update(scale(at(a,q),-1) for a in z[:2])
        else:
            for q in endpoints:optional.append((g,possible,q))
    # No lower-bound signing term may exceed K, and each required firm
    # must cover the SAME signing transfer at least twice.
    constraints.extend(sub((K,Z,Z),l) for l in deficits)
    constraints.extend(sub(sub(f,scale(l,2)),(target,Z,Z)) for f in forced for l in deficits)
    base=intersect(poly,constraints)
    if not base:return True
    # Independent recursive exploration: no omission of disjunctive choices.
    # We keep only necessary own/mandatory signing requirements, not
    # cross-optional ones, so this is deliberately optimistic.
    def rec(i,poly):
        if i==len(optional):return True
        g,possible,q=optional[i]
        for ab in possible:
            z=g[ab];f=sub(z[2],(price*z[4],Z,Z));ds={scale(at(a,q),-1) for a in z[:2]}
            lines=deviations(g,ab,q)
            lines.extend(sub((K,Z,Z),l) for l in ds)
            lines.extend(sub(sub(f,scale(l,2)),(target,Z,Z)) for l in deficits|ds)
            p=intersect(poly,lines)
            if p and rec(i+1,p):return True
        return False
    return not rec(0,base)
def interval(g,ab,p,t,q0):
    lo,hi=q0,O
    for actor,alts in [(0,[(r,ab[1]) for r in ROLES]),(1,[(ab[0],r) for r in ROLES])]:
        for other in alts:
            d=sub(g[ab][actor],g[other][actor]);a=d[0]+p*d[1]+t*d[3];b=p*d[2]
            if not b:
                if a<0:return None
            elif b>0:lo=max(lo,-a/b)
            else:hi=min(hi,-a/b)
            if lo>hi:return None
    return lo,hi
def actual(gs,tech,cap,p,t,q,k):
    check(Z<=p<=P and Z<=t<=T and B<=q<=O and Z<=k<=K,'actual domain')
    price=fee(tech,q);ww=[];ff=[];jj=[];err=[];coop=[]
    for g in gs:
        ivs=[]
        for ab,z in g.items():
            iv=interval(g,ab,p,t,q)
            if iv is None:continue
            ivs.append(iv)
            check(z[5] and not z[6] and z[8]<=cap,'all weak pure responses safe')
            ww.extend(aff(at(a,q1),(p,t))+k for a in z[:2] for q1 in iv)
            ff.append(aff(z[2],(p,t))-price*z[4]-2*k)
            jj.append(z[3]-price*z[4]);err.append(z[8]);coop.append(z[7])
        # Exact closed interval union: includes singletons, no uncovered q.
        end=q
        for l,h in sorted(ivs):
            check(l<=end,'no quality gap');end=max(end,h)
        eq(end,O,'complete response quality support')
        check(bool(ivs),'nonempty response support')
    check(min(ww)>=0 and min(ff)>=0,'all individual and firm participation')
    return dict(worker=min(ww),firm=min(ff),joint=min(jj),false_victims=max(err),all_cooperate=int(all(coop)))
def rates(menu):
    if menu=='continuous':return Z,T
    if '..' in menu:return tuple(map(Q,menu.split('..')))
    r=Q(menu);return r,r
def main():
    des=json.loads((H/'inputs/design.json').read_text())
    d8=json.loads((M08/'inputs/design.json').read_text())
    d9=json.loads((M09/'inputs/design.json').read_text())
    groups={g['name']:g for g in d8['groups']};techs={t['name']:t for t in d9['technologies']}
    d=load();cache={(gn,sch):games(d,groups[gn],sch) for gn,sch in product(d9['groups'],d9['schedules'])}
    gn,tn=des['group'],des['technology'];cap=Q(groups[gn]['false_cap']);tech=techs[tn]
    # All installed predecessor selected contracts are checked on raw ledgers
    # in the continuously lifted exact payoff model, not just focus witnesses.
    oldall=read(M11/'m11-results/frontier.csv')
    benchmarks=read(M10/'m10-results/selection.csv')
    eq(len(oldall),410,'M11 witness count');eq(len(benchmarks),60,'M10 witness count')
    for r in oldall+benchmarks:
        gname,tname,sch=r['group'],r['technology'],r['schedule']
        got=actual(cache[gname,sch],techs[tname],Q(groups[gname]['false_cap']),Q(r['pool']),Q(r['team_rate']),Q(r['q0']),Q(r['signing']))
        for a,b in [('worker','worker_margin'),('firm','firm_margin'),('joint','joint_margin'),('false_victims','false_victims'),('all_cooperate','all_cooperate')]:
            eq(got[a],Q(r[b]),'frozen witness exact '+a)
    print('PASS 470 frozen M10/M11 witness records independently revalidated',flush=True)
    old={r['level']:r for r in oldall if r['group']==gn and r['technology']==tn and r['screen']=='cooperative' and r['direction']=='welfare_floor'}
    upper=Q(old['anchor']['common_upper'])
    expected={(l,'continuous'):Q(old[l]['floor']) for l in des['welfare_ratios']+['anchor']}
    expected.update({(str(Q(i,10000)),'continuous'):Q(i,10000)*upper for i in range(9941,9950)})
    expected['M10_WELFARE_UPPER_EXCLUSION','continuous']=upper
    expected.update({(l,str(Q(t))):Q(old[l]['floor']) for l,t in product(['199/200','999/1000'],des['intermediate_rates'])})
    expected['W995_LOW_RATE_EXCLUSION','0..1/500']=Q(old['199/200']['floor'])
    expected['W999_LOW_RATE_EXCLUSION','0..21/500']=Q(old['999/1000']['floor'])
    expected.update({(str(Q(i,10000)),'0'):Q(i,10000)*upper for i in [9948,9949]})
    result=keyed(read(R/'frontier.csv'),['level','menu']);eq(set(result),set(expected),'complete experiment roster')
    proofs=defaultdict(list)
    for z in read(R/'quality-cover.csv'):proofs[z['level'],z['menu'],z['schedule']].append(z)
    total=0
    for key,r in result.items():
        w=expected[key];eq(Q(r['welfare_floor']),w,'fixed absolute M10 floor');rt=rates(r['menu'])
        check(Z<=rt[0]<=rt[1]<=T,'menu range')
        verdict=r['verdict'];check(verdict in ('EXCLUDED','GAP_CERTIFIED'),'qualified only; no residual allowed')
        lb=Q(r['lower']) if r['lower'] else None;ub=Q(r['upper']) if r['upper'] else None
        if verdict=='GAP_CERTIFIED':
            check(lb is not None and ub is not None,'claimed objective bracket')
            got=actual(cache[gn,r['schedule']],tech,cap,Q(r['pool']),Q(r['team_rate']),Q(r['q0']),Q(r['signing']))
            check(rt[0]<=Q(r['team_rate'])<=rt[1],'actual menu')
            for f,z in got.items():eq(Q(r[f]),z,'exact new witness '+f)
            eq(lb,got['firm'],'actual optimized objective');check(got['joint']>=w and got['all_cooperate']==1,'higher welfare plus cooperation')
            eq(Q(r['gap']),ub-lb,'exact gap');check(Z<=ub-lb<=Q(des['absolute_firm_gap']),'continuous optimum gap')
        else:
            check(all(not r[k] for k in ('lower','upper','gap','pool','team_rate','q0','firm','joint')),'no invented excluded witness')
        leaves=0;thresholds=[]
        for sch in d9['schedules']:
            gs=cache[gn,sch];by=keyed(proofs.pop((*key,sch)),['path']);qmax=cap_quality(gs,tech,w,cap)
            if qmax is None:
                eq(set(by),{('',)},'excluded schedule only');z=by[('',)]
                eq(z['kind'],'NO_WELFARE_CAP','physical welfare cap exclusion')
                check(all(not z[k] for k in ('q_lo','q_hi','threshold')),'no fake interval')
                eq(Q(z['welfare_floor']),w,'leaf threshold provenance')
                leaves+=1;continue
            todo=[('',B,qmax)]
            while todo:
                path,lo,hi=todo.pop();z=by.pop((path,),None)
                if z is None:
                    check(any(k[0].startswith(path+'0') for k in by) and any(k[0].startswith(path+'1') for k in by),'both exact quality halves covered')
                    mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)])
                    continue
                eq(z['kind'],'EXCLUDED','no residual or false leaf');eq(Q(z['q_lo']),lo,'exact left endpoint');eq(Q(z['q_hi']),hi,'exact right endpoint');eq(Q(z['welfare_floor']),w,'leaf floor')
                target=Q(z['threshold'])
                if verdict=='EXCLUDED':eq(target,Z,'full exclusion not just higher objective')
                else:check(Z<=target<=ub,'leaf upper dominated by reported upper')
                check(no_feasible(gs,tech,w,cap,lo,hi,rt,target),'independent exact continuous relaxed exclusion')
                thresholds.append(target);leaves+=1
            check(not by,'no orphan leaves')
        eq(leaves,int(r['leaves']),'cover count');eq(int(r['residuals']),0,'no unexplained residual')
        if lb is not None:eq(ub,max([lb,*thresholds]),'global upper aggregation')
        total+=leaves
    check(not proofs,'no extra cover')
    cont=sorted([r for r in result.values() if r['menu']=='continuous' and r['verdict']=='GAP_CERTIFIED'],key=lambda r:Q(r['welfare_floor']))
    bands=read(R/'frontier-bands.csv');eq(len(bands),len(cont)-1,'complete continuous monotonic bands')
    for r,a,b in zip(bands,cont,cont[1:]):
        expected=dict(level_lo=a['level'],level_hi=b['level'],floor_lo=a['welfare_floor'],floor_hi=b['welfare_floor'],lower=b['lower'],upper=a['upper'],width=str(Q(a['upper'])-Q(b['lower'])))
        eq(r,expected,'monotone continuum band')
        check(Q(r['width'])>=0,'valid interval')
    bm=next(r for r in benchmarks if r['group']==gn and r['technology']==tn and r['screen']=='cooperative' and r['objective']=='firm')
    fl,fu=Q(bm['lower']),Q(bm['upper'])
    cmp=keyed(read(R/'comparison.csv'),['level'])
    eq(set(cmp),{(r['level'],) for r in cont if r['level'] in old},'complete matched predecessors')
    for r in cont:
        if r['level'] not in old:continue
        o=old[r['level']];ol,ou=Q(o['lower']),Q(o['upper']);nl,nu=Q(r['lower']),Q(r['upper'])
        z=cmp[r['level'],]
        eq(z,dict(level=r['level'],welfare_floor=r['welfare_floor'],old_lower=str(ol),old_upper=str(ou),new_lower=str(nl),new_upper=str(nu),old_firm_benchmark_lower=str(fl),old_firm_benchmark_upper=str(fu),old_share_lb=str(ol/fu),old_share_ub=str(ou/fl),new_share_lb=str(nl/fu),new_share_ub=str(nu/fl),gain_lb=str(max(Z,nl-ou)),gain_ub=str(nu-ol)),'matched benchmark with conservative ratios')
        check(nu>=ol,'nested institutional menus preserve old feasible objective')
    print(f'PASS {len(result)} focused decisions, {total} exact cover leaves, {N} independent assertions, {CLIPS} clipping steps',flush=True)
if __name__=='__main__':main()
