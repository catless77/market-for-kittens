#!/usr/bin/env python3
"""Independent small-tree oracle. Does not use model action/transition/ledger."""
import csv,math
from itertools import product
from pathlib import Path
from dataclasses import replace
import model as m
BASE=Path(__file__).resolve().parent
def read(name,where="generated"):
    with (BASE/where/name).open(newline="") as f:return list(csv.DictReader(f))
def close(a,b,tol=1e-10):assert abs(a-b)<=tol,(a,b)
def check(pred,*msg):assert pred,msg
# Independent prefix interpreter reconstructs all states from action/outcome
# text, using a distinct cash/reward calculation, not m.advance or m.action.
def interpret(prefix,w,e,c,cfg):
    cash=cfg.cash-c.deposit;low=cash;state="U";ready=False;first=0
    worked=False;retained=False;paid=0;career=0;distressed=False;reward=0.;mass=1.
    for i,step in enumerate(prefix,1):
        a,b=step.split(":");inc=0;rw=0.;p=1.
        if a in ("basic","evidence"):
            assert state=="U" and cash>=(4 if a=="basic" else 8) and (a!="evidence" or ready)
            h0,f,_,_=m.KERNEL[w,min(i,4),"L",a]
            h=.65*h0
            if e in ("placement","both"):h=(1-cfg.placement_lift)*h+cfg.placement_lift*(1-f)
            p={"hire":h,"flag":f,"reject":1-f-h}[b]
            inc=-4 if a=="basic" else -8
            rw=-.02 if a=="basic" else -.17
            if b=="flag":rw-=.45
            if b=="hire":
                state="E";first=first or i
        elif a=="work":
            assert state=="E"
            r=.56
            if e in ("retention","both"):r=1-(1-r)*(1-cfg.retention_lift)
            p=r if b=="stay" else 1-r
            assert b in ("stay","separate")
            inc=4;rw=1 if b=="stay" else .82
            state="E" if b=="stay" else "U"
            if c.trigger=="first_work" and not worked:paid+=c.fee;inc-=c.fee
            if c.trigger=="first_stay" and b=="stay" and not retained:paid+=c.fee;inc-=c.fee
            worked=True;retained=retained or b=="stay"
        elif a=="bridge":
            assert state=="U" and cash>=4 and b=="bridge"
            inc=cfg.bridge;rw=.12
        elif a=="build":
            assert state=="U" and cash>=4 and not ready and b=="ready"
            ready=True;inc=-4;rw=-.08
        elif a=="stop":
            assert state=="U" and cash>=4 and b=="exit"
            state="O";inc=-4;rw=.08
        elif a=="outside":
            assert state=="O" and b=="outside";inc=4;rw=.18
        elif a=="default":
            assert state=="U" and cash<4 and b=="distress";state="X";rw=-.55;distressed=True
        elif a=="distress":
            assert state=="X" and b=="distress";rw=-.22
        else:raise AssertionError(a)
        cash+=inc;low=min(low,cash);assert cash>=0
        career+=state=="E";mass*=p;reward+=.85**(i-1)*rw
    return dict(cash=cash,low=low,state=state,first=first,ready=ready,work=worked,
        stay=retained,paid=paid,career=career,distressed=distressed,reward=reward,mass=mass)
def oracle(w,policy,e,c,cfg):
    leaves={}
    def dfs(pref):
        o=interpret(pref,w,e,c,cfg);t=len(pref)+1
        if t>cfg.horizon:
            if o["mass"]<=0:return
            J=int(o["first"]!=0);E=int(o["state"]=="E")
            K=int(pref[-1]=="work:stay");r=0 if J else c.refund
            trigger=o["work"] if c.trigger=="first_work" else o["stay"]
            term={"X":-.30,"O":.10}.get(o["state"],1.15*E+.06*o["ready"])
            a=dict(J=J,E=E,K=K,FRESH=E-K,C=o["career"]/cfg.horizon,
                T=(cfg.horizon+1-o["first"])/cfg.horizon if J else 0.,
                U_career=o["reward"]+.85**cfg.horizon*term,D=int(o["distressed"]),B=int(o["low"]<cfg.reserve),
                paid_trigger=int(trigger),paid_work=int(o["work"]),ever_stay=int(o["stay"]),
                refund_paid=r/4,fee_paid=o["paid"]/4,final_cash=(o["cash"]+r)/4,
                mentor_transfer=(c.deposit+o["paid"]-r)/4)
            leaves[pref]=(o["mass"],a,o)
            return
        z=o["state"];cash=o["cash"];ready=o["ready"]
        if z=="E": act="work"
        elif z=="O":act="outside"
        elif z=="X":act="distress"
        else:
            if policy in ("ledger","late_evidence"):
                act={1:"bridge",2:"build",3:"bridge" if policy=="late_evidence" else "evidence",4:"bridge",5:"evidence"}[t]
            elif policy=="basic":act="basic"
            elif policy=="bridge_basic":act="bridge" if t==1 or (t<5 and cash<8) else "basic"
            elif policy=="stop":act="stop"
            else:raise AssertionError(policy)
            if cash<4:act="default"
            elif act=="evidence" and (cash<8 or not ready):act="bridge"
            elif act=="build" and ready:act="bridge"
        labels={"work":("stay","separate"),"basic":("hire","flag","reject"),"evidence":("hire","flag","reject"),"stop":("exit",),"outside":("outside",),"build":("ready",),"bridge":("bridge",),"default":("distress",),"distress":("distress",)}[act]
        for label in labels:dfs(pref+(act+":"+label,))
    dfs(())
    close(sum(v[0] for v in leaves.values()),1.)
    return leaves
tests=0;leaf_count=0
def check_eval(w,p,e,c,cfg):
    global tests,leaf_count
    ref=oracle(w,p,e,c,cfg)
    actual=m.paths(w,p,e,c,cfg)
    check(set(ref)=={s.path for _,s in actual},"leaf set mismatch")
    aa={}
    for mass,s in actual:
        q,expected,o=ref[s.path]
        close(mass,q);check(s.cash==o["cash"] and s.minimum==o["low"] and s.paid==o["paid"],"cash/fee/minimum")
        got=m.terminal(mass,s,c,cfg)
        check(got.keys()==expected.keys(),"metrics")
        for k,v in expected.items():close(got[k],v);aa[k]=aa.get(k,0.)+q*v
    for k,v in m.evaluate(w,p,e,c,cfg).items():close(v,aa[k])
    tests+=1;leaf_count+=len(ref)
    return aa
# baseline exact M38 selected full-support witnesses' E/U minima
for H in (3,5):
    cfg=m.Scenario(H)
    v=[check_eval(w,"ledger","none",m.SELF,cfg) for w in m.WORLD_SET[H]]
    old=[r for r in read(f"H{H}-ledger-results.csv","evidence") if r["case"]=="rescaled"][0]
    for k in ("J","E","C","T","D","U"):
        close(min(r["U_career" if k=="U" else k] for r in v),float(old[k]))
    stop=check_eval(m.WORLD_SET[H][0],"stop","none",m.SELF,cfg)["U_career"]
    close(stop,float(old["stop"]))
    grid=[r for r in read("ledger-grid.csv","evidence") if int(r["H"])==H and all(float(r[k])==1 for k in ("wait","basic","bridge","gate"))][0]
    close(6*min(x["E"] for x in v)+min(x["U_career"] for x in v)-stop,float(grid["raw_lower"]))
    # Compare every original rule history and its recorded rescaled cash.
    expected={r["path"]:r for r in read(f"H{H}-rescaled-rules.csv","evidence")}
    for w in m.WORLD_SET[H]:
        obs={}
        for pref,(_,_,_) in oracle(w,"ledger","none",m.SELF,cfg).items():
            for i,step in enumerate(pref):
                key="/".join(("root",)+pref[:i])
                z=interpret(pref[:i],w,"none",m.SELF,cfg)
                obs[key]=(step.split(":")[0],z["state"],z["cash"],int(z["ready"]),i+1)
        check(obs.keys()==expected.keys(),"original rule reachability")
        for path,row in expected.items():
            check(obs[path]==(row["action"],row["status"],2*int(row["node_cash"]),int(row["ready"]),int(row["t"])),"original rule correspondence",path)
    check(read(f"H{H}-rescaled-support.csv","evidence")[0]["lambda"]=="1","single witness")
print("PASS exact M38 named-world H3/H5 ledger correspondence: original rule histories/cash, J/E/C/T/D/U, full-support coordinate floors on matched witnesses, matched advantage; not full-support replay")
# Targeted semantic seams anticipate mutants.
cfg=m.Scenario(5,cash=20,reserve=0)
first=m.Contract("fee",4,4,0,"first_work");stay=replace(first,trigger="first_stay")
for c in (first,stay):
    for e in m.EFFORTS:check_eval("X","ledger",e,c,cfg)
check(m.contract_evaluation("ledger",first,cfg)["br"]==("placement",),"first-work incentive")
check(m.contract_evaluation("ledger",stay,cfg)["br"]==("both",),"retention incentive")
r=m.Contract("refund",2,4,2);no=replace(r,refund=0)
cfg=m.Scenario(5,cash=12,reserve=4)
a=check_eval("Y","ledger","placement",r,cfg);b=check_eval("Y","ledger","placement",no,cfg)
check(a["B"]==b["B"]==1. and a["final_cash"]>b["final_cash"],"refund timing")
cfg=m.Scenario(5,cash=32,reserve=0,reputation_loss=4.,resolved_visibility=.25)
c=m.Contract("pub",12,2,2)
check(m.contract_evaluation("ledger",c,cfg)["br"]==("none",),"resolution visibility")
check(m.contract_evaluation("ledger",c,replace(cfg,resolved_visibility=1.))["br"]==("placement",),"neutral visibility")
check(m.best_responses({"none":1.,"placement":1.,"retention":.9,"both":.8})==("none","placement"),"effort tie")
check("decline" in m.best_responses({"none":0.,"placement":-.1,"retention":-.1,"both":-.1}),"provider decline tie")
check(not m.feasible({"status":"OFFER_AVAILABLE","max_D":0.,"max_B":.2}),"reserve gate")
# At every tested contract-policy input use independent path enumeration for
# all candidate efforts, and independent payoff calculation / tie logic.
def check_contract(p,c,cfg):
    ans=m.contract_evaluation(p,c,cfg);v={}
    for e in m.EFFORTS:
        v[e]=[]
        for w in m.WORLD_SET[cfg.horizon]:
            q=check_eval(w,p,e,c,cfg)
            # Direct event expectation; neutral when no refund.
            adverse=cfg.adverse*((q["J"]*cfg.unresolved_visibility+(1-q["J"])*cfg.resolved_visibility) if c.refund else cfg.unresolved_visibility)
            cost=cfg.overhead+(cfg.placement_cost if e in ("placement","both") else 0)+(cfg.retention_cost if e in ("retention","both") else 0)
            profit=c.deposit/4+c.fee/4*q["paid_trigger"]-c.refund/4*(1-q["J"])-cost-cfg.reputation_loss*adverse
            v[e].append(dict(world=w,profit=profit,visible_adverse=adverse,**q))
            observed=[r for r in ans["by"][e] if r["world"]==w][0]
            close(profit,observed["profit"]);close(adverse,observed["visible_adverse"])
    vals={e:sum(q["profit"] for q in rows)/len(rows) for e,rows in v.items()}
    for e,pay in vals.items():close(pay,ans["values"][e])
    top=max(vals.values());br=tuple(e for e in m.EFFORTS if top-vals[e]<=m.TOL) if top>=-m.TOL else ()
    if abs(top)<=m.TOL:br+=("decline",)
    check(br==ans["br"],"BR")
    if br and "decline" not in br:
        sel=[q for e in br for q in v[e]]
        for k in ("J","E","K","FRESH","U_career","final_cash"):close(ans["min_"+k],min(x[k] for x in sel))
        for k in ("D","B"):close(ans["max_"+k],max(x[k] for x in sel))
    return ans
def check_row(row,a):
    check(row["status"]==a["status"])
    check(row.get("best_responses","")=="|".join(a.get("br",())))
    for k,v in a.items():
        if k.startswith(("min_","max_")):close(float(row[k]),v)
    for e,v in a.get("values",{}).items():close(float(row["profit_"+e]),v)
def token(s):return int(round(4*float(s)))
for H,trigger in product((3,5),("first_work","first_stay")):
    cfg=m.Scenario(H,cash=20,reserve=0)
    c=m.Contract("trigger",4,4,0,trigger)
    ans=check_contract("ledger",c,cfg)
    for e,rs in ans["by"].items():
        for q in rs:
            z=[r for r in read("trigger-worlds.csv") if int(r["H"])==H and r["trigger"]==trigger and r["effort"]==e and r["world"]==q["world"]]
            check(len(z)==1 and int(z[0]["best_response"])==int(e in ans["br"]))
            for k,v in q.items():
                if k not in ("world","effort"):close(float(z[0][k]),v)
for row in read("effort-grid.csv"):
    cfg=m.Scenario(5,cash=20,reserve=0,placement_cost=float(row["placement_cost"]),retention_cost=float(row["retention_cost"]))
    c=m.Contract("grid",token(row["deposit"]),token(row["fee"]),token(row["refund"]),row["trigger"])
    check_row(row,check_contract("ledger",c,cfg))
for row in read("publication-sensitivity.csv"):
    cfg=m.Scenario(5,cash=32,reserve=0,reputation_loss=float(row["reputation_loss"]),resolved_visibility=float(row["resolved_visibility"]))
    c=m.Contract("pub",12,2,2);a=check_contract("ledger",c,cfg);check_row(row,a)
    dj=m.mean(a["by"]["placement"],"J")-m.mean(a["by"]["none"],"J")
    dt=m.mean(a["by"]["placement"],"paid_trigger")-m.mean(a["by"]["none"],"paid_trigger")
    # Independent analytical decomposition; refund resolution assumed.
    close(a["values"]["placement"]-a["values"]["none"],.5*dt+(.5-cfg.reputation_loss*cfg.adverse*(1-cfg.resolved_visibility))*dj-cfg.placement_cost)
z=read("publication-breakpoint.csv")[0]
cfg=m.Scenario(5,cash=32,reserve=0,reputation_loss=float(z["reputation_loss_tie"]),resolved_visibility=.25)
check_row(z,check_contract("ledger",m.Contract("pub",12,2,2),cfg))
check(z["best_responses"]=="none|placement","threshold tie")
# Check every liquidity-grid fixed rule and both menu objectives. Independent
# evaluation for each permitted rule, then explicit comparison/tie rule.
def check_self(p,cfg):
    q=[check_eval(w,p,"none",m.SELF,cfg) for w in m.WORLD_SET[cfg.horizon]]
    a=m.self_evaluation(p,cfg)
    for k in ("J","E","K","FRESH","U_career","final_cash"):close(a["min_"+k],min(v[k] for v in q))
    for k in ("D","B"):close(a["max_"+k],max(v[k] for v in q))
    return a
menus=read("learner-menu-grid.csv")
for row in read("liquidity-grid.csv"):
    cfg=m.Scenario(5,cash=token(row["initial_cash"]),reserve=4)
    c=m.Contract("mentor",token(row["deposit"]),token(row["fee"]),token(row["refund"]),row["trigger"])
    options=[]
    for p in m.POLICIES:
        options.append(("self",p,check_self(p,cfg)))
        a=check_contract(p,c,cfg);options.append(("mentor",p,a))
        if p=="ledger":check_row(row,a)
    good=[(n,p,a) for n,p,a in options if a["status"] in ("SELF","OFFER_AVAILABLE") and max(a["max_D"],a["max_B"])<=.10+m.TOL]
    for obj in ("J","E"):
        mr=[r for r in menus if r["objective"]==obj and all(row[k]==r[k] for k in ("initial_cash","deposit","fee","refund","trigger"))]
        check(len(mr)==1,"menu key")
        if not good:check(mr[0]["status"]=="NO_FEASIBLE_MENU");continue
        other="E" if obj=="J" else "J"
        ranked=sorted(good,key=lambda z:(-round(z[2]["min_"+obj],12),-round(z[2]["min_"+other],12),-round(z[2]["min_final_cash"],12),z[0]!="self",m.POLICIES.index(z[1])))
        n,p,a=ranked[0];check(mr[0]["chosen"]==n and mr[0]["policy"]==p,"menu choice")
        check_row(mr[0],a)
        actual,_=m.learner_menu(c,cfg,obj);check(actual[:2]==(n,p),"menu executable")
# Half bridge income must not silently preserve the old H5 original rule.
cfg=m.Scenario(5,bridge=2,reserve=0)
for w in m.WORLD_SET[5]:check_eval(w,"ledger","none",m.SELF,cfg)
check(not any(s.path[:3]==("bridge:bridge","build:ready","evidence:reject") and s.path[3:]==("bridge:bridge","evidence:hire") for _,s in m.paths("X","ledger","none",m.SELF,cfg)),"old H5 failed-retry history not retained at half bridge")
# No empirical promotion.
check(all(r["admitted_cohort_tables"]=="0" and r["status"]=="EMPIRICAL_IDENTIFICATION_BLOCKED" for r in read("empirical-status.csv")))
print(f"PASS {tests} independently enumerated world/rule/effort/contract evaluations, {leaf_count} completed histories; cash, fee, refund, probability, state and payoff correspondence")
print("PASS 216 effort settings, 18 publication settings plus analytical tie, 72 liquidity settings and 144 bounded learner menu decisions; no real outcome data")
