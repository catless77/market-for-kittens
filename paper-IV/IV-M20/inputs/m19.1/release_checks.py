"""M19.1 finite, exact ledger corollary; no model changes or history regeneration."""
import csv, json, os, sys, hashlib
from pathlib import Path
from fractions import Fraction as Q
from itertools import product
from collections import defaultdict, Counter
from decimal import Decimal, localcontext
H=Path(__file__).resolve().parent
M19=Path(os.environ.get('M19_REF',H.parent/'IV-M19')).resolve()
F=M19/'inputs/m18-reference/inputs/frozen'
M17=F/'IV-M17';M16=M17/'inputs/m16-reference'
M15=M16/'inputs/m15-reference';M14=M15/'inputs/m14-reference'
M13=M14/'inputs/m13-reference';M12=M13/'inputs/m12-reference'
M11=M12/'inputs/m11-reference';M10=M11/'inputs/m10-reference'
M09=M10/'inputs/m09-reference';M08=M09/'inputs/m08-reference';M07=M08/'inputs/m07-reference'
R=H/'m19.1-results'
KEY=('group','technology','price','switch_cost')
SKEY=(*KEY,'schedule')
FKEY=('group','technology','level','radius')
RULES=['neutral','improve','cooperate','harm']
CC=('cooperate','cooperate')
def require(x,msg):
    if not x: raise AssertionError(msg)
def read(p):
    with p.open(newline='') as f:return list(csv.DictReader(f))
def index(rows,keys):
    d={}
    for r in rows:
        k=tuple(r[i] for i in keys); require(k not in d,('duplicate',k));d[k]=r
    return d
def write(p,rows):
    require(rows,'no rows');p.parent.mkdir(parents=True,exist_ok=True)
    with p.open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');w.writeheader();w.writerows(rows)
def config(p):return json.loads((p/'inputs/design.json').read_text())
def inputs():
    d9,d8,d17=map(config,(M09,M08,M17))
    gs={g['name']:g for g in d8['groups'] if g['name'] in d9['groups']}
    tech={t['name']:list(map(Q,t['slopes_in_x'])) for t in d9['technologies']}
    schedules=d9['schedules']; require(len(gs)==5 and len(tech)==3 and len(schedules)==4,'frozen design')
    raw=read(M07/'m07-results/profile-moments.csv')
    by=defaultdict(dict)
    for r in raw:
        k=(r['schedule'],r['world'],int(r['H']),r['institution']);ab=(r['A_rule'],r['B_rule'])
        require(ab not in by[k],'unique profile moment')
        require(Q(r['joint_nominal'])==sum(Q(r[x+'_before_bonus']) for x in ('worker_A','worker_B','firm')),'joint sum')
        require(Q(r['joint_reservation'])==2*Q(r['worker_reservation'])+Q(r['firm_reservation']),'reservation sum')
        require(Q(r['monitor_review_cost'])>=0,'nonnegative original cost')
        require(int(r['productive'])==int(bool(set(ab)&{'cooperate','improve'})) and int(r['harm'])==int('harm' in ab),'profile flags')
        by[k][ab]=r
    require(len(by)==40 and all(set(z)==set(product(RULES,repeat=2)) for z in by.values()),'complete raw roster')
    contexts=sorted(k[1:] for k in by if k[0]=='reviewed')
    def worlds(g):
        c=gs[g]['contexts']
        if isinstance(c,list):return [tuple(x) for x in c]
        if c=='H3_all':return [x for x in contexts if x[1]==3]
        require(c=='H5_private','context rule')
        return [x for x in contexts if x[1]==5 and x[2]=='private_free']
    ro=set(product(gs,tech,d17['prices'],d17['switch_costs']))
    ref={k:r for k,r in index(read(M16/'m16-results/reference.csv'),KEY).items() if k in ro};require(set(ref)==ro and len(ro)==90,'physical context roster')
    return gs,tech,schedules,d17,by,worlds,ref
def calculations():
    gs,tech,sch,d,by,worlds,refs=inputs();A=Q(d['welfare_retention']);rows=[]
    for k,z in sorted(refs.items()):
        g,t,p,s=k;G=A*Q(z['joint_upper']);L=A*Q(z['joint_lower'])
        require(0<L<=G,'conservative weaker threshold')
        for m in sch:
            limits=[];empty=0;worst=None
            for ctx,mul in product(worlds(g),map(Q,gs[g]['cost_scale'])):
                pair=by[(m,*ctx)]
                valid=[Q(r['joint_nominal'])-Q(r['joint_reservation'])-(mul-1)*Q(r['monitor_review_cost'])
                       for r in pair.values() if int(r['productive']) and not int(r['harm']) and Q(r['expected_false_victims'])<=Q(gs[g]['false_cap'])]
                if not valid:empty+=1
                else:limits.append((max(valid),ctx,mul))
            B=None if empty else min(limits)[0]
            rows.append(dict(zip(KEY,k),schedule=m,gate=G,weaker_floor=L,optimistic_joint_ceiling='' if B is None else B,
                gate_minus_ceiling='' if B is None else G-B,weaker_minus_ceiling='' if B is None else L-B,excludes_at_zero=int(B is None or B<G)))
    check_schedules(rows)
    base=index(read(M13/'m13-results/frontier.csv'),('group','technology','objective','level'))
    out=[]
    for r in read(M19/'m19-results/survival-by-contract.csv'):
        if r['category']!='JOINT_WITH_FIRM_FLOOR' or Q(r['radius'])==0:continue
        g,t,level,delta=r['group'],r['technology'],r['level'],Q(r['radius'])
        z=base[g,t,'joint',level];p,s,q0,h,target=map(Q,(z['pool'],z['team_rate'],z['q0'],z['signing'],z['floor']))
        rate=min(Q(1,20),s+delta);q=Q(1)
        require(q>=q0 and rate>=max(0,s-delta),'delivery corner')
        a,b=tech[t];x=4*q0-3;fee=a*min(x,Q(1,2))+b*max(0,x-Q(1,2))
        options=[]
        for ctx,mul in product(worlds(g),map(Q,gs[g]['cost_scale'])):
            game=by[z['schedule'],*ctx];cc=game[CC]
            def worker(profile,i):
                r=game[profile]
                return Q(r['worker_'+i+'_before_bonus'])-Q(r['worker_reservation'])+p*Q(r['credit_'+i])+rate*Q(r['team_output'])/2
            slack=min(*(worker(CC,'A')-worker((u,'cooperate'),'A') for u in RULES if u!='cooperate'),*(worker(CC,'B')-worker(('cooperate',v),'B') for v in RULES if v!='cooperate'))
            firm=Q(cc['firm_before_bonus'])-Q(cc['firm_reservation'])-(mul-1)*Q(cc['monitor_review_cost'])-(p+fee)*Q(cc['eligible_discounted_slots'])-rate*Q(cc['team_output'])-2*h
            if slack>0 and firm<target:options.append((firm,ctx,mul,slack))
        require(options,'explicit strict-response firm-floor violation')
        firm,ctx,mul,slack=min(options)
        out.append(dict(group=g,technology=t,level=level,radius=delta,basic_pass=r['basic_pass'],world=ctx[0][-1],H=ctx[1],record=ctx[2],cost_scale=mul,profile='cooperate|cooperate',p=p,q=q,r=rate,firm=firm,floor=target,shortfall=target-firm,weak_slack_min=slack))
    check_floors(out)
    career=[]
    for r in read(M19/'m19-results/career-contrasts.csv'):
        career.append(dict(world=r['world'],H=r['H'],institution=r['institution'],entry_gain=int(Q(r['fabrication_entry'])>0),utility_gain=int(Q(r['fabrication_U'])>0),utility_loss=int(Q(r['fabrication_U'])<0)))
    require(Counter((z['world'],z['utility_gain'],z['utility_loss']) for z in career)=={('constructed_A',1,0):9,('constructed_B',0,1):9,('constructed_C',0,1):9},'world split')
    return rows,out,career
def check_schedules(rows):
    a=index(rows,SKEY); _,_,s,_,_,_,ref=inputs()
    require(set(a)=={(*k,m) for k,m in product(ref,s)},'complete schedule-context roster')
    counts=Counter()
    for k,r in a.items():
        B=r['optimistic_joint_ceiling']; G=Q(r['gate']); L=Q(r['weaker_floor']);m=k[-1]
        require(0<L<=G,'gate ordering')
        if B=='':
            require(r['gate_minus_ceiling']==r['weaker_minus_ceiling']=='' and int(r['excludes_at_zero'])==1 and m=='reviewed' and k[0]=='A5_private_strict','empty static screen')
            counts[m,'empty']+=1
        else:
            B=Q(B);require(Q(r['gate_minus_ceiling'])==G-B and Q(r['weaker_minus_ceiling'])==L-B,'exact deficit identity')
            require(int(r['excludes_at_zero'])==int(B<G)==int(B<L),'both thresholds agree')
            counts[m,'below' if B<L else 'not_excluded']+=1
    require(counts=={('reviewed','empty'):18,('reviewed','below'):72,('careful_review','below'):90,('precision_review','below'):90,('low_burden','not_excluded'):90},'expected exclusion counts')
def check_floors(rows):
    require(len(index(rows,FKEY))==180,'180 unique violations')
    require(Counter((Q(x['radius']),x['basic_pass']) for x in rows)=={(d,b):n for d,n0,n1 in [(Q(1,1000),10,50),(Q(1,400),10,50),(Q(1,200),10,50)] for b,n in [('0',n0),('1',n1)]},'all three radii and 30 screened failures')
    for r in rows:require(Q(r['q'])==1 and Q(r['weak_slack_min'])>0 and Q(r['shortfall'])==Q(r['floor'])-Q(r['firm'])>0,'strict violation')
def reference_comparison(rows,ex,ref):
    # Compare independently generated exact arithmetic against the supplied
    # referee exports without importing any referee implementation.
    x,y=index(rows,SKEY),index(read(ref/'schedule-ceilings.csv'),SKEY)
    require(set(x)==set(y),'referee schedule roster')
    for k,r in x.items():
        for f in ('gate','weaker_floor','optimistic_joint_ceiling','gate_minus_ceiling','weaker_minus_ceiling','excludes_at_zero'):
            require(str(r[f])==y[k][f],('referee schedule exact comparison',k,f))
    x,y=index([{k:str(v) for k,v in row.items()} for row in ex],FKEY),index(read(ref/'firm-floor-examples.csv'),FKEY)
    require(set(x)==set(y),'referee floor roster')
    # The independent corner check uses a strict mutual response, not the
    # referee's polygon method. Exact common witness is checked where selected.
    exact=sum(all(x[k][f]==y[k][f] for f in ('world','H','record','cost_scale','profile','p','q','r','firm','floor','shortfall','weak_slack_min')) for k in x)
    require(exact==180,('strict corner witnesses exact against referee',exact))
    print('PASS 360 exact schedule rows and 180 exact strict-response floor examples against referee exports')
def display(v):
    with localcontext() as c:
        c.prec=80
        return format(Decimal(v.numerator)/Decimal(v.denominator),'.6f')
def metrics(rows,ex,career):
    out=[]
    def add(id,val,source,selector,op='count'):
        out.append(dict(metric=id,source=source,selector=selector,operation=op,exact=str(val),display=str(val) if isinstance(val,int) else display(val)))
    add('pubContexts',len({tuple(r[k] for k in KEY) for r in rows}),'schedule-ceilings.csv','distinct physical-price context')
    for sch,short in [('reviewed','Reviewed'),('careful_review','Careful'),('precision_review','Precision'),('low_burden','Low')]:
        rr=[r for r in rows if r['schedule']==sch];empty=sum(r['optimistic_joint_ceiling']=='' for r in rr);miss=[Q(r['weaker_minus_ceiling']) for r in rr if r['optimistic_joint_ceiling']!='' and Q(r['weaker_minus_ceiling'])>0]
        add('pub'+short+'Empty',empty,'schedule-ceilings.csv',sch+'; ceiling empty')
        add('pub'+short+'Miss',len(miss),'schedule-ceilings.csv',sch+'; weaker_minus_ceiling>0')
        if miss:add('pub'+short+'Deficit',min(miss),'schedule-ceilings.csv',sch+'; weaker_minus_ceiling>0','min')
    add('pubScheduleExcluded',sum(int(r['excludes_at_zero']) for r in rows),'schedule-ceilings.csv','excludes_at_zero=1')
    add('pubDirectViolations',len(ex),'firm-floor-examples.csv','all strict response violations')
    add('pubScreenedViolations',sum(r['basic_pass']=='0' for r in ex),'firm-floor-examples.csv','basic_pass=0')
    for world in 'ABC':
        add('pub'+world+'Gain',sum(r['utility_gain'] for r in career if r['world']=='constructed_'+world),'career-worlds.csv',world+'; utility_gain=1')
        add('pub'+world+'Loss',sum(r['utility_loss'] for r in career if r['world']=='constructed_'+world),'career-worlds.csv',world+'; utility_loss=1')
    return out
def generate(dest,gen,ref=None):
    rows,ex,career=calculations()
    if ref:reference_comparison(rows,ex,ref)
    for n,z in [('schedule-ceilings',rows),('firm-floor-examples',ex),('career-worlds',career)]:write(dest/(n+'.csv'),z)
    mm=metrics(rows,ex,career);write(gen/'claim-addendum.csv',mm)
    old=(M19/'generated/metrics.tex').read_text()
    (gen/'metrics.tex').write_text(old+'% M19.1 additive metrics\n'+''.join(r'\expandafter\def\csname m:'+r['metric']+r'\endcsname{'+r['display']+'}\n' for r in mm))
    print('PASS 360 schedule-context rows, 270 excluded, 180 explicit strict-response violations, 27 career contrasts;',len(mm),'new scalar metrics')
if __name__=='__main__':
    generate(Path(sys.argv[1]),Path(sys.argv[2]),Path(sys.argv[3]) if len(sys.argv)>3 else None)
