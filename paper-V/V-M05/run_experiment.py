#!/usr/bin/env python3
"""Execute only preregistered scenario grids and policy comparisons."""
from decision_model import *
from dataclasses import replace,asdict
from itertools import product
from pathlib import Path
import csv,json,sys,collections

def writecsv(p,rows):
    rows=list(rows)
    with p.open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
def writejson(p,x):p.write_text(json.dumps(x,indent=2,sort_keys=True,allow_nan=False)+'\n')

def snapshot(p,full=False):
    s=Solver(p);v=s.value();q=s.q(EMPTY);stop=max(s.stopq(EMPTY).values());test=s.one_trial_then_stop()
    n=Solver(p,no_info=True);nvalue=n.value()
    b1=Solver(p,banned=('TRIAL',));b2=Solver(p,banned=('MENTOR',))
    # No-info policy feasible under actual full model and tower expectation.
    nv=eval_policy(s,n.action)
    assert abs(nv-nvalue)<1e-9 and v+TOL>=nvalue and v+TOL>=stop
    assert v+TOL>=b1.value() and v+TOL>=b2.value()
    if test is not None:assert v+TOL>=test
    a=s.action();cl=s.classification()
    res=dict(**asdict(p),best_action=a,classification=cl,adaptive=v,best_immediate=stop,one_trial_stop=test,
             no_info=nvalue,adaptive_premium=v-nvalue,option_value_trial=v-b1.value(),option_value_mentor=v-b2.value(),
             gain_over_immediate=v-stop,first_action_margin=(max(z for a,z in q.items() if a in CONT)-stop) if any(a in CONT for a in q) else None)
    if full:
        ev=eval_policy(s,s.action,path_summary=True);assert abs(ev['value']-v)<1e-9
        plan=[];c=EMPTY
        while True:
            na=n.action(c);plan.append(na)
            if na in STOP:break
            c=next_counts(c,CONT.index(na),True)
        branch={}
        if 'TRIAL' in q:
            for y in (True,False):
                pr,b=posterior(s.prior,s.probs['TRIAL'],y)
                if pr:
                    cc=next_counts(EMPTY,0,y);branch['positive' if y else 'negative']=dict(probability=pr,posterior=list(b),p_T=b[2]+b[3],p_S=b[1]+b[3],next_action=s.action(cc),best_stop=s.stopaction(cc),continuation_value=s.value(cc),remaining_tokens=s.state(cc)[1])
        res.update(prior=list(s.prior),outside_absolute_utility=p.o*annuity(p,0),root_q=q,optimal_action_set=list(s.option_set()),policy_path_summary=ev,open_loop_plan=plan,trial_branches=branch)
    for x in (s,n,b1,b2):x.clear()
    return res

def grid_settings(envelope):
    if envelope=='broad':return product((.95,1.18,1.4),(.5,1.5),(-.15,.15),(.5,1.))
    return product((1.10,1.26),(.8,1.2),(-.06,.06),(.7,1.))
def robust_class(rows):
    a=set(r['classification'] for r in rows)
    return 'ROBUST_'+next(iter(a)) if len(a)==1 and next(iter(a)) in ('TRY','REDIRECT','COMMIT') else 'SENSITIVE'
def aggregate_group(rows):
    cs=collections.Counter(r['classification'] for r in rows)
    return dict(n_scenarios=len(rows),robust_class=robust_class(rows),try_count=cs['TRY'],redirect_count=cs['REDIRECT'],commit_count=cs['COMMIT'],mixed_count=cs['MIXED'],
      min_value=min(r['adaptive'] for r in rows),max_value=max(r['adaptive'] for r in rows),
      min_try_margin=min(r['first_action_margin'] for r in rows),max_try_margin=max(r['first_action_margin'] for r in rows),
      min_gain_over_immediate=min(r['gain_over_immediate'] for r in rows),max_gain_over_immediate=max(r['gain_over_immediate'] for r in rows))
def main(out):
    out.mkdir(exist_ok=True,parents=True);p=Params()
    # Analytic grid and boundary witnesses
    one=[one_shot(i/20,4,2,.5+d/2,.5-d/2,c,.97) for i,d,c in product(range(21),(0,.2,.4,.6,.8,1),(0,.1,.3,.6,1))]
    writecsv(out/'one-shot-grid.csv',one)
    analytic=dict(p_star=1/3,q_high=.8,q_low=.2,p_lower=2*.2/(4*.8+2*.2),p_upper=2*.8/(4*.2+2*.8),peak_gross_evsi=4*2/(4+2)*.6,
                  cheap=one_shot(1/3,4,2,.8,.2,.1,.97),expensive=one_shot(1/3,4,2,.8,.2,1,.97),
                  grid_counts=dict(collections.Counter(r['decision'] for r in one)))
    writejson(out/'one-shot-summary.json',analytic)
    ref=snapshot(p,True);writejson(out/'reference.json',ref)
    hb=[snapshot(replace(p,H=H,B=B)) for H,B in product(range(5),range(1,8))]
    writecsv(out/'horizon-budget.csv',hb)
    for B in range(1,8):
        v=[r['adaptive'] for r in hb if r['B']==B];assert all(x<=y+TOL for x,y in zip(v,v[1:]))
    for H in range(5):
        v=[r['adaptive'] for r in hb if r['H']==H];assert all(x<=y+TOL for x,y in zip(v,v[1:]))
    oats={
      'p_T':(.05,.25,.5,.75,.95),'p_S':(.05,.25,.5,.75,.95),'cost_scale':(.5,1,1.5,2),
      'o':(.95,1.18,1.4),'market':(-.15,0,.15),'reliability':(0,.5,1),
      'mentor_info':(0,.5,1),'w':(-.6,0,.6),'beta':(.85,.97,1)}
    oo=[dict(parameter=k,level=z,**snapshot(replace(p,**{k:z}))) for k,v in oats.items() for z in v]
    writecsv(out/'one-at-a-time.csv',oo)
    rows=[];maps=[];conditional=[];witness={}
    # Deterministic complete grid; select first strict-try witness that has positive
    # adaptive premium, and first strict redirect, not a replacement reference.
    for envelope in ('broad','local'):
        for i,j in product(range(10),repeat=2):
            u,v=(2*i+1)/20,(2*j+1)/20
            here=[]
            for o,c,m,r in grid_settings(envelope):
                par=replace(p,p_T=u,p_S=v,o=o,cost_scale=c,market=m,reliability=r)
                s=Solver(par);q=s.q(EMPTY);st=max(s.stopq(EMPTY).values());a=s.action()
                row=dict(envelope=envelope,p_T=u,p_S=v,o=o,cost_scale=c,market=m,reliability=r,
                         best_action=a,classification=s.classification(),adaptive=s.value(),
                         gain_over_immediate=s.value()-st,first_action_margin=max(q[a] for a in CONT if a in q)-st)
                assert row['gain_over_immediate']>=-TOL
                here.append(row);rows.append(row)
                for k,cond in [('first_strict_try_info',row['classification']=='TRY'),('first_strict_redirect',row['classification']=='REDIRECT'),('first_strict_trial_info',row['classification']=='TRY' and a=='TRIAL')]:
                    if k not in witness and cond:
                        f=snapshot(par,True)
                        if k=='first_strict_redirect' or f['adaptive_premium']>TOL:witness[k]=f
                s.clear()
            maps.append(dict(envelope=envelope,p_T=u,p_S=v,**aggregate_group(here)))
            if envelope=='broad':
                for o in (.95,1.18,1.4):conditional.append(dict(p_T=u,p_S=v,o=o,**aggregate_group([r for r in here if r['o']==o])))
        print(f'PASS {envelope} grid: {sum(r["envelope"]==envelope for r in rows)} scenarios',flush=True)
    writecsv(out/'scenario-grid.csv',rows);writecsv(out/'robust-map.csv',maps);writecsv(out/'conditional-outside-map.csv',conditional)
    peak=max(rows,key=lambda r:r['gain_over_immediate'])
    witness['largest_grid_gain']=snapshot(replace(p,**{k:peak[k] for k in ('p_T','p_S','o','cost_scale','market','reliability')}),True)
    writejson(out/'witnesses.json',witness)
    s=Solver(p);n=Solver(p,no_info=True)
    policies={'central_adaptive':s.action,'central_no_info':n.action,'central_one_trial':trial_stop_policy(s),
              'redirect':constant_policy('REDIRECT'),'direct_tech':constant_policy('DIRECT_TECH'),'direct_adj':constant_policy('DIRECT_ADJ')}
    stress=[]
    for o,c,m,r in grid_settings('broad'):
        act=Solver(replace(p,o=o,cost_scale=c,market=m,reliability=r));oracle=act.value()
        for name,policy in policies.items():
            val=eval_policy(act,policy);assert val<=oracle+TOL
            stress.append(dict(o=o,cost_scale=c,market=m,reliability=r,policy=name,value=val,oracle=oracle,regret=max(0.,oracle-val)))
        act.clear()
    writecsv(out/'policy-stress.csv',stress)
    summary=[]
    for name in policies:
        q=[r for r in stress if r['policy']==name]
        summary.append(dict(policy=name,n_scenarios=len(q),max_regret=max(r['regret'] for r in q),
          mean_regret=meanv([r['regret'] for r in q]),worst_value=min(r['value'] for r in q),mean_value=meanv([r['value'] for r in q])))
    writecsv(out/'policy-stress-summary.csv',summary)
    totals={k:dict(collections.Counter(r['robust_class'] for r in maps if r['envelope']==k)) for k in ('broad','local')}
    byoutside={str(o):dict(collections.Counter(r['robust_class'] for r in conditional if r['o']==o)) for o in (.95,1.18,1.4)}
    sums=dict(one_shot_scenarios=len(one),horizon_budget_scenarios=len(hb),one_at_a_time_scenarios=len(oo),
              grid_scenarios=len(rows),grid_root_action_counts={k:dict(collections.Counter(r['best_action'] for r in rows if r['envelope']==k)) for k in ('broad','local')},
              robust_prior_cells=totals,conditional_outside_cells=byoutside,policy_stress_evaluations=len(stress),
              empirical_calibration=False)
    writejson(out/'experiment-summary.json',sums);print(json.dumps(sums,indent=2),flush=True)
    s.clear();n.clear()
def meanv(xs):return math.fsum(xs)/len(xs)
if __name__=='__main__':main(Path(sys.argv[1]))
