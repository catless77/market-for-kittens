"""Independent contract, signal, procedural and dynamic reduction witnesses."""
import argparse,csv
from dataclasses import replace
from fractions import Fraction as Q
from itertools import product
import model as x
import decision as d
v,m,b=x.v,x.m,x.b
W,I,P,S,M,C=x.load()
checks=0
def eq(a,b,msg):
    global checks
    checks+=1
    assert a==b,(msg,a,b)
def yes(v,msg):eq(bool(v),True,msg)
def rejects(f,msg):
    try:f()
    except ValueError:yes(True,msg)
    else:raise AssertionError(msg)

def world(name="constructed_A",inst="private_free",contract="relative_reviewed",scheme="relative",enabled=True):
    return x.World(v.World(W[name].inst(I[inst]),P[name],S[scheme]),M,C,contract,enabled)
def reduction(quick=False,write=False):
    rows=list(csv.DictReader(open(x.HERE/"inputs/m04-reference/IV-M04-dynamic-pair-outcomes.csv")))
    if quick:rows=[r for r in rows if r["world"]=="constructed_A" and r["H"]=="3" and r["institution"]=="private_free" and r["scheme"]=="relative"][:4]
    saved={};out=[]
    for r in rows:
        ctx=(r["world"],int(r["H"]),r["institution"],r["scheme"])
        a,c=r["A_rule"],r["B_rule"];k=(*ctx,a,c);rev=(*ctx,c,a)
        if k not in saved:
            w=world(ctx[0],ctx[2],"responsive",ctx[3],False)
            p=v.evaluate(w.base,ctx[1],rules=(a,c));q=x.evaluate(w,ctx[1],rules=(a,c))
            saved[k]=(p,q);saved[rev]=((p[1],p[0],p[2]),(q[1],q[0],q[2]))
        p,q=saved[k]
        for j,(u,z,pre) in enumerate(zip(p,q,("A_","B_","pair_"))):
            for key,val in u.items():
                eq(z[key],val,"exact IV-M04 projection "+pre+key)
                eq(x.fmt(val),r[pre+key],"sealed IV-M04 decimal parity")
            if j<2:
                for key in x.EXT:eq(z[key],0,"disabled mechanism")
                eq(z["net_U"],z["actual_U"],"disabled worker")
                eq(z["net_firm"],z["actual_firm"],"disabled firm")
                eq(z["net_joint"],z["actual_joint4"],"disabled joint")
                eq(z["any_adverse"],z["detected"],"disabled record")
            else:eq(z["net_joint"],z["joint_modeled"],"disabled pair sum")
        out.append((*ctx,a,c,2*len(v.INDIVIDUAL)+len(v.PAIR),"EXACT"))
    if write:
        if quick:raise ValueError("quick run cannot seal evidence")
        (x.HERE/"m05-results").mkdir(exist_ok=True)
        x.write(x.HERE/"m05-results/IV-M04-null-reduction.csv",["world","H","institution","scheme","A_rule","B_rule","metrics","verdict"],out)
    print(f"PASS IV-M04 reduction: {len(out)} oriented rows x {2*len(v.INDIVIDUAL)+len(v.PAIR)} exact inherited metrics; sealed decimal parity.",flush=True)

def decision_tests():
    def vals(a,b,f=Q(1),harm=0):
        def p(u):return {"net_U":Q(u),"harm_slots":Q(harm),"improve_slots":0,"cooperate_slots":0}
        return p(a),p(b),{"net_primary_firm":f,"net_joint":a+b+f,"expected_false_victims":0}
    rs=d.RULES
    tie={(a,c):vals(1,1) for a,c in product(rs,repeat=2)}
    env=d.envelope(tie);eq(len(env.responses),16,"retain weak pure ties")
    eq(d.admission(env,Q(2),0),"FIRM_FLOOR","employer reservation")
    eq(d.admission(env,0,Q(2)),"WORKER_FLOOR","worker reservation")
    harmful={(a,c):vals(1,1,harm=1) for a,c in product(rs,repeat=2)}
    eq(d.admission(d.envelope(harmful),0,0,True),"HARM_CONSTRAINT","ethical admission explicit")
    winners,status=d.select({"a":env,"b":env},0,0)
    eq(winners,("a","b"),"no arbitrary tie selection")
    # Matching pennies extended to four rules: no pure equilibrium.
    bad={(a,c):vals(int(rs.index(a)%2==rs.index(c)%2),int(rs.index(a)%2!=rs.index(c)%2)) for a,c in product(rs,repeat=2)}
    eq(d.envelope(bad).responses,(),"no pure fixed-rule resolution")
    eq(d.admission(d.envelope(bad),0,0),"UNRESOLVED_NO_PURE","do not impute behavior")
    # One low-firm equilibrium must not be hidden by choosing best equilibrium.
    mixed=tie.copy();mixed["harm","harm"]=vals(1,1,Q(-1))
    e=d.envelope(mixed);eq(e.firm_low,-1,"all-equilibrium lower envelope")
    eq(d.admission(e,0,0),"FIRM_FLOOR","robust participation")
    rejects(lambda:d.pure({}),"incomplete game refused")

def witnesses(quick=False):
    names=("constructed_A",) if quick else tuple(W)
    for name in names:
        w=world(name);c=C[w.contract];q=w.base.params
        c0,esc=x.choose(C["responsive"],C,x.Public(False));c1,esc1=x.choose(C["responsive"],C,x.Public(True))
        eq((c0.name,esc),("responsive",False),"no same-slot oracle")
        eq((c1.name,esc1),("credited_reviewed",True),"lagged observed signal")
        eq(x.choose(C["relative_intense"],C,x.Public(True)),(C["relative_intense"],False),"fixed schedule cannot react")
        rejects(lambda:x.choose(C["responsive"],C,w),"reject private-world observation")
        a,z=x.slots(w,C["relative_reviewed"],Q(2),Q(2),1,1,"cooperate","neutral",True)
        ca,cz=x.slots(w,C["credited_reviewed"],Q(2),Q(2),1,1,"cooperate","neutral",True)
        eq((a.score,z.score),(ca.score,cz.score),"attribution not output")
        yes(a.bonus<z.bonus and ca.bonus>cz.bonus,"contribution attribution correct beneficiary")
        eq(a.bonus+z.bonus,w.base.scheme.pool,"fixed pool")
        eq(ca.bonus+cz.bonus,w.base.scheme.pool,"credited pool conserved")
        ha,hb=x.slots(w,C["credited_reviewed"],Q(2),Q(2),1,1,"harm","neutral",True)
        eq((ha.bonus,hb.bonus),(w.base.scheme.pool/2,w.base.scheme.pool/2),"no destruction credited")
        eq(hb.score,2-q.harm,"damage remains real")
        s=x.Person(v.employed(w.base));t=2
        base=tuple(m.transitions(s.base,w.base.base,t,"work"))
        y=base[0][3][v.BF["output"]]
        for contract in ("relative_intense","relative_reviewed"):
            ww=world(name,"shared_record",contract);tr=C[contract];mon=M[tr.monitor]
            a,z=x.slots(ww,tr,y,y,1,1,"harm","neutral",True)
            for actor,slot,true in ((s,a,True),(s,z,False)):
                rows=x.monitored_rows(ww,tr,actor,t,base,slot,False)
                eq(sum(r[1] for r in rows),1,"unit local probability")
                signal=mon.sensitivity if true else mon.false_signal
                confirm=mon.confirm_true if true else mon.confirm_false
                k="true" if true else "false"
                mass=lambda key:sum(pr*x.ev(ee)[key] for l,pr,n,r,u,ee,f in rows)
                eq(sum(pr for l,pr,n,r,u,ee,f in rows if f),signal,"observable raw signal")
                eq(mass(k+"_upheld"),signal*confirm,"two-stage finding")
                eq(mass(k+"_dismissed"),signal*(1-confirm),"review dismissal")
                eq(mass("monitor_cost"),mon.monitor_cost,"monitor resource cost")
                eq(mass("review_cost"),signal*mon.review_cost,"charge review on all signals")
                eq(mass("process_cost"),signal*mon.process_cost,"process burden")
                for lab,pr,n,r,u,ee,flag in rows:
                    e=x.ev(ee)
                    if e[k+"_upheld"]:
                        eq(n.base.core.status,"U","upheld finding separates")
                        eq(n.base.core.career_periods,s.base.core.career_periods,"no retained credit")
                        eq(n.base.core.last_verified,t if true else 0,"false finding not verified truth")
                        eq(n.base.core.last_record,t if true else 0,"true record only in inherited state")
                        eq(n.false_date,0 if true else t,"separate adverse history")
                        eq(n.false_shared,0 if true else t,"shared mistaken record")
                        eq(x.ev(ee)["false_worker_loss"],0 if true else q.discovery_loss,"same disaggregated discipline loss")
                        eq(v.ev(u)["harm_verified"],int(true),"true event only")
                        if not true:
                            ns=n
                            o=x.overlay_for_access(ns)
                            eq(o.core.last_record,t,"false shared ruling affects observable access")
                            rr=m.transitions(o,ww.base.base,t+1,"basic")
                            raw=m.transitions(ns.base,ww.base.base,t+1,"basic")
                            hire=lambda rows:sum(pp for ll,pp,nn,rr in rows if nn.core.status=="E")
                            eq(hire(rr),hire(raw)*ww.base.base.fixed.reputation,"wrongful record impedes later access")
                            for ll,pp,nn,reward in rr:
                                restored=x.restore_truth(ns,nn,t+1)
                                eq(restored.core.last_record,0,"temporary access overlay not permanent truth")
                                eq(restored.core.last_verified,0,"no fictional verification")
                    elif e[k+"_dismissed"]:
                        eq(n.false_date,0,"dismissal not adverse record")
                        eq(n.base.core.last_verified,0,"dismissal not verified event")
        # Monitoring must not discipline a solo worker. A private false
        # finding must not create a shared adverse record.
        wp=world(name,"private_free","relative_reviewed")
        lone,_=x.slots(wp,C["relative_reviewed"],y,Q(0),1,0,"neutral","neutral",False)
        for l,pr,n,r,u,ee,f in x.monitored_rows(wp,C["relative_reviewed"],s,t,base,lone,False):
            eq((ee,u,f),(x.Z,v.Z,False),"no surveillance charge/flag in solo slot")
        ha,hb=x.slots(wp,C["relative_reviewed"],y,y,1,1,"harm","neutral",True)
        rows=x.monitored_rows(wp,C["relative_reviewed"],s,t,base,hb,False)
        ordinary_stay=sum(pr for l,pr,n,r in base if n.core.status=="E")
        mon=M["reviewed"];risk=min(Q(1),hb.harm_received*q.retention_sensitivity)
        eq(sum(pr*v.ev(u)["harm_exit"] for l,pr,n,r,u,ee,f in rows),
           ordinary_stay*(1-mon.false_signal*mon.confirm_false)*risk,"victim exit remains separate from erroneous discipline")
        for l,pr,n,r,u,ee,f in rows:
            if x.ev(ee)["false_upheld"]:
                eq(n.false_shared,0,"private mistake not shared")
                eq(x.overlay_for_access(n).core.last_record,0,"private mistake not access penalty")
        wc=world(name,"private_free","credited_reviewed");ca,cb=x.slots(wc,C["credited_reviewed"],y,y,1,1,"cooperate","neutral",True)
        rows=x.monitored_rows(wc,C["credited_reviewed"],s,t,base,ca,False)
        eq(sum(pr*x.ev(ee)["credit_cost"] for l,pr,n,r,u,ee,f in rows),C["credited_reviewed"].credit_cost,"attribution resource cost")
        # A previous M03 verified outcome preempts the M05 signal and sanction.
        bad=replace(s,base=replace(s.base,core=replace(s.base.core,claim="H",hire_skill="L")))
        br=tuple(m.transitions(bad.base,w.base.base,t,"work"))
        old_mass=sum(pr for l,pr,n,r in br if n.core.last_verified==t)
        a,z=x.slots(w,c,y,y,1,1,"harm","neutral",True)
        rows=x.monitored_rows(w,c,bad,t,br,a,False)
        eq(sum(pr*x.ev(ee)["true_signal"] for l,pr,n,r,u,ee,f in rows),(1-old_mass)*M[c.monitor].sensitivity,"old event preempts new detection")
        # Direct path-vs-aggregate and symmetric role reversal, including false
        # records and responsive monitoring.
        for contract in (("responsive",) if quick else ("relative_intense","relative_reviewed","credited_reviewed","responsive")):
            ww=world(name,"shared_record",contract)
            a=x.evaluate(ww,3,rules=("harm","cooperate"));p,n=x.path_replay(ww,3,("single","single"),("harm","cooperate"))
            eq(a,p,"unmerged path correspondence")
            yes(n>1,"explicit histories")
            r=x.evaluate(ww,3,rules=("cooperate","harm"))
            eq(r,(a[1],a[0],a[2]),"role symmetry")
            eq(a[2]["net_joint"],a[0]["net_U"]+a[1]["net_U"]+a[2]["net_primary_firm"]+a[2]["secondary_firms"]+a[2]["providers"],"net party sum")
        ww=world(name,"shared_record","responsive")
        a,c,p=x.evaluate(ww,3,rules=("neutral","neutral"))
        yes(p["false_signal"]>0 and p["true_signal"]==0,"innocent raw signal")
        yes(p["escalated_slots"]>0,"reactive escalation even without actual harm")
        eq(a["detected"],0,"no true detection on honest profile")
        yes(a["ever_false_upheld"]>0,"false discipline on honest profile")
        # Zero disabled inherited projection even with contract parameters.
        z=x.evaluate(replace(ww,enabled=False),3,rules=("improve","harm"))
        base=v.evaluate(ww.base,3,rules=("improve","harm"))
        for j,o in enumerate(base):
            eq({k:z[j][k] for k in o},o,"full disabled product")
    decision_tests()
    print("PASS independent observable feedback, signal/review, truthful record/access, payroll attribution, resource, path and employer-admission witnesses.",flush=True)

if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--quick",action="store_true");p.add_argument("--write",action="store_true");p.add_argument("--reduction-only",action="store_true")
    args=p.parse_args()
    reduction(args.quick,args.write)
    if not args.reduction_only:witnesses(args.quick)
    print(f"PASS {checks} exact assertions.",flush=True)
