"""M11 bounded diagnostics, without changing the model or any M09/M10 output."""
from pathlib import Path
from fractions import Fraction as F
import runpy,sys
from robustness import bank,CHOICES,close,write,read
if not __debug__:raise SystemExit('refuse optimized assertions')
ROOT=Path(__file__).resolve().parent
exact=runpy.run_path(str(ROOT/'exact-revision.py'))
metrics,payments,winner=(exact[k] for k in ('exact_metrics','payments','winner'))
def main(out):
    out.mkdir(exist_ok=True,parents=True)
    worlds,_=bank(exact=True)
    h2={(r['effective_class'],r['system']):r for r in read(ROOT/'generated/M09-h2-matched-law.csv')}
    region={r['effective_class']:F(r['lambda_star_exact']) for r in read(ROOT/'editorial/parameter-region.csv')}
    assert len(worlds)==len(region)==800 and len(h2)==1600
    ident=[];optimal=[]
    for k,v in sorted(worlds.items()):
        m={e:metrics(v,e in ('placement','both'),e in ('retention','both')) for e in CHOICES[:-1]}
        j,w=m['none'][0],m['none'][3];J,W=m['placement'][0],m['placement'][3]
        assert 0<j<J<1
        star=F(1,2)+((W-w)/2-F(1,25))/(J-j)
        assert star==region[k]
        la=1-(1-J)/(4*(1-j));lb=j/J-F(1,4)
        assert lb<star<la
        for system,x,aU,aR,lam,target in [('A*',j,F(1),(1-J)/(1-j),la,'none'),('B*',J,j/J,F(1),lb,'placement')]:
            q=F(1,4);ell=F(4);vU=aU;vR=aR/4
            u=x*q*vU;b=(1-x)*q*vR
            assert ell*(u/x-b/(1-x))==ell*q*(vU-vR)==lam
            prior=h2[k,system];close(prior['unresolved_visible'],u);close(prior['resolved_visible'],b)
            p=payments(m,u=vU,v=vR)
            assert p['placement']-p['none']==(J-j)*(star-lam)
            assert p['none']-p['retention']==p['placement']-p['both']==F(1,25)
            assert p['none']>F(11,5)>p['decline']
            assert winner(p)=={target}
            if system=='B*':
                assert (x*2*q*vU/2,(1-x)*2*q*vR/2)==(u,b)
                assert payments(m,u=vU/2,v=vR/2,q=2*q)==p
            ident.append(dict(effective_class=k,system=system,ever_hire_exact=str(x),visible_unresolved_exact=str(u),visible_resolved_exact=str(b),loss_exact=str(ell),penalty_exact=str(lam),penalty_from_observables_exact=str(ell*(u/x-b/(1-x))),threshold_exact=str(star),choice=target))
        optimal.append(dict(effective_class=k,lambda_A_exact=str(la),threshold_exact=str(star),lambda_B_exact=str(lb),A_above_exact=str(la-star),B_below_exact=str(star-lb)))
    write(out,'identification.csv',ident);write(out,'matched-optimality.csv',optimal)
    opening={r['query_id']:r for r in read(ROOT/'evidence/III-M02/generated/II-M38-opening-metrics.csv')}
    joint=[]
    for query,label in [('d02:o01','deadline'),('d02:o02','ever_entry')]:
        row=opening[query];j,e,k,f=(F(row[s]) for s in ('J','E','K','FRESH'))
        if label=='deadline':
            assert j==e==f and k==0
            verdict='joint_attainable_by_J_minimizer'
        else:
            assert e-k-f>0
            verdict='joint_impossible_E_equals_K_plus_FRESH'
        joint.append(dict(query_id=query,policy=label,minimum_J=str(j),minimum_E=str(e),minimum_K=str(k),minimum_FRESH=str(f),E_minus_K_minus_FRESH_exact=str(e-k-f),conclusion=verdict))
    write(out,'opening-joint.csv',joint)
    caps=[]
    for M in (20,50,100):
        lo=min((F(40,60+i)-F(10+M-i,40+M-i),i) for i in range(M+1))
        hi=max((F(40+i,60+i)-F(10,40+M-i),i) for i in range(M+1))
        caps.append(dict(cap=M,min_group1_nonvisible=lo[1],min_group0_visible=M-lo[1],min_gap_exact=str(lo[0]),max_group1_visible=hi[1],max_group0_nonvisible=M-hi[1],max_gap_exact=str(hi[0])))
    write(out,'cap-allocations.csv',caps)
    assert len(ident)==1600 and len(optimal)==800
    print('PASS 1,600 exact linked-resolution penalty identities, 800 scaled invariances, 800 strict analytical choice certificates, two opening joint-minimum checks and three cap allocations')
    print('Margins A/B:',float(min(F(r['A_above_exact']) for r in optimal)),float(min(F(r['B_below_exact']) for r in optimal)))
    print('Caps',caps)
if __name__=='__main__':main(Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'closing')
