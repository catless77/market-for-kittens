"""Referee-response data derivation; strict scope, exact exported rationals."""
from geometry19 import *
from collections import Counter
import hashlib
def additional(d,rel):
    path=H/'inputs/additional'/d/rel
    entries={p.removeprefix('./'):h for h,p in (l.split('  ',1) for l in (FROZEN/d/'SHA256SUMS').read_text().splitlines())}
    assert hashlib.sha256(path.read_bytes()).hexdigest()==entries[rel],('additional digest',d,rel)
    return json.loads(path.read_text())
def careers(dest):
    rows=read(FROZEN/'IV-M02/m02-results/dynamic-outcomes.csv')
    key=('world','H','institution','policy');by=index(rows,key)
    contexts=sorted({k[:3] for k in by})
    assert len(contexts)==27
    policies=('truthful','inaccurate_once','hidden_once','combined_once')
    out=[];contrasts=[]
    for ctx in contexts:
        r={p:by[(*ctx,p)] for p in policies}
        base=r['truthful']
        for p in policies:
            x=r[p]
            out.append(dict(zip(key,(*ctx,p)),**{f:Q(x[f]) for f in ('E','J','high_skill','U','joint')},**{'delta_'+f:Q(x[f])-Q(base[f]) for f in ('E','J','high_skill','U','joint')}))
        contrasts.append(dict(zip(key[:3],ctx),fabrication_entry=Q(r['inaccurate_once']['J'])-Q(base['J']),fabrication_U=Q(r['inaccurate_once']['U'])-Q(base['U']),fabrication_skill=Q(r['inaccurate_once']['high_skill'])-Q(base['high_skill']),interaction_U=Q(r['combined_once']['U'])-Q(r['inaccurate_once']['U'])-Q(r['hidden_once']['U'])+Q(base['U'])))
    assert Counter((z['fabrication_U']>0,z['fabrication_entry']>0) for z in contrasts)=={(True,True):9,(False,True):18}
    assert all(z['fabrication_U']!=0 for z in contrasts)
    write(dest,'career-factorial.csv',out);write(dest,'career-contrasts.csv',contrasts)
    worlds=additional('IV-M01','inputs/worlds.json');ext=additional('IV-M02','inputs/constructed-extension.json')
    hires=[]
    for g in ext['worlds']:
        r=worlds[g]['application'];hh=Q(r['truthful']['hire']);ih=Q(r['inaccurate']['hire'])
        hires.append(dict(world=g,truthful_low_hire=hh,inaccurate_low_hire=ih,verified_discrepancy_mass=Q(ext['worlds'][g]['preverify'])))
    write(dest,'initial-hire-inputs.csv',hires)
    by1=index(read(FROZEN/'IV-M01/m01-results/conditional-comparisons.csv'),('world','horizon','policy'))
    terminal=[]
    for h in (3,6,9):
        old=by1['constructed_C',str(h),'truthful_compliant'];new=by1['constructed_C',str(h),'inaccurate_hidden']
        du=Q(new['delta_U']);de=Q(new['E'])-Q(old['E'])
        zero=du-Q('.85')**h*Q('1.15')*de
        cross=Q('1.15')-du/(Q('.85')**h*de)
        terminal.append(dict(horizon=h,delta_employment=de,baseline_delta_U=du,zero_base_delta_U=zero,zero_crossing_terminal_base=cross))
    assert all(r['zero_base_delta_U']>0 for r in terminal)
    assert Q('.48')<terminal[2]['zero_crossing_terminal_base']<Q('.481')
    write(dest,'terminal-sensitivity.csv',terminal)
    b=[r for r in read(FROZEN/'IV-M03/m03-results/single-comparisons.csv') if r['policy']=='compatible_authorized']
    assert len(b)==18
    write(dest,'multiple-work.csv',[dict(world=r['world'],H=r['H'],institution=r['institution'],delta_U=Q(r['delta_U']),delta_joint4=Q(r['delta_joint4'])) for r in b])
def survival(dest):
    key=('group','technology','objective','level');original=index(read(M13/'m13-results/frontier.csv'),key)
    sr=index(read(M14/'m14-results/survival.csv'),(*key,'radius'))
    assert len(original)==165 and len(sr)==660
    out=[]
    for k,r in sorted(original.items()):
        g,t,obj,level=k;floor=Q(r['floor']);second='joint' if obj=='firm' else 'firm'
        for d in RADII:
            st=sr[(*k,str(d))]
            status,actual=u.actual(GAMES[g,r['schedule']],TECH[t],cap(g),*[Q(r[f]) for f in ('pool','team_rate','q0')],d,Q(r['signing']))
            assert st['status']==status and all(st[f]==(str(actual[f]) if actual else '') for f in ('firm','joint','worker'))
            screen=status=='PASS';met=bool(screen and actual[second]>=floor)
            # M13 benchmark records and fixed zero-rate records use zero secondary floor,
            # not a mandate to retain old optimized value.
            out.append(dict(zip(key,k),radius=d,secondary=second,floor=floor,status=status,firm=actual['firm'] if actual else '',joint=actual['joint'] if actual else '',basic_pass=int(screen),floor_pass=int(met),positive_floor=int(floor>0),category='BENCHMARK' if floor==0 else 'FIRM_WITH_JOINT_FLOOR' if obj=='firm' else 'JOINT_WITH_FIRM_FLOOR'))
    for d in RADII[1:]:
        rr=[r for r in out if r['radius']==d]
        assert len(rr)==165 and sum(r['basic_pass'] for r in rr)==134 and sum(r['floor_pass'] for r in rr)==84
        assert sum(r['floor_pass'] for r in rr if r['positive_floor'])==54
        assert sum(r['floor_pass'] for r in rr if r['category']=='JOINT_WITH_FIRM_FLOOR')==0
    write(dest,'survival-by-contract.csv',out)
def witness(k,tier,h=None,floors=None):
    g,t,ps,ts,w,vs=k;row=ATT[(*k,tier)]
    c=v.inside(tier,Q(ps),Q(ts));wa,wb=map(Q,(row['worker_a_floor'],row['worker_b_floor'])) if floors is None else floors
    coords=[Q(row[z]) for z in ('pool','team_rate','q0')]
    if h is None:h=Q(row['transfer'])
    return v.exact(g,t,tier,row['schedule'],*coords,h,c,-K,wa,wb)
def levels(g,sch,p,s,q,d,h):
    group=GROUPS[g];cs=group['contexts']
    if isinstance(cs,str):
        cs=[ct for schedule,ct in v.GAMES if schedule=='reviewed' and (ct[1]==3 if cs=='H3_all' else ct[1]==5 and ct[2]=='private_free')]
    contexts=list(product(map(tuple,cs),group['cost_scale']))
    games=GAMES[g,sch];assert len(contexts)==len(games)
    rl=max(Z,s-d);rh=min(T,s+d);cc=('cooperate','cooperate')
    out=[[],[]]
    for (ct,_),game in zip(contexts,games):
        res=v.GAMES[sch,ct][cc]['worker_reservation']
        for i in (0,1):
            b=game[cc][i];out[i].append(min(b[0]+b[1]*p+b[2]*y+b[3]*r+res+h for y,r in product((p*q,p),(rl,rh))))
    return tuple(map(min,out))
def program(dest):
    out=[];ad=[];inc=[];eligible=[]
    physical_index=index(read(dest/'physical.csv'),('group','technology','price','switch_cost','verification_cost','tier'))
    first={tuple((a,b,c,d)):str(e) for a,b,c,d,e,_ in physical_jobs()}
    src=index(read(M15/'m15-results/tier-frontier.csv'),('group','technology','objective','tier','price'))
    for k,r in sorted(POL.items()):
        g,t,ps,ts,w,vs=k;cost=Q(vs);wa,wb=Q(r['worker_a_floor']),Q(r['worker_b_floor']);G=Q(r['gate']);L,U=map(Q,(r['legacy_lower'],r['legacy_upper']))
        base=dict(zip(v.DK,k));ver=r['verdict'];origin='';tier=''
        if ver=='ADOPT':
            tier=r['tier'];x=witness(k,tier);h=x['transfer'];F=x['firm']-cost;J=x['joint']-cost
            assert F==Q(r['firm_net']) and J==Q(r['joint_net'])
            assert U>0 and F>=U+v.EPS and J>=G
            assert h<0 and -2*h>=cost+v.EPS
            F0=x['pre_firm']-v.inside(tier,Q(ps),Q(ts))
            assert F0<=U
            if F0>=0: # zero-transfer analogue is legacy-feasible; raw worker floors rise
                assert v.exact(g,t,tier,ATT[(*k,tier)]['schedule'],*[Q(ATT[(*k,tier)][z]) for z in ('pool','team_rate','q0')],Z,v.inside(tier,Q(ps),Q(ts)),Z,Z,Z)['firm']==F0
            slack=F-U-v.EPS
            assert slack>Q('0.0000056') and h+Q('0.0000028')<=K
            assert x['worker_a']==wa and x['worker_b']==wb
            sch=ATT[(*k,tier)]['schedule'];assert sch=='low_burden'
            ad.append(dict(**base,tier=tier,schedule=sch,transfer=h,pre_firm=x['pre_firm'],firm_without_transfer=F0,firm_net=F,joint_net=J,worker_a=x['worker_a'],worker_b=x['worker_b'],worker_a_floor=wa,worker_b_floor=wb,legacy_upper=U,gate=G,firm_slack=slack,necessary_slack=-2*h-cost-v.EPS,gate_bind=int(J==G),both_bind=1,pre_firm_negative=int(x['pre_firm']<0)))
            if w=='incumbent':
                ref=REFS[k[:4]];old_tier=ref['firm_witness_tier'];old=src[g,t,'firm',old_tier,ps];new=ATT[(*k,tier)]
                lvl0=levels(g,old['schedule'],*[Q(old[z]) for z in ('pool','team_rate','q0')],Q(TIERS[old_tier]['radius']),Q(old['signing']))
                lvl1=levels(g,new['schedule'],*[Q(new[z]) for z in ('pool','team_rate','q0')],Q(TIERS[tier]['radius']),h)
                assert all(i>=j for i,j in zip(lvl1,lvl0))
                inc.append(dict(**base,legacy_tier=old_tier,tier=tier,old_min_a=lvl0[0],old_min_b=lvl0[1],new_min_a=lvl1[0],new_min_b=lvl1[1],strict_a=int(lvl1[0]>lvl0[0]),strict_b=int(lvl1[1]>lvl0[1])))
            cl='ADOPT'
        elif ver=='NO_ADOPT':
            resk=(*k[:4],'reservation',vs);res=POL[resk]
            if res['verdict']=='ADOPT':
                assert w=='incumbent'
                tier=res['tier'];x=witness(resk,tier)
                h=max(-K,wa-x['pre_worker_a'],wb-x['pre_worker_b'])
                y=witness(resk,tier,h,(wa,wb))
                F=y['firm']-cost;J=y['joint']-cost
                assert Z<=F<L and J>=G and y['worker_a']>=wa and y['worker_b']>=wb
                cl='ELIGIBLE_INFERIOR'
                eligible.append(dict(**base,tier=tier,transfer=h,firm_net=F,joint_net=J,gate=G,legacy_lower=L,worker_a=y['worker_a'],worker_b=y['worker_b'],worker_a_floor=wa,worker_b_floor=wb))
            else:
                origin=first[k[:4]]
                assert Q(origin)<=cost
                assert all(physical_index[(*k[:4],origin,n)]['verdict']=='EXCLUDED' for n in TIERS)
                cl='WELFARE_INFEASIBLE'
        else:raise AssertionError(('unresolved frozen policy',k))
        out.append(dict(**base,gate=G,legacy_lower=L,legacy_upper=U,original_verdict=ver,mechanism=cl,proof_origin_cost=origin,tier=tier))
    assert Counter(r['mechanism'] for r in out)=={'ADOPT':594,'WELFARE_INFEASIBLE':660,'ELIGIBLE_INFERIOR':6}
    assert len(inc)==294 and sum(r['strict_a'] for r in inc)==sum(r['strict_b'] for r in inc)==103
    assert sum(r['pre_firm_negative'] for r in ad)==96 and sum(r['gate_bind'] for r in ad)==91
    write(dest,'adoption-diagnostics.csv',ad);write(dest,'incumbent-utility.csv',inc);write(dest,'eligible-inferior.csv',eligible);write(dest,'exclusion-mechanisms.csv',out)
if __name__=='__main__':
    dest=Path(sys.argv[1]);careers(dest);survival(dest);program(dest)
    print('PASS 27 factorial contexts, terminal-value perturbation, 660 stressed fixed contracts, 594 funding witnesses, 294 incumbent level checks, 660 physical exclusions, six eligible inferior cases')
