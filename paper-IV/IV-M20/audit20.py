"""Separate exact threshold checker. Does not import sensitivity20 or solve
geometry. Checks each verdict by direct inequalities against the frozen bank,
and independently checks continuous bounds and output rosters."""
from pathlib import Path
from fractions import Fraction as F
import csv, os, sys, json, itertools, collections
H=Path(__file__).resolve().parent
M=Path(os.environ.get('M19_REF',str(H.parent/'IV-M19'))).resolve()
P=M/'m19-results'
R=H/'results'
C=json.loads((H/'design.json').read_text())
FIELDS=('group','technology','price','switch_cost','worker_floor')
def rows(p):
    with open(p,newline='') as h:return list(csv.DictReader(h))
def k(r):return tuple(r[f] for f in FIELDS)
def require(z,why):
    if not z:raise ValueError(why)
def unique(rr,keys):
    out={}
    for x in rr:
        y=tuple(x[f] for f in keys);require(y not in out,('duplicate',y));out[y]=x
    return out
def load():
    bank=collections.defaultdict(list)
    old=unique(rows(P/'exclusion-mechanisms.csv'),FIELDS+('verification_cost',))
    ceilings=collections.defaultdict(list)
    for s in rows(H/'inputs/m19.1/m19.1-results/schedule-ceilings.csv'):
        if s['optimistic_joint_ceiling']:ceilings[tuple(s[f] for f in FIELDS[:-1])].append(F(s['optimistic_joint_ceiling']))
    origins=collections.defaultdict(set)
    for p in rows(P/'physical.csv'):
        require(p['verdict']=='EXCLUDED' and p['open_leaves']=='0','nonclosed inherited cover')
        origins[tuple(p[f] for f in FIELDS[:-1])].add(F(p['verification_cost']))
    require(len(origins)==90 and all(len(s)==1 for s in origins.values()),'physical origin roster')
    for typ,filename in [('strong','adoption-diagnostics.csv'),('eligible_inferior','eligible-inferior.csv')]:
        for idx,r in enumerate(rows(P/filename),1):
            v=F(r['verification_cost'])
            require(F(r['worker_a'])>=F(r['worker_a_floor']) and F(r['worker_b'])>=F(r['worker_b_floor']),'source individual guarantees')
            bank[k(r)].append((typ,idx,F(r['firm_net'])+v,F(r['joint_net'])+v,F(r['worker_a_floor']),F(r['worker_b_floor']),v))
    return bank,old,{k:max(s) for k,s in ceilings.items()},{k:next(iter(s)) for k,s in origins.items()}
def validation(bounds,decisions,summary,delivery,ds,margin):
    bank,old,B,origin=load()
    AA=F(C['baseline_welfare_fraction']); EE=F(C['baseline_epsilon'])
    al=list(map(F,C['welfare_fractions']));es=list(map(F,C['epsilons']));vs=list(map(F,C['verification_costs']))
    boundkey=FIELDS+('alpha','epsilon')
    adj=unique(bounds,boundkey);dec=unique(decisions,boundkey+('verification_cost',))
    require(len(bank)==180 and len(old)==1260,'frozen decision roster')
    require(set(adj)=={(*x,str(a),str(e)) for x,a,e in itertools.product(bank,al,es)},'bound roster')
    require(set(dec)=={(*x,str(a),str(e),str(v)) for x,a,e,v in itertools.product(bank,al,es,vs)},'decision roster')
    cn=collections.defaultdict(collections.Counter)
    count_base=collections.Counter()
    for kk,br in adj.items():
        key=kk[:5];x=key[:4];alpha,e=map(F,kk[-2:])
        pri=old[(*key,'0')];U=F(pri['legacy_upper']);L=F(pri['legacy_lower']);JU=F(pri['gate'])/AA;G=alpha*JU
        wa,wb=bank[key][0][4:6]
        require(all(z[4:6]==(wa,wb) for z in bank[key]),('floor consistency',key))
        require(all(F(br[f])==v for f,v in [('legacy_upper',U),('legacy_lower',L),('joint_upper',JU),('worker_a_floor',wa),('worker_b_floor',wb),('optimistic_joint_ceiling',B[x]),('legacy_envelope_gap',U-L)]),'bound ledger')
        plan=min(B[x]-G,B[x]-U-e-wa-wb);phy=origin[x]+AA*JU-G
        excl=[max(v,v+AA*JU-G) for v in vs if old[(*key,str(v))]['original_verdict']=='NO_ADOPT']
        upper=min([plan,phy]+excl);strict=upper==phy or upper in excl
        lo=F(br['certified_lower_cost']);weak=F(br['lower_comparator_witness_cost'])
        require(F(br['certified_upper_cost'])==upper and int(br['upper_strict'])==strict and F(br['planner_upper_cost'])==plan and F(br['physical_cover_upper_cost'])==phy,'upper bound check')
        require(br['legacy_exclusion_upper_cost']==(str(min(excl)) if excl else ''),'legacy cap')
        # Prove claimed endpoint attained by the named row and no bank member
        # can exceed it; endpoint may be negative (not actual feasible v>=0).
        chosen=[z for z in bank[key] if z[:2]==(br['best_witness_type'],int(br['best_witness_row']))]
        require(len(chosen)==1,'witness locator')
        z=chosen[0];require(F(br['best_witness_original_cost'])==z[6],'source cost')
        require(z[2]-lo>=U+e and z[3]-lo>=G and (z[2]-lo==U+e or z[3]-lo==G),'lower endpoint')
        require(all(z[2]-lo<=U+e or z[3]-lo<=G for z in bank[key]),'bank optimum')
        require(any(z[2]-weak>=L+e and z[3]-weak>=G for z in bank[key]) and all(z[2]-weak<=L+e or z[3]-weak<=G for z in bank[key]),'lower comparator')
        require(lo<upper if strict else lo<=upper,'interval coherence')
        for v in vs:
            r=dec[(*kk,str(v))]
            # Direct feasibility, not the derived continuous endpoint.
            a=any(z[2]-v>=U+e and z[3]-v>=G for z in bank[key])
            eligible=any(z[2]-v>=0 and z[3]-v>=G for z in bank[key])
            weakok=any(z[2]-v>=L+e and z[3]-v>=G for z in bank[key])
            ph=v>B[x]-G or v>=phy
            ed=any(v>=p for p in excl)
            status='CERTIFIED_ADOPT' if a else 'WELFARE_EXCLUDED' if ph else 'EMPLOYER_EXCLUDED' if ed else 'OPEN'
            impossible=v>plan or v>=phy or ed
            require(not (a and (ph or ed)) and not (eligible and ph),'noncontradiction')
            require(r['status']==status and int(r['strong_certificate_excluded'])==impossible and int(r['eligible_offer_witnessed'])==eligible and int(r['lower_comparator_witnessed'])==weakok,('decision mismatch',kk,v))
            if a:require(r['best_witness_type']==br['best_witness_type'] and r['best_witness_row']==br['best_witness_row'],'decision witness')
            c=cn[kk[-2:]];c[status]+=1;c['lower_comparator_witnessed']+=weakok;c['strong_certificate_excluded']+=impossible;c['employer_excluded_with_eligible_offer']+=int(status=='EMPLOYER_EXCLUDED' and eligible)
    sx=unique(summary,('alpha','epsilon'));require(set(sx)==set(cn),'summary roster')
    for key,c in cn.items():
        for f in ('CERTIFIED_ADOPT','WELFARE_EXCLUDED','EMPLOYER_EXCLUDED','OPEN','lower_comparator_witnessed','strong_certificate_excluded','employer_excluded_with_eligible_offer'):
            require(int(sx[key][f])==c[f],('summary mismatch',key,f))
    for r in margin:
        e=F(r['epsilon'])
        count=sum(F(z['firm_net'])>=F(z['legacy_upper'])+e for z in rows(P/'adoption-diagnostics.csv'))
        require(int(r['witnesses_surviving'])==count and int(r['original_witnesses'])==594,'same witness margin')
    require({F(r['epsilon']) for r in margin}==set(es) and len(margin)==len(es),'margin roster')
    df=('group','technology','objective','level','radius')
    de=unique(delivery,df)
    old_d=unique(rows(P/'survival-by-contract.csv'),df)
    require(len(de)==990 and len(old_d)==660,'delivery roster')
    for key,r in old_d.items():
        require(key in de and all(r[f]==de[key][f] for f in ('status','floor','firm','joint','basic_pass','floor_pass','positive_floor')),'legacy stress mismatch')
    for rad in C['delivery_radii']:
        rr=[r for r in delivery if r['radius']==rad]
        require(len(rr)==165,'delivery radius roster')
        for r in rr:
            require(int(r['basic_pass'])==(r['status']=='PASS'),'basic status')
            require(int(r['positive_floor'])==(F(r['floor'])>0),'floor positivity')
            actual=(r['status']=='PASS' and F(r[r['secondary']])>=F(r['floor']))
            require(int(r['floor_pass'])==actual,'floor predicate')
        s=unique(ds,('radius',))[(rad,)]
        for field,n in [('basic_pass',sum(int(r['basic_pass']) for r in rr)),('floor_pass',sum(int(r['floor_pass']) for r in rr)),('positive_floor_pass',sum(int(r['floor_pass']) for r in rr if r['positive_floor']=='1')),('joint_with_firm_floor_pass',sum(int(r['floor_pass']) for r in rr if r['positive_floor']=='1' and r['objective']=='joint')),('noncooperative_tie',sum(r['status']=='OTHER_WEAK_PURE' for r in rr))]:
            require(int(s[field])==n,('delivery summary',rad,field))
    print('PASS direct audit of 5400 bounds, 37800 decisions, 30 summaries, six same-witness thresholds and 990 survival predicates')
def inputs():
    return [rows(R/f) for f in ('cost-bounds.csv','gate-margin-decisions.csv','gate-margin-summary.csv','delivery-survival.csv','delivery-summary.csv','same-witness-margin.csv')]
if __name__=='__main__':validation(*inputs())
