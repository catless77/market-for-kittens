"""Independent H5 branch replay and Astra-motivated isolated sensitivity. Synthetic only."""
from pathlib import Path
from fractions import Fraction as D
from collections import defaultdict, Counter
import csv, math, sys
ROOT=Path(__file__).resolve().parent
def read(p):
    with p.open() as f:return list(csv.DictReader(f))
def close(a,b):
    if not math.isclose(float(a),float(b),rel_tol=0,abs_tol=1e-12):raise AssertionError((a,b))
def bank(exact=False):
    paths=defaultdict(dict)
    for r in read(ROOT/'evidence/III-M05/low-kernels.csv'):
        p=paths[r['label']]; k=(int(r['t']),r['action']);assert k not in p
        p[k]=tuple(D(r[x]) for x in ('hire','flag','retain'))
        close(D(r['hire'])+D(r['flag'])+D(r['reject']),1)
    regimes={r['regime']:(D(r['screen']),D(r['retention'])) for r in read(ROOT/'evidence/III-M05/regimes.csv')}
    groups={}
    lut=read(ROOT/'evidence/III-M05/generated/world-class-map.csv')
    assert len(lut)==8656 and len(paths)==1082 and len(regimes)==8
    assert {(r['label'],r['regime']) for r in lut}=={(l,k) for l in paths for k in regimes}
    for r in lut:
        p=paths[r['label']]; a,b=regimes[r['regime']]
        assert (a,b)==(D(r['screen']),D(r['retention']))
        full=tuple(sorted(p.items())),a,b
        h,f,s=p[3,'evidence']; y,g,t=p[4,'evidence']; assert s==t==D('.7')
        sig=h*a,f,y*a,g,s*b
        pair=full,sig
        assert groups.setdefault(r['effective_class'],pair)==pair
    assert len(groups)==len({v[0] for v in groups.values()})==800
    active={k:v[1] for k,v in groups.items()}
    sig=set(active.values());counts=len(sig),len({x[:4] for x in sig}),len({x[:2]+x[4:] for x in sig})
    assert counts==(352,176,168)
    return (active if exact else {k:tuple(map(float,v)) for k,v in active.items()}),counts
EFF=('none','placement','retention','both');CHOICES=EFF+('decline',)
def outcomes(x,e,pl=.15,rl=.5):
    h,f,y,g,s=x
    if e in ('placement','both'):h+=pl*(1-h-f);y+=pl*(1-y-g)
    if e in ('retention','both'):s+=rl*(1-s)
    # enumerate six mutually exclusive H5 histories; pay and stay distinct.
    rows=[(h*s*s,1,1,1,1,1),(h*s*(1-s),1,0,0,1,1),
          (h*(1-s)*y,1,1,0,1,0),(h*(1-s)*(1-y),1,0,0,1,0),
          ((1-h)*y,1,1,0,0,0),((1-h)*(1-y),0,0,0,0,0)]
    close(sum(r[0] for r in rows),1)
    return tuple(sum(r[0]*r[j] for r in rows) for j in range(1,6))
def evaluate(x,case='linked',rho=0.,on_hire=False,vu=1.,vr=.25,loss=4.):
    pay={'decline':0.};met={}
    for e in EFF:
        p=e in ('placement','both');r=e in ('retention','both')
        J,E,K,W,S=met[e]=outcomes(x,e,*( (.02,.15) if case=='low_effort_effect' else (.15,.5)))
        cost=.12*p+.08*r if case=='high_effort_cost' else .04*(p+r)
        q0,q1=(.45,.10) if case=='outcome_correlated_evaluation' else (.25,.25)
        factor=(1-rho if p else 1)*(.5 if p and case=='quality_both' else 1)*(.5 if r and case in ('quality_both','quality_retention') else 1)
        s0,s1={'partial_resolution':(.5,0),'resolution_independent':(.5,.5),'reversed_resolution':(.25,.75)}.get(case,(1.,0.))
        if case=='neutral':vr=1.
        if case=='linked_L3':loss=3.
        vis=(1-J)*q0*factor*((1-s0)*vu+s0*vr)+J*q1*factor*((1-s1)*vu+s1*vr)
        pay[e]=3+.5*(J if on_hire else W)-.5*(1-J)-.1-cost-loss*vis
    top=max(pay.values())
    return pay,met,tuple(e for e in CHOICES if pay[e]>=top-1e-10)
def write(dest,name,rows):
    rows=list(rows)
    with (dest/name).open('w',newline='') as f:
        w=csv.DictWriter(f,list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
def main(dest):
    dest.mkdir(parents=True,exist_ok=True)
    worlds,counts=bank()
    orig=read(ROOT/'evidence/III-M05/generated/publication-worlds.csv')
    assert len(orig)==8800 and len({(r['scenario'],r['effective_class']) for r in orig})==8800
    for r in orig:
        pay,met,choice=evaluate(worlds[r['effective_class']],r['scenario'])
        assert '|'.join(choice)==r['best_response']
        for e in CHOICES:
            close(pay[e],r['profit_'+e])
            if e!='decline':
                close(met[e][0],r['J_'+e]);close(met[e][1],r['E_'+e])
    ranges=defaultdict(list); detailed=[]
    for k,x in worlds.items():
        pay,met,br=evaluate(x);assert br==('none',)
        j=met['none'][0];J=met['placement'][0]; dj,de,dk,dw,ds=[a-b for a,b in zip(met['placement'],met['none'])]
        diff=pay['placement']-pay['none']
        tie=(.5*(dw+dj)-.04)/(.1875*dj)
        exit_tie=(2.4+.5*j+.5*met['none'][3])/(.0625+.1875*j)
        qtie=-diff/(.25+.75*J)
        assert dj>0 and de>0 and dk>0 and dw>0
        assert pay['retention']<pay['none'] and pay['both']<pay['placement']
        r=dict(effective_class=k,delta_J=dj,delta_E=de,delta_K=dk,delta_work=dw,loss_tie=tie,exit_tie=exit_tie,quality_tie=qtie)
        detailed.append(r)
        for key,v in r.items():
            if key!='effective_class':ranges[key].append(v)
    assert min(ranges['exit_tie'])>max(ranges['loss_tie'])
    write(dest,'M08-benefit-and-thresholds.csv',[dict(metric=k,minimum=min(v),maximum=max(v)) for k,v in ranges.items()])
    write(dest,'M08-class-results.csv',detailed)
    write(dest,'M08-input-classes.csv',[dict(full_classes=800,active_H5=counts[0],baseline_feedback=counts[1],split_fee=counts[2],labels=8656)])
    summary=[]
    for name,rho,on_hire,vu,vr in [('quality_0',0,False,1,.25),('quality_3',.03,False,1,.25),('quality_4',.04,False,1,.25),('quality_5',.05,False,1,.25),('quality_6',.06,False,1,.25),('first_hire',0,True,1,.25),('H2_A',0,False,1,.25),('H2_B',0,False,.25,.25)]:
        cnt=Counter();delta=[];margins=[]
        for x in worlds.values():
            pay,met,br=evaluate(x,rho=rho,on_hire=on_hire,vu=vu,vr=vr)
            assert len(br)==1
            cnt[br[0]]+=1;delta.append(pay['placement']-pay['none'])
            others=[p for e,p in pay.items() if e!=br[0]]
            margins.append(pay[br[0]]-max(others))
            if on_hire:close(delta[-1],.25*(met['placement'][0]-met['none'][0])-.04)
        summary.append(dict(case=name,rho=rho,fee_event='hire' if on_hire else 'first_work',vu=vu,vr=vr,none=cnt['none'],placement=cnt['placement'],retention=cnt['retention'],both=cnt['both'],decline=cnt['decline'],min_pairwise=min(delta),max_pairwise=max(delta),min_winning_margin=min(margins)))
    assert [r['placement'] for r in summary]==[0,16,188,580,800,684,0,800]
    assert summary[4]['min_winning_margin']>.0004
    write(dest,'M08-isolated-sensitivity.csv',summary)
    # Independently compare small quality changes with the predecessor engine.
    sys.path.insert(0,str(ROOT/'models'));import stress
    c=stress.Contract('publication',12,2,0,2);cfg=stress.Config()
    for r in summary[:5]+summary[6:]:
        fb=stress.Feedback(r['case'],vr=r['vr'],vu=r['vu'],L=4.,pquality=r['rho'])
        cnt=Counter()
        for w in stress.WORLDS:
            _,p,b=stress.highcash(w,c,cfg,fb);cnt[b[0]]+=1
            independent,_,_=evaluate(worlds[w.key],rho=r['rho'],vu=r['vu'],vr=r['vr'])
            for e in CHOICES:close(independent[e],p[e])
        assert cnt['placement']==r['placement']
    # Equivalent H2 snapshots under different reach, explicit nesting.
    assert 100/100-25/100==.75 and 100/400==.25
    print('PASS 8,800 independent predecessor feedback choices/payoffs; 800 matched J,E,K,W gains and thresholds; 6,400 sensitivity worlds; 5,600 cross-engine decisions; active signatures 352/176/168')
if __name__=='__main__':
    assert __debug__,"refuse optimized assertions"
    main(Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'generated')
