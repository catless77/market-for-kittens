"""Semantic witnesses for the M07 extensions (not a substitute for full audit)."""
from fractions import Fraction as Q
from pathlib import Path
from dataclasses import replace
from itertools import product
import json
from kernel import *
import experiment as e
count=0
def check(ok,label):
    global count
    if not ok:raise AssertionError(label)
    count+=1
def reject(fn,label):
    try:fn()
    except (AssertionError,ValueError):check(True,label)
    else:check(False,label)

def schedules():
    library=catalogue();cfg=json.loads((HERE/"inputs/catalogue.json").read_text())["schedules"]
    check(set(library)==set(cfg),"catalogue census")
    for name,mon in library.items():
        check(vars(mon)=={k:Q(v) for k,v in cfg[name].items()},"exact monitor declaration")
        ctx=x.CONTEXTS[0];w0=x.world(ctx);w=world(ctx,mon)
        check(w.base==w0.base and w.contracts==w0.contracts and w.contract==w0.contract and w.enabled==w0.enabled,"physical and contract invariance")
        check(w.monitors["reviewed"]==mon,"monitor applied")
        check(all(w.monitors[k]==w0.monitors[k] for k in w0.monitors if k!="reviewed"),"other monitors frozen")
        check(x.M["reviewed"]==library["reviewed"],"no predecessor mutation")
    check(library["careful_review"].confirm_false<library["reviewed"].confirm_false,"careful review changes false confirmation")
    check(library["precision_review"].false_signal<library["careful_review"].false_signal,"precision changes false signal")
    check(library["low_burden"].sensitivity<library["reviewed"].sensitivity,"low burden changes sensitivity")
    # Independent exact comparison on the alternate kernel.
    w=world(x.CONTEXTS[0],library["precision_review"])
    for a,b in (("cooperate","harm"),("cooperate","cooperate")):
        z=x.evaluate_moments(w,3,(a,b))
        check(z.base==x.x.evaluate(w,3,rules=(a,b)),"alternate kernel direct parity")
        check(z.exposure==z.raw_a+z.raw_b==z.credit_a+z.credit_b,"expected reward conservation")
        base=row(x.CONTEXTS[0],a,b,z,x.fallback(x.CONTEXTS[0]))
        for q,c,t in product(map(Q,(0,"3/4",1)),map(Q,(1,"3/2")),map(Q,(0,"1/10"))):
            check(gameprofile(base,q,c,t)==x.profile(z,q,c,t),"exported moment payoff parity under shocks")
    # No-program reference does not depend on monitor.
    def outside(w):
        a,b,p=x.x.evaluate(replace(w,enabled=False,base=replace(w.base,enabled=False)),3)
        return a["net_U"],p["net_primary_firm"],p["net_joint"]
    check(outside(w)==x.fallback(x.CONTEXTS[0]),"same outside option")

def ledger():
    z=next(z for z in baseline() if z["A_rule"]=="cooperate" and z["B_rule"]=="harm")
    q,c,t,p=map(Q,("3/4","3/2","1/10","2/5"))
    v=lambda k:Q(z[k])
    g=gameprofile(z,q,c,t)
    for worker,slot,raw,cred in ((g.a,"A","raw_A","credit_A"),(g.b,"B","raw_B","credit_B")):
        check(worker.at(p)==v("worker_"+slot+"_before_bonus")+p*((1-q)*v(raw)+q*v(cred))+t*v("team_output")/2,"actual worker payoff")
    check(g.firm.at(p)==v("firm_before_bonus")-(c-1)*v("monitor_review_cost")-p*v("eligible_discounted_slots")-t*v("team_output"),"firm ledger")
    check(g.joint.at(p)==v("joint_nominal")-(c-1)*v("monitor_review_cost"),"joint ledger")
    check(g.harm==bool(int(z["harm"])) and g.productive==bool(int(z["productive"])) and g.false==v("expected_false_victims") and g.cooperative==bool(int(z["mutual_cooperation"])),"screen flags")
    check(gameprofile(z,Q(1),c,t).a!=gameprofile(z,Q(0),c,t).a,"attribution distinct")
    check(gameprofile(z,q,c,t).a==gameprofile(z,q,Q(1),t).a,"cost-only changes firm, joint not worker")
    reject(lambda:gameprofile({**z,"raw_A":str(v("raw_A")+1)},q,c,t),"invalid moment rejected")
    reject(lambda:gameprofile(z,Q(2),c,t),"invalid attribution rejected")

def geometry():
    I=r.Interval
    check(e.intervals([I(Q(0),Q(1,2),True,False),I(Q(1,2),Q(1),False,True)])==[I(Q(0),Q(1,2),True,False),I(Q(1,2),Q(1),False,True)],"do not fill missing singleton")
    check(e.intervals([I(Q(0),Q(1,2),True,False),I(Q(1,2),Q(1,2)),I(Q(1,2),Q(1),False,True)])==[I(Q(0),Q(1))],"singleton joins intervals")
    check(e.intervals([I(Q(0),Q(1,2)),I(Q(3,4),Q(1))])==[I(Q(0),Q(1,2)),I(Q(3,4),Q(1))],"do not fill positive gap")
    check(e.union_string([I(Q(0),Q(1,2),False,True),I(Q(3,4),Q(3,4))])=="(0,1/2];[3/4,3/4]","exact endpoints in display")
    check(e.width([I(Q(0),Q(1,2),False,True),I(Q(3,4),Q(3,4))])==Q(1,2),"measure excludes singleton width")
    check(e.result_status(3,True,3)=="COMMON_FEASIBLE","common success")
    check(e.result_status(3,False,2)=="SOME_SCENARIO_NOT_ADMITTED","individual failure")
    check(e.result_status(3,False,3)=="COMMON_ONLY_NONADMISSION","joint-only failure")

if __name__=="__main__":
    schedules();ledger();geometry();print("PASS",count,"M07 semantic assertions")
