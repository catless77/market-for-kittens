"""M12 bounded referee-driven robustness and sensitivity checks, frozen model.
Exact probabilities and payoffs; separate comparison with original path enumerator.
"""
from pathlib import Path
from fractions import Fraction as F
import runpy,sys
from robustness import bank,CHOICES,close,write,read
if not __debug__:raise SystemExit('refuse optimized assertions')
ROOT=Path(__file__).resolve().parent
exact=runpy.run_path(str(ROOT/'exact-revision.py'))
metrics,payments,winner,lead=(exact[k] for k in ('exact_metrics','payments','winner','lead'))
def main(out):
    out.mkdir(exist_ok=True,parents=True)
    worlds,_=bank(exact=True)
    region={r['effective_class']:F(r['lambda_star_exact']) for r in read(ROOT/'editorial/parameter-region.csv')}
    assert len(worlds)==len(region)==800
    sys.path.insert(0,str(ROOT/'models'));import stress
    native={w.key:w for w in stress.WORLDS};assert native.keys()==worlds.keys()
    cfg=stress.Config()
    contract=stress.Contract('publication',12,2,0,2)
    laws=[];quality=[];n=0;worst=0.
    q=F(1,4);ell=F(4);s0=F(99,100);s1=F(1,100);delta=s0-s1
    pu=F(99,100);pr=F(1,4);a=F(9,10)
    z=lambda x:1-s0+delta*x
    def gross(e,J,W):
        return 3+W/2-(1-J)/2-F(1,10)-(int(e in ('placement','both'))+int(e in ('retention','both')))*F(1,25)
    for k,v in sorted(worlds.items()):
        m={e:metrics(v,e in ('placement','both'),e in ('retention','both')) for e in CHOICES[:-1]}
        j,w=m['none'][0],m['none'][3];J,W=m['placement'][0],m['placement'][3]
        star=F(1,2)+((W-w)/2-F(1,25))/(J-j);assert star==region[k]
        zj,zJ=z(j),z(J);assert 0<zj<zJ<1
        pathmetrics={e:stress.evaluate(native[k],e,contract,cfg) for e in CHOICES[:-1]}
        for e,r in pathmetrics.items():
            for col,val in zip(('J','E','K','paid_work','ever_stay'),m[e]):close(r[col],val)
        def correspondence(p,fb,target):
            nonlocal n,worst
            p_native={e:stress.profit(r,e,contract,cfg,fb) for e,r in pathmetrics.items()}
            p_native['decline']=0.
            assert stress.br(p_native)==(target,)
            for e in CHOICES:
                close(p_native[e],p[e]);worst=max(worst,abs(p_native[e]-float(p[e])));n+=1
        law=[]
        for system,x,au,ar,target in [('A',j,a,a*(1-zJ)/(1-zj),'none'),('B',J,a*zj/zJ,a,'placement')]:
            assert 0<au<1 and 0<ar<1 and 0<pu<1 and 0<pr<1
            vu,vr=au*pu,ar*pr
            U,R=q*z(x)*au,q*(1-z(x))*ar
            cells=(U*pu,U*(1-pu),R*pr,R*(1-pr),1-U-R)
            assert all(c>0 for c in cells) and sum(cells)==1
            law.append(cells)
            u,b=cells[0],cells[2]
            penalty=ell*q*delta*(vu-vr)
            recovered=ell*delta*(u/z(x)-b/(1-z(x)))
            deterministic=ell*(u/x-b/(1-x))
            assert recovered==penalty and deterministic!=penalty
            p={'decline':F(0)}
            for e,(je,_,_,we,_) in m.items():
                p[e]=gross(e,je,we)-ell*q*(z(je)*vu+(1-z(je))*vr)
            assert p['placement']-p['none']==(J-j)*(star-penalty)
            assert winner(p)=={target} and (penalty>star if system=='A' else penalty<star)
            fb=stress.Feedback('M12-interior',q0=float(q),q1=float(q),s0=float(s0),s1=float(s1),vu=float(vu),vr=float(vr),L=float(ell))
            correspondence(p,fb,target)
            laws.append(dict(effective_class=k,system=system,ever_hire_exact=str(x),unresolved_fraction_exact=str(z(x)),reach_U_exact=str(au),reach_R_exact=str(ar),unresolved_visible_exact=str(u),unresolved_hidden_exact=str(cells[1]),resolved_visible_exact=str(b),resolved_hidden_exact=str(cells[3]),no_submission_exact=str(cells[4]),penalty_exact=str(penalty),recovered_penalty_exact=str(recovered),incorrect_deterministic_penalty_exact=str(deterministic),threshold_exact=str(star),choice=target,winning_lead_exact=str(lead(p))))
        assert law[0]==law[1]
        baseline=payments(m);assert winner(baseline)=={'none'}
        for label,base,rho,target in [('placement_only',q,F(3,50),'placement'),('common',F(47,200),F(0),'none')]:
            p=payments(m,q=base,rho=rho);assert winner(p)=={target}
            if label=='common':assert ell*base*(1-F(1,4))==F(141,200)>star
            fb=stress.Feedback('M12-'+label,q0=float(base),q1=float(base),vr=.25,L=4.,pquality=float(rho))
            correspondence(p,fb,target)
            quality.append(dict(effective_class=k,scenario=label,nonplacement_q_exact=str(base),placement_q_exact=str(base*(1-rho)),baseline_choice='none',choice=target,winning_lead_exact=str(lead(p)),placement_profit_baseline_exact=str(baseline['placement'])))
    assert n==16000 and len(laws)==len(quality)==1600
    write(out,'interior-matched-law.csv',laws);write(out,'quality-scope.csv',quality)
    mincell=min(F(r[col]) for r in laws for col in ('unresolved_visible_exact','unresolved_hidden_exact','resolved_visible_exact','resolved_hidden_exact','no_submission_exact'))
    al=[r for r in laws if r['system']=='A'];bl=[r for r in laws if r['system']=='B']
    stats=[mincell,min(F(r['penalty_exact']) for r in al),max(F(r['penalty_exact']) for r in bl),min(F(r['winning_lead_exact']) for r in al),min(F(r['winning_lead_exact']) for r in bl),min(F(r['winning_lead_exact']) for r in quality if r['scenario']=='placement_only'),min(F(r['winning_lead_exact']) for r in quality if r['scenario']=='common'),min(F(r['placement_profit_baseline_exact']) for r in quality)]
    write(out,'summary.csv',[dict(metric=k,exact=str(x),rounded=f'{float(x):.8f}') for k,x in zip(('min_cell','min_lambda_A','max_lambda_B','min_lead_A','min_lead_B','min_lead_selective','min_lead_common','min_baseline_placement_profit'),stats)])
    print('PASS 800 strictly positive matched laws; 1,600 exact recovered penalties and rejected deterministic formulas; 1,600 exact quality-scope decisions; 16,000 original path-engine payoffs; maximum discrepancy',worst)
    print('Statistics:',*[f'{float(x):.8f}' for x in stats])
if __name__=='__main__':main(Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'release-checks')
