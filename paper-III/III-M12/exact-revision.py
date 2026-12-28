"""M09 exact arithmetic and executable correspondence on the frozen input bank.
All fractions describe stipulated finite model classes, not empirical frequencies.
"""
from fractions import Fraction as F
from math import comb
from collections import Counter
import csv,sys
from pathlib import Path
from robustness import bank,close,write,CHOICES
if not __debug__:raise SystemExit('refuse optimized assertions')
ROOT=Path(__file__).resolve().parent
def read(p):
    with p.open() as f:return list(csv.DictReader(f))

def exact_metrics(x,p,r):
    h,f,y,g,s=x
    # Alternative closed formulas to the six-path enumeration in robustness.py.
    h=h+p*F(3,20)*(1-h-f);y=y+p*F(3,20)*(1-y-g)
    s=s+r*(1-s)/2
    return 1-(1-h)*(1-y),h*s*s+(1-h*s)*y,h*s*s,h,h*s

def payments(metrics,loss=F(4),rho=F(0),u=F(1),v=F(1,4),q=F(1,4)):
    out={'decline':F(0)}
    for e,m in metrics.items():
        p=e in ('placement','both');r=e in ('retention','both');J,E,K,W,S=m
        # Deposit, first-paid-work fee, no-hire refund, overhead and effort.
        gross=3+W/2-(1-J)/2-F(1,10)-(int(p)+int(r))*F(1,25)
        adverse=q*(1-rho*p)
        vis=adverse*(J*u+(1-J)*v)
        out[e]=gross-loss*vis
    return out

def winner(pay):
    top=max(pay.values())
    return {e for e,v in pay.items() if v==top}
def lead(pay):
    a=sorted(pay.values())
    return a[-1]-a[-2]

def main(dest):
    worlds,_=bank(exact=True)
    data={r['effective_class']:r for r in read(dest/'M08-class-results.csv')}
    assert worlds.keys()==data.keys() and len(worlds)==800
    # Original frozen executable, including its decline option.
    sys.path.insert(0,str(ROOT/'models'));import stress
    engine={w.key:w for w in stress.WORLDS}
    assert engine.keys()==worlds.keys()
    cfg=stress.Config()
    contract=stress.Contract('publication',12,2,0,2)
    exits=[];h2=[];missing=[];old_count=0;counts=Counter()
    # Conditional on positive denominators, unresolved visibility is 1 and
    # the number K of visible resolved submissions is binomial(r, 1/4).
    # Verify the moment on small finite censuses explicitly.
    for r in range(1,33):
        law=[(1-F(k,r),comb(r,k)*F(1,4)**k*F(3,4)**(r-k)) for k in range(r+1)]
        assert sum(p for gap,p in law)==1
        assert sum(gap*p for gap,p in law)==F(3,4)
        if r==1:
            assert dict(law)=={F(1):F(3,4),F(0):F(1,4)}
            assert all(gap!=F(3,4) for gap,p in law)
    for k,x in worlds.items():
        m={e:exact_metrics(x,e in ('placement','both'),e in ('retention','both')) for e in CHOICES[:-1]}
        j,w=m['none'][0],m['none'][3];J=m['placement'][0]
        dj=J-j;dw=m['placement'][3]-w;assert 0<j<J<1 and dw>0
        old=(F(12,5)+j/2)/((1+3*j)/16)
        correct=(F(12,5)+(j+w)/2)/((1+3*j)/16)
        other=((dj+dw)/2-F(1,25))/(F(3,16)*dj)
        qtie=-(dw/2-dj/4-F(1,25))/(F(1,4)+F(3,4)*J)
        assert correct>old>other>0
        for field,value in [('exit_tie',correct),('loss_tie',other),('quality_tie',qtie)]:
            close(data[k][field],value)
        eps=F(1,100000)
        # Exact ties and both sides, across all five alternatives.
        for loss,target,left,right in [(other,{'none','placement'},{'placement'},{'none'}),(correct,{'none','decline'},{'none'},{'decline'})]:
            assert winner(payments(m,loss))==target
            assert winner(payments(m,loss-eps))==left
            assert winner(payments(m,loss+eps))==right
        assert winner(payments(m,rho=qtie))=={'none','placement'}
        assert winner(payments(m,rho=qtie-eps))=={'none'}
        assert winner(payments(m,rho=qtie+eps))=={'placement'}
        assert payments(m,old)['none']==w/2
        assert winner(payments(m,F(17)))=={'none'}
        old_count+=old<17
        def native(loss,quality=0,u=1,v=.25,q=.25):
            return stress.highcash(engine[k],contract,cfg,stress.Feedback('M08',q0=float(q),q1=float(q),vu=float(u),vr=float(v),L=float(loss),pquality=float(quality)))
        # Native level/profit zero independently recovered from two runs.
        p0=native(0)[1]['none'];p1=native(1)[1]['none'];zero=p0/(p0-p1)
        close(zero,correct)
        for loss in (other-eps,other,other+eps,correct-eps,correct,correct+eps,F(17)):
            expected=payments(m,loss);_,actual,best=native(loss)
            assert set(best)==winner(expected),(k,loss,best,winner(expected))
            for e in CHOICES:close(actual[e],expected[e])
            counts['native_loss']+=1
        for rho in (qtie-eps,qtie,qtie+eps):
            expected=payments(m,rho=rho);_,actual,best=native(4,quality=rho)
            assert set(best)==winner(expected)
            for e in CHOICES:close(actual[e],expected[e])
            counts['native_quality']+=1
        exits.append(dict(effective_class=k,J_none=float(j),P_work_none=float(w),exit_tie_M07=float(old),exit_tie_M08=float(correct),correction=float(correct-old),profit_at_M07_exit=float(w/2),M07_rule_at_loss_17='decline' if old<17 else 'none',actual_at_loss_17='none'))
        # Schedules fixed before choice, applied to all effort options.
        # Conditional visibility of each eligible adverse submission: (1,1/4).
        # U share after hire, R share after no hire, per linked baseline.
        q=F(1,4)
        law=[];omitted=[];pooled=[]
        for system,u,r,actual,target in [('A*',F(1),(1-J)/(1-j),j,'none'),('B*',j/J,F(1),J,'placement')]:
            assert 0<u<=1 and 0<r<=1
            reach=(q*actual*u,q*(1-actual)*r)
            assert reach==(q*j,q*(1-J))
            # Complete per-learner distribution for H2 counts, incl. no submission.
            mass=(reach[0],F(0),reach[1]/4,3*reach[1]/4,1-sum(reach))
            assert all(a>=0 for a in mass) and sum(mass)==1
            law.append(mass)
            unsubmitted=(q*actual*(1-u),q*(1-actual)*(1-r))
            assert sum(unsubmitted)==q*(J-j)==q-sum(reach)
            omitted.append(unsubmitted)
            pooled.append((mass[0]+mass[2])/q)
            pay=payments(m,u=u,v=r/4);assert winner(pay)=={target} and lead(pay)>0
            _,p,b=native(4,u=u,v=r/4)
            assert b==(target,)
            for e in CHOICES:close(pay[e],p[e])
            counts['H2_native']+=1
            h2.append(dict(effective_class=k,system=system,reach_unresolved=float(u),reach_resolved=float(r),chosen_effort=target,unresolved_visible=float(mass[0]),unresolved_hidden=float(mass[1]),resolved_visible=float(mass[2]),resolved_hidden=float(mass[3]),no_submission=float(mass[4]),submission_probability=float(sum(reach)),H2_gap_conditional_expectation=.75,winning_margin=float(lead(pay))))
        assert law[0]==law[1]
        assert omitted==[(0,q*(J-j)),(q*(J-j),0)]
        assert pooled[0]==pooled[1]
        # Missing-total identification needs q. In B* double adverse
        # incidence and halve reach in both groups, fixed before choice.
        # All existing q * visibility terms and every effort payoff stay equal.
        u=j/J;r=F(1)
        q2=2*q;u2=u/2;r2=r/2
        assert 0<q2<=1 and 0<u2<=1 and 0<r2<=1
        reach2=(q2*J*u2,q2*(1-J)*r2)
        mass2=(reach2[0],F(0),reach2[1]/4,3*reach2[1]/4,1-sum(reach2))
        assert mass2==law[1]
        base_pay=payments(m,u=u,v=r/4,q=q)
        alternative=payments(m,u=u2,v=r2/4,q=q2)
        assert base_pay==alternative and winner(alternative)=={'placement'}
        _,native_scaled,best=native(4,u=u2,v=r2/4,q=q2)
        assert best==('placement',)
        for e in CHOICES:close(native_scaled[e],alternative[e])
        counts['missing_total_native']+=1
        missing2=q2-sum(reach2)
        assert missing2-sum(omitted[1])==F(1,4)
        missing.append(dict(effective_class=k,adverse_probability_A_B=float(q),submission_probability=float(sum(reach2)),missing_probability_A=float(sum(omitted[0])),missing_probability_B=float(sum(omitted[1])),missing_unresolved_A=float(omitted[0][0]),missing_resolved_A=float(omitted[0][1]),missing_unresolved_B=float(omitted[1][0]),missing_resolved_B=float(omitted[1][1]),pooled_adverse_visibility_A_B=float(pooled[0]),scaled_B_adverse_probability=float(q2),scaled_B_missing_probability=float(missing2),missing_probability_increase=.25,scaled_B_choice='placement'))
    assert old_count==20
    assert counts=={'native_loss':5600,'native_quality':2400,'H2_native':1600,'missing_total_native':800}
    assert min(x['exit_tie_M08'] for x in exits)>17
    write(dest,'M08-exit-comparison.csv',exits)
    write(dest,'M09-h2-matched-law.csv',h2)
    write(dest,'M09-h2-missing-mass.csv',missing)
    print('PASS 2,400 exact ties with both sides; 8,000 native boundary/side/loss-17 calls; 800 independently recovered exit zeros')
    print('PASS 1,600 exact H2 schedule choices and matching native decisions; 800 identical H2 count laws')
    print('PASS 32 finite-census binomial expectations; 800 fixed-q missing-mass equalities/group differences; 800 scaled-q identical count laws and all-choice payoff equalities, native correspondence')
    print('Fixed-q missing range:',min(x['missing_probability_A'] for x in missing),max(x['missing_probability_A'] for x in missing),'scaled increase: 0.25')
    print('Corrected exits:',min(x['exit_tie_M08'] for x in exits),max(x['exit_tie_M08'] for x in exits),'legacy errors at 17:',old_count)
    for system in ('A*','B*'):
        print(system,'minimum winning margin',min(r['winning_margin'] for r in h2 if r['system']==system))
if __name__=='__main__':main(Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/'generated')
