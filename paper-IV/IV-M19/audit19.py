"""Independent primary-geometry replay of certificates generated with the
frozen raw-ledger auditor; complete closed path coverage and exact thresholds.
Neither open cells nor pair-only counts are certificates."""
from geometry19 import *
from collections import Counter
import hashlib
sys.path.insert(0,str(M14))
import model14 as primary
sys.path.pop(0)
PG=primary.setup();PT=primary.techs()
def require(predicate,label):
    if not predicate:raise AssertionError(label)
def rig_index(rows,keys):
    out={}
    for r in rows:
        k=tuple(r[i] for i in keys);require(k not in out,'duplicate row '+str(k));out[k]=r
    return out
SKEY=('group','technology','radius')
PKEY=('group','technology','price','switch_cost','verification_cost','tier')
@lru_cache(maxsize=6000)
def primary_prep(g,sch,h,pc):
    return primary.prepare(PG[g,sch],h,pc)
def primary_sim(g,s,t,lo,hi,pc,f,j):
    return primary.solve(primary_prep(g,s,hi,pc),hi,pc,primary.n.fee(PT[t],lo),f,j,cap(g)) is None
def primary_physical(g,s,t,lo,hi,pc,j):
    """Separate coefficient order, corner substitution and primary clipper.
    Use the same necessary finite disjunction, but no raw-audit functions."""
    shape=primary.domain(pc);_,_,_,rl,rh=pc;need=[];fee=primary.n.fee(PT[t],lo)
    for game in PG[g,s]:
        good=[k for k,z in game.items() if primary.eligible(z,fee,j,cap(g))]
        if not good:return True
        for q,r in product((hi,O),(rl,rh)):
            alternatives=[]
            for ab in good:
                lines=tuple(primary.subst(primary.x.at(l,q),r) for l in primary.x.deviations(game,ab))
                if primary.g.intersect(shape,lines):alternatives.append(lines)
            if not alternatives:return True
            if len(alternatives)==1:
                shape=primary.g.intersect(shape,alternatives[0])
                if not shape:return True
            else:need.append(tuple(alternatives))
    def visit(i,shape):
        if i==len(need):return True
        for lines in need[i]:
            z=primary.g.intersect(shape,lines)
            if z and visit(i+1,z):return True
        return False
    return not visit(0,shape)
def expected_sim():
    p13=index(read(M13/'m13-results/frontier.csv'),('group','technology','objective','level'))
    p14=index(read(M14/'m14-results/frontier.csv'),('group','technology','objective','level','radius'))
    out={}
    for g,t,d in product(GROUPS,TECH,RADII):
        ws=[p13[g,t,o,'benchmark'] if d==Z else p14[g,t,o,'benchmark',str(d)] for o in ('firm','joint')]
        f,j=[Q(99,100)*Q(r['lower']) for r in ws]
        out[g,t,str(d)]=dict(tier='exact' if d==Z else 'coarse',d=d,fee=Z,f=f,j=j,source='M13' if d==Z else 'M14')
    return out
def expected_phys():
    out={}
    for g,t,ps,ts in product(GROUPS,TECH,CFG['prices'],CFG['switch_costs']):
        k=(g,t,ps,ts);vv=[Q(c) for c in CFG['verification_costs'] if POL[(*k,'reservation',c)]['verdict']=='NO_ADOPT']
        if not vv:continue
        vs=min(vv);G=v.A*Q(REFS[k]['joint_upper'])
        for n in TIERS:
            c=Q(ts) if n=='off' else Q(ps)*Q(TIERS[n]['weight'])
            out[(*k,str(vs),n)]=dict(tier=n,d=Q(TIERS[n]['radius']),fee=c,gate=G,j=G+vs+c)
    return out
def check_cover(decisions,leaves,mode,math=True):
    ks=SKEY if mode=='sim' else PKEY;expected=expected_sim() if mode=='sim' else expected_phys()
    ds=rig_index(decisions,ks)
    require(set(ds)==set(expected),'complete '+mode+' decision roster')
    blocks=defaultdict(list)
    for r in leaves:
        k=tuple(r[z] for z in ks)
        require(k in expected,'orphan decision leaf')
        blocks[k].append(r)
    for k,r in ds.items():
        g,t=k[:2];e=expected[k];d=e['d'];j=e['j'];n=e['tier']
        def row_ok(z):
            if mode=='sim':
                require(z['source']==e['source'] and Q(z['firm_threshold'])==e['f'] and Q(z['joint_threshold'])==j and Q(z['radius'])==d,'sim threshold provenance')
            else:
                require(Q(z['tier_cost'])==e['fee'] and Q(z['gate'])==e['gate'] and Q(z['welfare_threshold'])==j and Q(z['radius'])==d,'physical threshold provenance')
        row_ok(r)
        require(r['verdict']=='EXCLUDED' and r['open_leaves']=='0','non-exclusion/open decision')
        ll=blocks.pop(k,[])
        require(len(ll)==int(r['leaves']),'cover count')
        parts=defaultdict(list)
        for z in ll:
            row_ok(z);parts[z['schedule'],z['piece']].append(z)
        expectparts={(s,pc[0]) for s,pc in product(SCH,pcs(n,d))}
        require(set(parts)==expectparts,'complete schedule/rate-piece roster')
        for s,pc in product(SCH,pcs(n,d)):
            by=rig_index(parts.pop((s,pc[0])),('path',));root=primary.qcap(PG[g,s],PT[t],j,cap(g))
            require(root==bounds(g,s,t,j),'independent quality cap')
            if root is None:
                require(set(by)=={('',)},'empty cap root roster')
                z=by[('',)];require(z['kind']=='NO_WELFARE_CAP' and z['q_lo']==z['q_hi']=='','empty root evidence')
                continue
            todo=[('',B,root)]
            while todo:
                path,lo,hi=todo.pop();z=by.pop((path,),None)
                if z is None:
                    require(any(key[0].startswith(path+'0') for key in by) and any(key[0].startswith(path+'1') for key in by),'both closed children')
                    mid=(lo+hi)/2;todo.extend([(path+'0',lo,mid),(path+'1',mid,hi)]);continue
                require(z['kind']=='EXCLUDED','no open or unknown leaves')
                require(Q(z['q_lo'])==lo and Q(z['q_hi'])==hi,'exact closed endpoints')
                if math:
                    empty=primary_sim(g,s,t,lo,hi,pc,e['f'],j) if mode=='sim' else primary_physical(g,s,t,lo,hi,pc,j)
                    require(empty,'independent '+mode+' exclusion does not close: '+str(k))
            require(not by,'no orphan leaves')
        require(not parts,'no orphan roots')
    require(not blocks,'no orphan blocks')
    return len(ds),len(leaves)
def mechanisms(rows,physical,adopt,eligible,inc):
    ds=rig_index(rows,v.DK);ad=rig_index(adopt,v.DK);el=rig_index(eligible,v.DK);ic=rig_index(inc,v.DK)
    phy=rig_index(physical,PKEY);ep=expected_phys()
    require(set(phy)==set(ep),'complete physical roster')
    require(set(ds)==set(POL),'decision roster')
    for k,r in ds.items():
        g,t,ps,ts,w,vs=k;old=POL[k]
        require(r['original_verdict']==old['verdict'] and r['gate']==old['gate'] and r['legacy_lower']==old['legacy_lower'] and r['legacy_upper']==old['legacy_upper'],'frozen policy identity')
        c=r['mechanism'];G=Q(r['gate']);L,U=map(Q,(r['legacy_lower'],r['legacy_upper']));cost=Q(vs)
        if c=='ADOPT':
            z=ad.pop(k);require(old['verdict']=='ADOPT','adoption original verdict')
            h=Q(z['transfer']);F,J=map(Q,(z['firm_net'],z['joint_net']))
            require(F>=U+v.EPS and J>=G and h<0 and -2*h>=cost+v.EPS,'worker funding necessary')
            require(z['firm_net']==old['firm_net'] and z['joint_net']==old['joint_net'],'exact original witness values')
            require(z['worker_a']==old['worker_a_floor'] and z['worker_b']==old['worker_b_floor'],'both selected floors bind')
            require(Q(z['firm_without_transfer'])<=U and Q(z['firm_slack'])==F-U-v.EPS>Q('0.0000056'),'zero transfer cap and perturbation')
            if w=='incumbent':
                t0=ic.pop(k);require(all(Q(t0['new_min_'+a])>=Q(t0['old_min_'+a]) for a in ('a','b')),'absolute minimum level')
        elif c=='ELIGIBLE_INFERIOR':
            z=el.pop(k)
            require(old['verdict']=='NO_ADOPT' and w=='incumbent','eligible inferior roster')
            require(Z<=Q(z['firm_net'])<L and Q(z['joint_net'])>=G,'eligible but inferior witness')
            require(all(Q(z['worker_'+a])>=Q(z['worker_'+a+'_floor']) for a in ('a','b')),'eligible actor floors')
            require(POL[(*k[:4],'reservation',vs)]['verdict']=='ADOPT','reservation witness')
        elif c=='WELFARE_INFEASIBLE':
            require(old['verdict']=='NO_ADOPT' and POL[(*k[:4],'reservation',vs)]['verdict']=='NO_ADOPT','impossible welfare original exclusion')
            origin=r['proof_origin_cost'];require(Q(origin)<=cost,'monotone origin direction')
            require(all((*k[:4],origin,n) in phy and phy[(*k[:4],origin,n)]['verdict']=='EXCLUDED' and phy[(*k[:4],origin,n)]['open_leaves']=='0' for n in TIERS),'all-tier physical exclusion')
        else:raise AssertionError('unrecognized mechanism')
    require(not ad and not el and not ic,'unmatched diagnostics')
    require(Counter(z['mechanism'] for z in rows)=={'ADOPT':594,'ELIGIBLE_INFERIOR':6,'WELFARE_INFEASIBLE':660},'split counts')
def main(dest):
    # Archive identity, including corrections and source ancestors; future
    # manifest checking also ensures no dependency changed.
    for d,mode in [('simultaneous99','sim'),('physical','phys')]:
        dec=read(dest/(d+'.csv'));leaves=read(dest/(d+'-cover.csv'))
        print('PASS',mode,*check_cover(dec,leaves,mode,True),'complete cases/closed leaves; independent primary replay',flush=True)
    mechanisms(read(dest/'exclusion-mechanisms.csv'),read(dest/'physical.csv'),read(dest/'adoption-diagnostics.csv'),read(dest/'eligible-inferior.csv'),read(dest/'incumbent-utility.csv'))
    print('PASS independent all-tier/monotone mechanism correspondence; strict funding necessity and six eligible witnesses')
if __name__=='__main__':main(Path(sys.argv[1]) if len(sys.argv)>1 else H/'m19-results')
