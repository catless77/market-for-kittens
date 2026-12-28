#!/usr/bin/env python3
"""Generate only constructed numerical results. No public dashboard inputs."""
from model import *
from dataclasses import replace
from itertools import product
import sys
def write(dest,name,rows):
    rows=list(rows);assert rows
    fields=list(dict.fromkeys(k for r in rows for k in r))
    with (dest/name).open("w",newline="") as f:
        w=csv.DictWriter(f,fieldnames=fields,lineterminator="\n");w.writeheader();w.writerows(rows)
def summary(a):
    return {"status":a["status"],"best_responses":"|".join(a.get("br",())),
        **{k:v for k,v in a.items() if k.startswith(("min_","max_"))},
        **{f"profit_{e}":p for e,p in a.get("values",{}).items()}}
def generate(dest):
    dest=Path(dest);dest.mkdir(parents=True,exist_ok=True)
    base=[]
    for H in (3,5):
        cfg=Scenario(H)
        for w in WORLD_SET[H]:
            for p in ("ledger","stop"):
                a=evaluate(w,p,"none",SELF,cfg)
                base.append(dict(H=H,world=w,policy=p,**a))
    write(dest,"baseline-worlds.csv",base)
    # Named examples with exact same contract nominal fee, different trigger.
    t=[]
    for H,trigger in product((3,5),("first_work","first_stay")):
        cfg=Scenario(H,cash=20,reserve=0)
        c=Contract("trigger",4,4,0,trigger)
        a=contract_evaluation("ledger",c,cfg)
        for e,v in a["by"].items():
            for r in v:t.append(dict(H=H,trigger=trigger,best_response=int(e in a["br"]),**r))
    write(dest,"trigger-worlds.csv",t)
    # Uniform constructed weights; full table of distinct incentive settings.
    grid=[]
    for pc,rc,trigger,fee,refund in product((.02,.04,.08,.12),(.01,.04,.08),
        ("first_work","first_stay"),(0,2,4),(0,2,4)):
        cfg=Scenario(5,cash=20,reserve=0,placement_cost=pc,retention_cost=rc)
        c=Contract("grid",4,fee,refund,trigger)
        grid.append(dict(placement_cost=pc,retention_cost=rc,trigger=trigger,
            deposit=1,fee=fee/Q,refund=refund/Q,**summary(contract_evaluation("ledger",c,cfg))))
    write(dest,"effort-grid.csv",grid)
    # Fixed rule with fully specified fallback, reserve=1 distinct from D.
    liq=[];menus=[]
    for cash,dp,rf,trigger in product((12,16,20,24),(0,2,4,6,8),(False,True),("first_work","first_stay")):
        r=dp if rf else 0
        if dp==0 and rf:continue
        cfg=Scenario(5,cash=cash,reserve=4)
        c=Contract("mentor",dp,4,r,trigger)
        props=dict(initial_cash=cash/Q,deposit=dp/Q,fee=1,refund=r/Q,trigger=trigger,reserve=1)
        liq.append(dict(**props,**summary(contract_evaluation("ledger",c,cfg))))
        for objective in ("J","E"):
            result=learner_menu(c,cfg,objective)
            if result is None:
                menus.append(dict(**props,objective=objective,status="NO_FEASIBLE_MENU"))
                continue
            chosen,_=result
            n,p,a=chosen
            menus.append(dict(**props,objective=objective,chosen=n,policy=p,**summary(a)))
    write(dest,"liquidity-grid.csv",liq);write(dest,"learner-menu-grid.csv",menus)
    # High initial cash, fixed rule, refund and a separate adverse-feedback
    # event. These regimes are assumptions, not allegations about a platform.
    pub=[]
    for loss,resvis in product(range(9),(1.,.25)):
        cfg=Scenario(5,cash=32,reserve=0,reputation_loss=float(loss),resolved_visibility=resvis)
        c=Contract("publication",12,2,2)
        a=contract_evaluation("ledger",c,cfg)
        pub.append(dict(reputation_loss=loss,resolved_visibility=resvis,unresolved_visibility=1.,
            initial_cash=8,deposit=3,fee=.5,refund=.5,adverse_probability=.25,
            effective_refund_incentive=.5-loss*.25*(1-resvis),**summary(a)))
    write(dest,"publication-sensitivity.csv",pub)
    cfg=Scenario(5,cash=32,reserve=0,resolved_visibility=.25)
    c=Contract("publication",12,2,2)
    a=contract_evaluation("ledger",c,cfg)
    dj=mean(a["by"]["placement"],"J")-mean(a["by"]["none"],"J")
    dp=mean(a["by"]["placement"],"paid_trigger")-mean(a["by"]["none"],"paid_trigger")
    numerator=.5*dp+.5*dj-cfg.placement_cost
    denominator=cfg.adverse*(1-cfg.resolved_visibility)*dj
    threshold=numerator/denominator
    write(dest,"publication-breakpoint.csv",[dict(delta_J=dj,delta_trigger=dp,
        numerator=numerator,denominator=denominator,reputation_loss_tie=threshold,
        **summary(contract_evaluation("ledger",c,replace(cfg,reputation_loss=threshold))))])
    write(dest,"empirical-status.csv",[dict(question=k,status="EMPIRICAL_IDENTIFICATION_BLOCKED",admitted_cohort_tables=0) for k in ("H1","H2","contract_effects","provider_effort","publication_mechanism")])
if __name__=="__main__":
    generate(sys.argv[1] if len(sys.argv)>1 else ROOT/"generated")
