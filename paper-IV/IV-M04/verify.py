"""Independently specified exact semantic witnesses, disabled-product replay."""
import argparse,csv
from dataclasses import replace
from fractions import Fraction as Q
import model as x
m,b=x.m,x.b
W,I,P,S=x.load()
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

def world(name="constructed_A",inst="private_free",scheme="relative"):
    return x.World(W[name].inst(I[inst]),P[name],S[scheme])

def reduction(quick=False,write=False):
    """Every sealed M03 row re-evaluated by two exact aggregate implementations.
    The factorized kernel is valid only when independent/no interaction.
    Explicit full joint-product checks below test factorization itself."""
    ref=x.HERE/"inputs/m03-reference/IV-M03-dynamic-outcomes.csv"
    rows=list(csv.DictReader(open(ref)))
    if quick:rows=[r for r in rows if r["world"]=="constructed_A" and r["H"]=="3" and r["institution"]=="private_free"][:4]
    out=[]
    for r in rows:
        H=int(r["H"]);w=x.null(world(r["world"],r["institution"]))
        plan=r["policy"]
        a=m.evaluate(w.base,H,m.fixed_policy(plan))
        c=x.null_marginal(w,H,plan)
        for k in m.METRICS:
            eq(c[k],a[k],"exact M03 marginal "+k)
            eq(m.fmt(a[k]),r[k],"sealed rounded source "+k)
        for k in x.EXTRA:eq(c[k],0,"null external "+k)
        eq(c["actual_U"],c["U"],"null worker");eq(c["actual_joint4"],c["joint4"],"null joint")
        out.append((r["world"],H,r["institution"],plan,len(m.METRICS),"EXACT"))
    if write:
        if quick:raise ValueError("quick run cannot seal reduction")
        (x.HERE/"m04-results").mkdir(exist_ok=True)
        x.write(x.HERE/"m04-results/IV-M03-null-reduction.csv",["world","H","institution","policy","metrics","verdict"],out)
    print(f"PASS IV-M03 reduction: {len(out)} rows x {len(m.METRICS)} exact inherited metrics; sealed decimal parity.",flush=True)

def kernel(w,s,t,action="work"):
    return tuple(m.transitions(s,w.base,t,action))

def witnesses(quick=False):
    # Independent arithmetic and branch checks.
    for name in (("constructed_A",) if quick else W):
        w=world(name);p=w.params;sch=w.scheme
        a,c=x.slot_pair(w,Q(2),Q(2),1,1,"neutral","neutral",True)
        eq((a.bonus,c.bonus),(sch.pool/2,sch.pool/2),"tie split")
        eq(a.cost,0,"neutral time cost");eq(a.time,0,"neutral time")
        a,c=x.slot_pair(w,Q(2),Q(2),1,1,"improve","cooperate",True)
        eq(a.score,2+p.improvement+p.cooperation,"own and received output incremental")
        eq(c.score,2,"cooperation not own output")
        eq(a.cooperation_received,p.cooperation,"cooperation receiver");eq(c.cooperation_sent,p.cooperation,"cooperation giver")
        eq((a.time,c.time),(1,1),"one residual resource unit")
        eq((a.cost,c.cost),(p.interaction_cost,p.interaction_cost),"real interaction cost")
        eq(a.bonus+c.bonus,sch.pool,"fixed actual pool")
        a,c=x.slot_pair(w,Q(2),Q(2),1,1,"harm","neutral",True)
        eq(a.score,2,"harm creates no output for actor")
        eq(c.score,2-p.harm,"victim output loss")
        eq(a.harm_sent,c.harm_received,"harm not transfer")
        eq(a.bonus,sch.pool*(Q(1,2)+min(Q(1,2),p.harm/(2*sch.score_scale))),"bounded relative prize")
        eq(a.bonus+c.bonus,sch.pool,"fixed purse under harm")
        flat=replace(w,scheme=S["equal"])
        f,g=x.slot_pair(flat,Q(2),Q(2),1,1,"harm","neutral",True)
        eq((f.bonus,g.bonus),(sch.pool/2,sch.pool/2),"equal reward independent of harm")
        a,c=x.slot_pair(w,Q(1,100),Q(1,100),1,1,"harm","harm",True)
        eq((a.score,c.score),(0,0),"loss capped at existing production")
        eq((a.harm_sent,c.harm_sent),(Q(1,100),Q(1,100)),"actual destruction")
        a,c=x.slot_pair(w,Q(100),Q(1),1,1,"neutral","neutral",True)
        eq((a.bonus,c.bonus),(sch.pool,0),"prize bounded")
        a,c=x.slot_pair(w,Q(2),Q(0),1,0,"neutral","neutral",False)
        eq(a.bonus+c.bonus,0,"no pair no contest bonus");eq(a.ledger(),x.Z,"inactive interaction")
        rejects(lambda:x.slot_pair(w,Q(1),Q(1),0,1,"harm","neutral",True),"capacity cannot be double-counted")
        rejects(lambda:x.slot_pair(w,Q(1),Q(1),1,1,"harm","neutral",False),"no victim no action")
        s=x.employed(w);t=2
        eq(x.interaction_menu(s,True,w,"work"),x.ACTIONS,"single spare capacity")
        eq(x.interaction_menu(s,True,w,"compatible_authorized"),("neutral",),"full bundle capacity")
        eq(x.interaction_menu(s,True,w,"combined_authorized"),("neutral",),"provider and second job consume spare time")
        eq(x.interaction_menu(s,True,w,"delegation_authorized"),x.ACTIONS,"provider not worker time")
        eq(x.interaction_menu(s,False,w,"work"),("neutral",),"no coworker")
        eq(x.interaction_menu(s,True,x.null(w),"work"),("neutral",),"disabled extension")
        corrected=replace(s,core=replace(s.core,last_verified=1))
        eq(x.interaction_menu(corrected,True,w,"work"),("neutral",),"post-verification rule correction")
        base=kernel(w,s,t)
        y=base[0][3][x.BF["output"]]
        a,c=x.slot_pair(w,y,y,1,1,"harm","neutral",True)
        loc=x.external_rows(s,t,base,a,w)
        eq(sum(pr for lab,pr,n,r,u in loc),1,"actor mass")
        eq(sum(pr for lab,pr,n,r,u in loc if x.ev(u)["harm_verified"]),p.harm_verify,"conditional verification")
        for label,pr,n,r,u in loc:
            if x.ev(u)["harm_verified"]:
                eq(n.core.status,"U","verified actor separates")
                eq(n.core.last_verified,t,"verified actor date")
                eq(n.core.last_record,0,"private event not public")
                eq(n.core.career_periods,s.core.career_periods,"no credit on exit")
                eq(n.core.skill,s.core.skill,"no learning on exit")
                eq(n.core.claim,"-","clear match on exit")
                eq(x.ev(u)["interaction_discovery_loss"],p.discovery_loss,"one actor loss")
                sep=next(r0 for l0,p0,n0,r0 in base if l0.endswith(":separate"))
                eq(r,sep,"one ordinary separation charge")
        v=x.external_rows(s,t,base,c,w)
        ordinary_stay=sum(pr for lab,pr,n,r in base if n.core.status=="E")
        risk=min(Q(1),c.harm_received*p.retention_sensitivity)
        eq(sum(pr for lab,pr,n,r,u in v if x.ev(u)["harm_exit"]),ordinary_stay*risk,"extra ordinary victim exit")
        eq(sum(pr for lab,pr,n,r,u in v if n.core.status=="E"),ordinary_stay*(1-risk),"victim stays only conditional on no incremental exit")
        for label,pr,n,r,u in v:
            eq(n.core.last_verified,0,"victim not accused")
            eq(n.core.last_record,0,"victim not blacklisted")
            eq(x.ev(u)["interaction_discovery_loss"],0,"no victim misconduct loss")
        # A previous M03 verified discrepancy preempts the new event. Test both
        # shared and private record branches regardless of actual label.
        ws=world(name,"shared_record")
        mismatch=replace(s,core=replace(s.core,claim="H",hire_skill="L"))
        old=kernel(ws,mismatch,t)
        oldmass=sum(pr for lab,pr,n,r in old if n.core.last_verified==t)
        loc=x.external_rows(mismatch,t,old,a,ws)
        eq(sum(pr for lab,pr,n,r,u in loc if x.ev(u)["harm_verified"]),(1-oldmass)*p.harm_verify,"no double verified sanction")
        for label,pr,n,r,u in loc:
            if x.ev(u)["harm_verified"]:eq(n.core.last_record,t,"shared actor record")
        # Disabled coupled product, asymmetric policies; exact independent
        # marginals and independent terminal coemployment probability.
        for plans in (("single","combined_authorized"),) if quick else (("single","combined_authorized"),("conflict_concealed","delegation_authorized"),("compatible_undisclosed","secondary_shortfall")):
            off=x.null(w)
            aa,cc,j=x.evaluate(off,3,plans,("harm","cooperate"))
            for actual,plan in ((aa,plans[0]),(cc,plans[1])):
                projected=x.null_marginal(off,3,plan)
                eq(actual,projected,"disabled joint vs factorized individual")
            eq(j["both_E"],aa["E"]*cc["E"],"disabled product terminal mass")
        # Actual coupled aggregation versus explicitly unmerged paths.
        tests=[(("single","single"),("harm","cooperate"))] if quick else [
            (("single","single"),("harm","cooperate")),
            (("single","single"),("harm","harm")),
            (("single","single"),("improve","neutral")),
            (("compatible_authorized","delegation_authorized"),("harm","improve"))]
        for plans,rules in tests:
            aa=x.evaluate(w,3,plans,rules);bb,count=x.path_replay(w,3,plans,rules)
            yes(count>1,"unmerged histories")
            eq(aa,bb,"complete path vs aggregated joint")
            rev=x.evaluate(w,3,plans[::-1],rules[::-1])
            eq((aa[1],aa[0],aa[2]),rev,"role exchange symmetry")
            eq(aa[2]["bonus_pool_paid"],w.scheme.pool*aa[0]["discounted_contest_slots"],"discounted payroll conserved")
            eq(aa[0]["worker_capacity"],aa[0]["own_primary"]+aa[0]["own_secondary"]+aa[0]["interaction_time"]+aa[0]["unused_worker_slack"],"actual resource accounting")
            eq(aa[2]["joint_modeled"],aa[0]["actual_U"]+aa[1]["actual_U"]+aa[2]["primary_firm"]+aa[2]["secondary_firms"]+aa[2]["providers"],"joint modeled party ledger")
    print("PASS independent output, time, payroll, cause partition, actor/victim record, exact joint/path and role-symmetry witnesses.",flush=True)

if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--quick",action="store_true");p.add_argument("--write",action="store_true");p.add_argument("--reduction-only",action="store_true")
    args=p.parse_args()
    reduction(args.quick,args.write)
    if not args.reduction_only:witnesses(args.quick)
    print(f"PASS {checks} exact assertions.",flush=True)
