"""Independent raw-ledger verification of source references, signed-transfer
witnesses, analytic bill-only caps, and continuous weak feasibility covers.
No import from primary solver or experiment."""
from pathlib import Path
from fractions import Fraction as Q
import csv,sys,json
from functools import lru_cache
from collections import defaultdict
from itertools import product
H=Path(__file__).resolve().parent
M15=H/'inputs/m15-reference';M14=M15/'inputs/m14-reference'
saved=sys.path[:];sys.path.insert(0,str(M14));import audit14 as u;sys.path[:]=saved
a=u.a
Z,O,B,P,T,K=u.Z,u.O,u.B,u.P,u.T,u.K
R=H/'m16-results'
CFG=json.loads((H/'inputs/design.json').read_text());old=json.loads((M15/'inputs/design.json').read_text())
N=0
def eq(x,y,label):
    global N
    assert x==y,(label,x,y);N+=1
def check(x,label):eq(bool(x),True,label)
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def index(rows,keys):
    d={}
    for r in rows:
        k=tuple(r[z] for z in keys);check(k not in d,'unique row');d[k]=r
    return d
def pieces(name,d):
    if name=='off':return (('off',Z,Z,(Z,Z),(Z,Z)),)
    if d==Z:return (('middle',Z,T,(Z,O),(Z,O)),)
    return u.pieces(d)
def raw_actual(gs,tech,cap,p,s,q,d,h,low,wa,wb,c):
    check(Z<=p<=P and Z<=s<=T and B<=q<=O and Z<=d<T/2,'witness physical domain')
    rl=max(Z,s-d);rh=min(T,s+d);rect=tuple(dict.fromkeys(((p*q,rl),(p,rl),(p,rh),(p*q,rh))))
    price=a.fee(tech,q);ww=[[],[]];ff=[];jj=[];err=[]
    for game in gs:
        cc=next(ab for ab,z in game.items() if z[7])
        z=game[cc]
        check(a.allowed(z,price,Z,cap),'cooperative safety')
        def value(l,y,r):return l[0]+l[1]*p+l[2]*y+l[3]*r
        check(all(value(l,y,r)>=0 for l in u.devs(game,cc) for y,r in rect),'CC universal')
        for ab in game:
            if ab==cc:continue
            check(not a.intersect(rect,[(l[0]+l[1]*p,l[2],l[3]) for l in u.devs(game,ab)]),'no weak alternative profile including ties')
        for i in range(2):ww[i].extend(value(z[i],y,r) for y,r in rect)
        ff.extend(u.val(z[2],(p,r))-price*z[4] for r in (rl,rh))
        jj.append(z[3]-price*z[4]);err.append(z[8])
    prefa=min(ff);pj=min(jj);x,y=map(min,ww)
    F=prefa-c-2*h;J=pj-c;A=x+h;D=y+h
    check(low<=h<=K and A>=wa and D>=wb and F>=Z and J>=Z,'signed transfer and net participation')
    # Conservation of the constant transfer holds before scenario minima.
    check(F+A+D<=J,'robust minimum aggregate guarantee necessary')
    return dict(rate_lo=rl,rate_hi=rh,transfer=h,pre_firm=prefa,pre_joint=pj,pre_worker_a=x,pre_worker_b=y,firm=F,joint=J,worker_a=A,worker_b=D,false_victims=max(err))
def no_feasible(pp,h,pc,fee,ft,jt,cap,c,low,wa,wb):
    """Independent necessary set with raw actor order. Each mandatory corner
    uses its own lower bound on signed h. For optional profiles only,
    optimistic firm value uses r_low and h_low. No common-transfer assumption
    in the relaxed optional disjunction."""
    box=u.domain(pc);_,_,_,rl,rh=pc;st=(box,());ep=[];imp=[];mandatory=[];all_deficits={(low,Z,Z)}
    w=(wa,wb)
    for game in pp:
        good=[z for z in game if a.allowed(z[1],fee,jt+c,cap)]
        if not good:return True
        for e,(q,r) in enumerate(((h,rl),(h,rh),(O,rl),(O,rh))):
            opts=[];candidates=[]
            for ab,z,proj,ee in good:
                ls=ee[e]
                if ls is None:continue
                deficits=[(low,Z,Z)]
                for i in (0,1):
                    v=u.substitute(a.at(z[i],q),r)
                    deficits.append(u.sub((w[i],Z,Z),v))
                f=u.substitute(u.fline(z,fee),r)
                lines=u.simplify([*ls,*[u.sub((K,Z,Z),d) for d in deficits],*[u.sub(f,u.plus((ft+c,Z,Z),u.mul(d,2))) for d in deficits]],box)
                if lines is not None and a.intersect(box,lines):opts.append(lines);candidates.append((f,deficits))
            if not opts:return True
            if len(candidates)==1:
                mf,md=candidates[0];mandatory.append(mf);all_deficits.update(md)
            opts=tuple(sorted(set(opts)))
            if len(opts)==1:
                st=u.conjunction(st,opts[0])
                if st is None:return True
            else:ep.append(opts)
        for ab,z,proj,*_ in game:
            f=u.sub(u.substitute(u.fline(z,fee),rl),(ft+c+2*low,Z,Z)) if a.allowed(z,fee,jt+c,cap) else None
            if f is None or min(u.val(f,p) for p in box)<0:imp.append((proj,f))
    if mandatory:
        st=u.conjunction(st,[*[u.sub((K,Z,Z),q) for q in all_deficits],*[u.sub(f,u.plus((ft+c,Z,Z),u.mul(q,2))) for f in mandatory for q in all_deficits]])
        if st is None:return True
    ep=sorted(set(ep),key=lambda l:(len(l),l))
    imp=sorted(set(imp),key=lambda l:(l[1] is not None,len(l[0]),l[0],l[1] or u.ZERO))
    def legal_imp(i,st):
        while i<len(imp):
            proj,f=imp[i]
            if f is not None:
                yes=u.conjunction(st,(f,))
                if yes is not None:
                    if yes==st:i+=1;continue
                    if legal_imp(i+1,yes):return True
                st=u.conjunction(st,strong=(u.mul(f,-1),))
                if st is None:return False
            if u.conjunction(st,proj) is None:i+=1;continue
            prefix=st
            for line in proj:
                outside=u.conjunction(prefix,strong=(u.mul(line,-1),))
                if outside is not None and legal_imp(i+1,outside):return True
                prefix=u.conjunction(prefix,(line,))
                if prefix is None:break
            return False
        return True
    def legal_ep(i,st):
        while i<len(ep):
            opts=[]
            for ls in ep[i]:
                z=u.conjunction(st,ls)
                if z is not None:
                    if z==st:opts=[st];break
                    opts.append(z)
            if not opts:return False
            if len(opts)==1:st=opts[0];i+=1;continue
            return any(legal_ep(i+1,z) for z in opts)
        return legal_imp(0,st)
    return not legal_ep(0,st)
def main():
    des8=json.loads((a.M08/'inputs/design.json').read_text());des9=json.loads((a.M09/'inputs/design.json').read_text())
    groups={g['name']:g for g in des8['groups']};techs={t['name']:t for t in des9['technologies']};data=a.load()
    cache={(g,s):a.games(data,groups[g],s) for g,s in product(des9['groups'],des9['schedules'])}
    @lru_cache(maxsize=3200)
    def pr(g,s,h,pc):return u.prepare(cache[g,s],h,pc)
    tiers={r['name']:r for r in old['tiers']};names=list(tiers)
    def cost(n,p,tau):return tau if n=='off' else p*Q(tiers[n]['weight'])
    def radius(n):return Q(tiers[n]['radius'])
    oldrows=index(read(M15/'m15-results/tier-frontier.csv'),['group','technology','objective','tier','price'])
    @lru_cache(maxsize=5000)
    def exact(g,t,n,sch,p,s,q,h,c,low=Z,wa=Z,wb=Z):
        if n=='off':eq(s,Z,'hard switch is zero')
        return raw_actual(cache[g,sch],techs[t],Q(groups[g]['false_cap']),p,s,q,radius(n),h,low,wa,wb,c)
    refkeys=['group','technology','price','switch_cost']
    refs=index(read(R/'reference.csv'),refkeys)
    expect=set(product(des9['groups'],techs,[str(Q(p)) for p in old['prices']],[str(Q(t)) for t in CFG['switch_costs']]))
    eq(set(refs),expect,'full sensitivity roster')
    decisions=index(read(R/'alignment.csv'),refkeys+['tier','transfer_mode','worker_floor'])
    expected_decs=set()
    proof=defaultdict(list)
    for r in read(R/'quality-cover.csv'):proof[tuple(r[k] for k in refkeys+['tier','transfer_mode','worker_floor'])].append(r)
    accepted=excluded=open_count=leaves=0
    for kk,r in refs.items():
        g,t,ps,ts=kk;p=Q(ps);tau=Q(ts)
        lowers={};uppers={};witness={}
        for obj in ('firm','joint'):
            for n in names:
                src=oldrows[g,t,obj,n,ps];c=cost(n,p,tau)
                eq(src['verdict'],'GAP_CERTIFIED','frozen source certificate')
                vals=tuple(Q(src[k]) for k in ('pool','team_rate','q0','signing'))
                v=exact(g,t,n,src['schedule'],*vals,c)
                eq(v[obj],Q(src['gross_lower'])-c,'reference exact sensitivity margin')
                eq(v['firm'],Q(src['firm'])-c,'reference actual firm')
                eq(v['joint'],Q(src['joint'])-c,'reference actual joint')
                eq(min(v['worker_a'],v['worker_b']),Q(src['worker']),'reference original worker guarantee')
                lowers[obj,n]=v[obj];uppers[obj,n]=Q(src['gross_upper'])-c;witness[obj,n]=v
            L=max(lowers[obj,n] for n in names);U=max(uppers[obj,n] for n in names)
            eq(Q(r[obj+'_lower']),L,'reference lower envelope');eq(Q(r[obj+'_upper']),U,'reference upper envelope')
            best=next(n for n in names if lowers[obj,n]==L)
            eq(r[obj+'_witness_tier'],best,'deterministic reference witness')
            can=[n for n in names if uppers[obj,n]>=L]
            eq(r[obj+'_possible_tiers'],'|'.join(can),'no false tier exclusion')
            eq(r[obj+'_unique_tier'],can[0] if len(can)==1 else '','reference unique tier')
        anchor=witness['firm',r['firm_witness_tier']]
        eq(Q(r['worker_a_ref']),anchor['worker_a'],'incumbent actor A guarantee')
        eq(Q(r['worker_b_ref']),anchor['worker_b'],'incumbent actor B guarantee')
        if ps not in CFG['alignment_prices'] or ts not in CFG['alignment_switch_costs']:continue
        for n,mode,wfloor in product(r['joint_possible_tiers'].split('|'),CFG['transfer_modes'],CFG['worker_floors']):
            dk=(*kk,n,mode,wfloor);expected_decs.add(dk)
            z=decisions[dk];c=cost(n,p,tau);d=radius(n)
            low=max(-K,-c/2) if mode=='bill_only' else -K
            wa,wb=(Z,Z) if wfloor=='reservation' else (anchor['worker_a'],anchor['worker_b'])
            eps=Q(CFG['strict_employer_improvement']);alpha=Q(CFG['welfare_retention'])
            fw=Q(r['firm_lower'])+eps;fs=Q(r['firm_upper'])+eps
            jw=max(alpha*Q(r['joint_lower']),fw+wa+wb);js=max(alpha*Q(r['joint_upper']),fs+wa+wb)
            upper=Q(oldrows[g,t,'firm',n,ps]['source_upper'])
            for field,value in [('cost',c),('radius',d),('transfer_lower',low),('worker_a_floor',wa),('worker_b_floor',wb),('firm_weak',fw),('firm_strong',fs),('joint_weak',jw),('joint_strong',js),('source_upper',upper)]:
                eq(Q(z[field]),value,'provenance '+field)
            if z['verdict']=='ACCEPTED':
                check(z['basis'] in ('REOPTIMIZED_TRANSFER','COOPERATIVE_CELL'),'accepted witness basis')
                vals=tuple(Q(z[k]) for k in ('pool','team_rate','q0','transfer'))
                v=exact(g,t,n,z['schedule'],*vals,c,low,wa,wb)
                for k,value in v.items():eq(Q(z[k]),value,'strong witness '+k)
                check(v['firm']>=fs and v['joint']>=js,'strong robust acceptance')
                eq(v['transfer'],max(low,wa-v['pre_worker_a'],wb-v['pre_worker_b']),'least feasible common signed transfer')
                eq(int(z['leaves']),0,'no accepted cover');eq(int(z['open_leaves']),0,'no accepted open leaf')
                check(dk not in proof,'no spurious accepted cover');accepted+=1;continue
            check(z['verdict'] in ('EXCLUDED','UNRESOLVED'),'known outcome')
            check(not z['schedule'] and not z['transfer'],'no invented witness')
            if z['basis']=='GROSS_CAP':
                eq(mode,'bill_only','gross cap only bill sharing')
                check(upper<fw,'unconditional gross employer cap strictly below required net')
                eq(z['verdict'],'EXCLUDED','analytic exclusion');eq(int(z['leaves']),0,'no analytic cover')
                eq(int(z['open_leaves']),0,'no analytic open leaf');check(dk not in proof,'no analytic cover rows');excluded+=1;continue
            eq(z['basis'],'WEAK_COVER','known quality proof')
            rs=proof.pop(dk);eq(len(rs),int(z['leaves']),'cover count');leaves+=len(rs)
            per=defaultdict(list)
            for leaf in rs:per[leaf['schedule'],leaf['piece']].append(leaf)
            opened=0;tech=techs[t];cap=Q(groups[g]['false_cap'])
            for sch,pc in product(des9['schedules'],pieces(n,d)):
                by=index(per.pop((sch,pc[0])),['path']);gs=cache[g,sch]
                qh=a.cap_quality(gs,tech,jw+c,cap)
                if qh is None:
                    eq(set(by),{('',)},'empty welfare root')
                    v=by[('',)];eq(v['kind'],'NO_WELFARE_CAP','physical exclusion')
                    check(not v['q_lo'] and not v['q_hi'],'empty root endpoints');continue
                todo=[('',B,qh)]
                while todo:
                    path,lo,hi=todo.pop();v=by.pop((path,),None)
                    if v is None:
                        check(any(k[0].startswith(path+'0') for k in by) and any(k[0].startswith(path+'1') for k in by),'both closed quality halves')
                        mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)]);continue
                    eq(Q(v['q_lo']),lo,'exact left endpoint');eq(Q(v['q_hi']),hi,'exact right endpoint')
                    is_empty=no_feasible(pr(g,sch,hi,pc),hi,pc,a.fee(tech,lo),fw,jw,cap,c,low,wa,wb)
                    if v['kind']=='EXCLUDED':check(is_empty,'independent weak feasibility exclusion')
                    else:
                        eq(v['kind'],'OPEN','explicit unresolved leaf');check(not is_empty,'optimistic set survives');opened+=1
                check(not by,'no orphan leaves')
            check(not per,'no orphan schedule pieces')
            eq(int(z['open_leaves']),opened,'open leaf count')
            eq(z['verdict'],'UNRESOLVED' if opened else 'EXCLUDED','truthful weak cover verdict')
            if opened:open_count+=1
            else:excluded+=1
    eq(set(decisions),expected_decs,'exact acceptance roster');check(not proof,'no leftover cover rows')
    print(f'PASS {len(refs)} sensitivity references; {len(decisions)} alignment decisions ({accepted} accepted, {excluded} excluded, {open_count} unresolved); {leaves} exact covers; {N} independent assertions',flush=True)
if __name__=='__main__':main()
