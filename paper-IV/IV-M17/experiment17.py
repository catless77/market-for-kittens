"""Cost-grid policy decision with finite-bank lower and full-domain upper
certificates. Proof attempts are emitted only when a prior exact witness or
monotone exclusion does not already settle the point."""
from model17 import *
import sys,csv
sys.path.insert(0,str(REF));import experiment16 as p;sys.path.pop(0)
R=H/'m17-results'
DKEYS=(*KEYS,'verification_cost')
AKEYS=(*DKEYS,'tier')
AFIELDS=(*AKEYS,'basis','verdict','cost','radius','transfer_lower','worker_a_floor','worker_b_floor','firm_weak','joint_weak','firm_strong','joint_strong','leaves','open_leaves','source_upper',*p.FIELDS)
CFIELDS=(*AKEYS,'schedule','piece','path','q_lo','q_hi','kind')
DFIELDS=(*DKEYS,'gate','legacy_lower','legacy_upper','worker_a_floor','worker_b_floor','verdict','basis','origin_cost','tier','firm_net','joint_net')
def read(path):return p.m.read(path)
def write(dest,name,rows,fields):
    with (dest/name).open('w',newline='') as f:
        out=csv.DictWriter(f,fieldnames=fields,lineterminator='\n');out.writeheader();out.writerows(rows)
def key(r,ks=KEYS):return tuple(r[k] for k in ks)
def source_bank(g,t,ps,ts,w,ref):
    a,b=floors(ref,w);p0,tau=Q(ps),Q(ts)
    by={}
    for n in p.NAMES:
        c=p.cost(n,p0,tau)
        for row in (p.P[g,t,'firm',n,p0],p.P[g,t,'joint',n,p0],*p.seedrows(g,t,n)):
            x=p.exact(g,t,n,row,c,-p.K,a,b)
            if x:
                z=surplus_before(x,ref,w)
                if n not in by or z>by[n][0]:by[n]=(z,x)
    for row in AL:
        if key(row)!= (g,t,ps,ts,w) or row['transfer_mode']!='surplus' or row['verdict']!='ACCEPTED':continue
        n=row['tier'];x=p.exact(g,t,n,row,p.cost(n,p0,tau),-p.K,a,b)
        assert x is not None
        z=surplus_before(x,ref,w)
        if n not in by or z>by[n][0]:by[n]=(z,x)
    return by
AL=read(REF/'m16-results/alignment.csv')
REFS={tuple(r[k] for k in KEYS[:4]):r for r in read(REF/'m16-results/reference.csv')}
def make_row(k,n,v,ref,x=None,proof=None):
    g,t,ps,ts,w=k;fw,jw,fs,js,a,b=thresholds(ref,w,v)
    r=dict(zip(AKEYS,(*k,v,n)))
    c=p.cost(n,Q(ps),Q(ts));d=p.radius(n)
    if x is not None:
        assert Q(x['firm'])>=fs and Q(x['joint'])>=js
        r.update(basis='BANK',verdict='ACCEPTED',cost=c,radius=d,transfer_lower=-p.K,worker_a_floor=a,worker_b_floor=b,firm_weak=fw,joint_weak=jw,firm_strong=fs,joint_strong=js,leaves=0,open_leaves=0,source_upper=Q(p.P[g,t,'firm',n,Q(ps)]['source_upper']),**x)
    else:
        z=proof
        for f in AFIELDS[len(AKEYS):]:r[f]=z[f]
        assert tuple(Q(r[f]) for f in ('firm_weak','joint_weak','firm_strong','joint_strong'))==(fw,jw,fs,js)
    return r
def case(dest,caseid):
    dest.mkdir(parents=True,exist_ok=True)
    rr=[];attempts=[];covers=[]
    g,t=caseid.split(':')
    for ps in CFG['prices']:
      for ts in CFG['switch_costs']:
        ref=REFS[g,t,ps,ts]
        for w in CFG['worker_floors']:
          k=(g,t,ps,ts,w);a,b=floors(ref,w)
          bank=source_bank(*k,ref);excluded_at=None
          for vs in CFG['verification_costs']:
            v=Q(vs);z=dict(zip(DKEYS,(*k,v)))
            z.update(gate=ALPHA*Q(ref['joint_upper']),legacy_lower=Q(ref['firm_lower']),legacy_upper=Q(ref['firm_upper']),worker_a_floor=a,worker_b_floor=b,origin_cost=v,tier='',firm_net='',joint_net='')
            if excluded_at is not None:
                z.update(verdict='NO_ADOPT',basis='MONOTONE_EXCLUSION',origin_cost=excluded_at)
            else:
                best=max(bank,key=lambda n:bank[n][0]) if bank else None
                if best is not None and bank[best][0]>=v:
                    x=bank[best][1];r=make_row(k,best,v,ref,x=x);attempts.append(r)
                    F,J=net(x,v);z.update(verdict='ADOPT',basis='STRONG_WITNESS',tier=best,firm_net=F,joint_net=J)
                else:
                    order=sorted(p.NAMES,key=lambda n:(n not in ref['joint_possible_tiers'].split('|'),-bank[n][0] if n in bank else Q(999),p.NAMES.index(n)))
                    verdicts={}
                    for n in order:
                        ans,leaves=p.check_case(g,t,Q(ps),Q(ts),n,'surplus',w,adapter(ref,w,v))
                        r=make_row(k,n,v,ref,proof=ans);attempts.append(r);verdicts[n]=r['verdict']
                        for q in leaves:covers.append(dict(zip(CFIELDS,(*k,v,n,*[q[f] for f in ('schedule','piece','path','q_lo','q_hi','kind')]))))
                        if r['verdict']=='ACCEPTED':
                            x={f:r[f] for f in p.FIELDS};bank[n]=(surplus_before(x,ref,w),x)
                            F,J=net(x,v);z.update(tier=n,firm_net=F,joint_net=J);break
                    kind=classify(verdicts,p.NAMES)
                    z.update(verdict=kind,basis={'ADOPT':'STRONG_WITNESS','NO_ADOPT':'ALL_TIER_COVER','UNRESOLVED':'OPEN_TIER_COVER'}[kind])
                    if kind=='NO_ADOPT':excluded_at=v
            rr.append(z)
            print(*k,v,z['verdict'],z['basis'],z['tier'],flush=True)
    write(dest,'policy.csv',rr,DFIELDS);write(dest,'attempts.csv',attempts,AFIELDS);write(dest,'covers.csv',covers,CFIELDS)
if __name__=='__main__':case(Path(sys.argv[1]),sys.argv[2])
