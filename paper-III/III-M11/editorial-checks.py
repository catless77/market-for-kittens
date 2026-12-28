"""M10 editorial diagnostics of immutable M09 data; no new model or class bank."""
from pathlib import Path
from fractions import Fraction as F
from decimal import Decimal,localcontext
from math import comb
from collections import Counter
import csv,runpy,sys
from robustness import bank,CHOICES,close,write,read
if not __debug__:raise SystemExit('refuse optimized assertions')
ROOT=Path(__file__).resolve().parent
exact=runpy.run_path(str(ROOT/'exact-revision.py'))
metrics,payments,winner,lead=(exact[k] for k in ('exact_metrics','payments','winner','lead'))
def f(v,n=5):
    with localcontext() as c:
        c.prec=80
        a=F(v); return f'{Decimal(a.numerator)/Decimal(a.denominator):.{n}f}'
def table(out,name,rows):
    (out/f'{name}.tex').write_text(''.join(' & '.join(map(str,row))+' '+r'\\'+'\n' for row in rows))
def main(out):
    out.mkdir(exist_ok=True,parents=True)
    worlds,counts=bank(exact=True); assert counts==(352,176,168)
    prior={r['effective_class']:r for r in read(ROOT/'generated/M08-class-results.csv')}
    h2={(r['effective_class'],r['system']):r for r in read(ROOT/'generated/M09-h2-matched-law.csv')}
    missing={r['effective_class']:r for r in read(ROOT/'generated/M09-h2-missing-mass.csv')}
    assert len(prior)==len(missing)==800 and len(h2)==1600
    sys.path.insert(0,str(ROOT/'models'));import stress
    engine={w.key:w for w in stress.WORLDS}; cfg=stress.Config();c=stress.Contract('publication',12,2,0,2)
    region=[]; quality=[]; payoff_vectors=set();witness=None; threshold=[];min_q=None
    for k,v in sorted(worlds.items()):
        m={e:metrics(v,e in ('placement','both'),e in ('retention','both')) for e in CHOICES[:-1]}
        j=m['none'][0];J=m['placement'][0];dJ=J-j;dW=m['placement'][3]-m['none'][3];assert dJ>0
        lam=F(1,2)+(dW/2-F(1,25))/dJ
        close(lam,F(3,16)*float(prior[k]['loss_tie']));threshold.append(lam)
        # Pairwise affine boundary, not a full-choice or welfare conclusion for arbitrary parameters.
        for l in (F(0),lam, F(3,4)):
            # Set loss l/(3/16), preserving same linked baseline as original engine.
            p=payments(m,loss=l/F(3,16));assert p['placement']-p['none']==dJ*(lam-l)
        region.append(dict(effective_class=k,delta_J=f(dJ,12),delta_first_work=f(dW,12),lambda_star=f(lam,12),lambda_star_exact=str(lam)))
        p=payments(m,rho=F(3,50));assert winner(p)=={'placement'};margin=lead(p)
        _,native,b=stress.highcash(engine[k],c,cfg,stress.Feedback('M10',pquality=.06,L=4.,vr=.25,vu=1.));assert b==('placement',)
        for e in CHOICES:close(native[e],p[e])
        payoff_vectors.add(tuple(p[e] for e in CHOICES));quality.append(dict(effective_class=k,choice='placement',lead=f(margin,15),lead_exact=str(margin)))
        if min_q is None or margin<min_q:min_q=margin
        if k=='c0028':
            a=payments(m,u=F(1),v=(1-J)/(4*(1-j)));b=payments(m,u=j/J,v=F(1,4));assert winner(a)=={'none'} and winner(b)=={'placement'}
            for system,pay,vU,vR in [('A*',a,F(1),(1-J)/(1-j)),('B*',b,j/J,F(1))]:
                row=h2[k,system];close(row['reach_unresolved'],vU);close(row['reach_resolved'],vR);close(row['winning_margin'],lead(pay))
            witness=(v,j,J,a,b)
    assert len(payoff_vectors)==176 and len(region)==len(quality)==800
    assert witness and min_q>F(4,10000)
    for r in range(1,129):
        law=[(1-F(k,r),comb(r,k)*F(1,4)**k*F(3,4)**(r-k)) for k in range(r+1)]
        assert sum(p for d,p in law)==1
        assert sum(d*p for d,p in law)==F(3,4)
        assert sum((d-F(3,4))**2*p for d,p in law)==F(3,16*r)
        assert any(d==F(3,4) for d,p in law)==(r%4==0)
    write(out,'parameter-region.csv',region);write(out,'quality-exact.csv',quality)
    v,j,J,a,b=witness
    # Show exact class inputs as finite decimals so the main-text witness is reproducible.
    dec=lambda x: str(Decimal(x.numerator)/Decimal(x.denominator))
    with localcontext() as ctx:
        ctx.prec=80
        values=[dec(x) for x in v]
    table(out,'witness-payoffs',[[e.title(),f(a[e]),f(b[e])] for e in CHOICES])
    (out/'main-numbers.tex').write_text('\\newcommand{\\LambdaLo}{'+f(min(threshold),8)+'}\n\\newcommand{\\LambdaHi}{'+f(max(threshold),8)+'}\n\\newcommand{\\WitnessInputs}{'+', '.join(values)+'}\n\\newcommand{\\WitnessJ}{'+f(j,8)+'}\n\\newcommand{\\WitnessJP}{'+f(J,8)+'}\n\\newcommand{\\QualityMinLead}{'+f(min_q,8)+'}\n')
    # Original row values selected from frozen ledgers rather than hand-copied.
    sens={r['case']:r for r in read(ROOT/'generated/M08-isolated-sensitivity.csv')}
    table(out,'quality-choices',[[{'quality_0':'0','quality_3':'3','quality_4':'4','quality_5':'5','quality_6':'6'}[k],sens[k]['none'],sens[k]['placement']] for k in ('quality_0','quality_3','quality_4','quality_5','quality_6')])
    reb=read(ROOT/'evidence/III-M05/generated/rebate-timing-summary.csv')
    cases=[(3.,1.,1.,1.,0.),(3.,1.5,.5,1.,0.),(5.,1.,1.,.5,.5)]
    # Verify exact original Table 9 selections and add distress and hire counts.
    selected=[]
    for case in cases:
        row=next(r for r in reb if tuple(float(r[k]) for k in ('initial_cash','deposit','rebate','fee_work','fee_stay'))==case)
        vls=[f(float(row['min_delta_'+key])*100,2)+' to '+f(float(row['max_delta_'+key])*100,2) for key in ('E','B','D')]
        pos=int(row['positive_classes_J']);neg=int(row['negative_classes_J']);unchanged=800-pos-neg
        selected.append([', '.join(f'{v:g}' for v in case[:3]),f'{case[3]:g}/{case[4]:g}',*vls,f'{pos}/{neg}/{unchanged}'])
    # Note: source CSV timing fields correspond to exact selected contract rows.
    table(out,'timing-expanded',selected)
    (out/'main-tables.tex').write_text(''.join('\\newcommand{\\'+cmd+'}{%\n'+(out/(name+'.tex')).read_text()+'}\n' for cmd,name in [('MainWitnessRows','witness-payoffs'),('MainQualityRows','quality-choices'),('MainTimingRows','timing-expanded')]))
    print('PASS 800 exact pairwise parameter boundaries; 800 exact/native 6% choices, 176 distinct payoff vectors; 128 binomial first/second moment and attainability checks; witness and table generation')
if __name__=='__main__':main(Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'editorial')
