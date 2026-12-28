"""Exact inherited reduction and independent semantic witnesses for IV-M03."""
import argparse,csv
from dataclasses import replace
from fractions import Fraction as Q
import model as m
b=m.b
W,I=m.load_worlds()
checks=0
def eq(a,c,msg="equality"):
    global checks
    checks+=1
    assert a==c,(msg,a,c)
def yes(a,msg):
    eq(bool(a),True,msg)
def rejects(f,msg):
    try:f()
    except ValueError:yes(True,msg)
    else:raise AssertionError(msg)

def reduction(quick=False,write=False):
    ref=m.HERE/"inputs/m02-reference"
    cases,worlds=b.load_ii()
    rules={(r["case"],r["path"]):r["action"] for r in csv.DictReader(open(ref/"inputs/ii-reference/rules.csv"))}
    n=0
    for case in (cases[:2] if quick else cases):
        k=case["case"];H=int(case["H"]);w=worlds[k]
        def rule(path,s,avail,t):
            assert (k,path) in rules,("unexpected archive path",k,path)
            return rules[k,path]
        a,ss=b.path_replay(w,H,rule)
        c,tt=m.path_replay(m.null(replace(W["constructed_A"],fixed=w)),H,rule)
        for k2 in b.METRICS:eq(a[k2],c[k2],"II metric "+k2)
        for x,y in zip(ss,tt):
            eq(set(x),set(y),"archived path support")
            for path,(s,p,v) in x.items():
                z,q,u=y[path]
                eq(z,m.State(s),"archived state");eq(q,p,"archived mass")
                eq(tuple(m.vector_dict(u)[k2] for k2 in b.LEDGER),v,"archived ledger");n+=1
    rows=list(csv.DictReader(open(ref/"IV-M02-dynamic-outcomes.csv")))
    selected=[r for r in rows if r["world"]=="constructed_A" and r["H"]=="3" and r["institution"]=="shared_record"] if quick else rows
    out=[]
    for r in selected:
        H=int(r["H"]);w=W[r["world"]].inst(I[r["institution"]]);pol=r["policy"]
        a=b.evaluate(w.fixed,H,b.dynamic_policy(pol))
        c=m.evaluate(m.null(w),H,m.inherited_policy(pol))
        for k in b.METRICS:
            eq(a[k],c[k],"M02 exact metric "+k)
            eq(b.fmt(a[k]),r[k],"sealed M02 CSV metric "+k)
        eq(c["joint4"],c["joint"],"null four-party identity")
        for k in ("second_firm","provider","ever_dual","ever_delegated","ever_departure","ever_primary_bundle_verified","ever_secondary_bundle_verified"):
            eq(c[k],0,"null "+k)
        out.append((r["world"],H,r["institution"],pol,len(b.METRICS),"EXACT"))
    if write:
        if quick:raise ValueError("quick run cannot write full evidence")
        (m.HERE/"m03-results").mkdir(exist_ok=True)
        m.write(m.HERE/"m03-results/IV-M02-null-reduction.csv",["world","H","institution","policy","metrics","verdict"],out)
    print(f"PASS archived II paths: {2 if quick else len(cases)} cases, {n} histories, state, mass, ledger; IV-M02: {len(out)} rows x {len(b.METRICS)} exact metrics and archived decimal parity.",flush=True)

def witnesses(quick=False):
    for w in W.values():
        p=w.plans;c=w.capacity;o=w.fixed;q=w.q
        s=m.State(replace(b.mint(3),status="E",claim="L",hire_skill="L",entries=1,first_hire=1,career_periods=1))
        def alloc(k,ww=w,ss=s):return m.allocation(ss,ww,p[k],"work")
        rejects(lambda:replace(p["compatible_authorized"],secondary_required=3,own_secondary=2).validate(c),"worker capacity")
        rejects(lambda:replace(p["delegation_authorized"],own_primary=0,provider_primary=3).validate(c),"provider capacity")
        rejects(lambda:replace(p["single"],own_primary=-1),"negative supply")
        rejects(lambda:replace(p["single"],permission_required=True).validate(c),"second clause without second job")
        a,g,r,l,d=alloc("compatible_authorized")
        eq(alloc("compatible_no_disclosure_required"),(a,g,r,l,d),"no disclosure duty equivalence")
        u,gu,ru,lu,du=alloc("compatible_undisclosed")
        eq((r,l),(ru,lu),"physical equivalence despite disclosure defect")
        eq(gu.disclosure_defect,True,"required disclosure")
        eq(gu.permission_defect,False,"no permission requirement")
        eq(gu.primary_departure,True,"disclosure departure")
        eq(d,(0,0,0,1),"no verified departure on full compliance")
        eq(du,(0,q["primary_bundle_verify"],0,1-q["primary_bundle_verify"]),"primary verification risk")
        cp=replace(p["compatible_authorized"],permission_granted=False)
        yes(m.assess(cp,c).permission_defect,"permission independently necessary")
        for name in ("conflict_disclosed","conflict_concealed"):
            v,g,rr,ll,dd=alloc(name)
            eq((g.primary_shortfall,g.secondary_shortfall,g.personal_shortfall,g.personal_capacity_conflict),(1,1,1,True),"overlap time not supplied twice")
            yes(g.primary_departure and g.secondary_departure,"shortfall distinct from permission")
            eq(dd,(0,q["primary_bundle_verify"],(1-q["primary_bundle_verify"])*q["secondary_bundle_verify"],(1-q["primary_bundle_verify"])*(1-q["secondary_bundle_verify"])),"ordered competing causes")
            eq(rr,o.retention["work","L"]*Q(2,3)*q["extra_load_retention"],"conflict retention")
            eq(ll,o.learn["work"]*Q(2,3),"own work learning")
        va,ga,ra,la,da=alloc("delegation_authorized")
        vu,gu,ru,lu,du=alloc("delegation_unauthorized")
        eq((ra,la),(ru,lu),"same delegated delivery and learning")
        eq((ga.primary_departure,gu.delegation_defect,gu.primary_departure),(False,True,True),"delegation permission")
        eq(la,o.learn["work"]*Q(1,3),"provider never learns for worker")
        eq(ra,o.retention["work","L"],"full delivered primary work")
        for name in p:
            v,g,rr,ll,dd=alloc(name);a=m.vector_dict(v);z=p[name]
            eq(sum(dd),1,"unit event mass")
            eq(a["worker_capacity"],c.worker,"worker capacity")
            eq(a["provider_capacity"],c.provider,"provider capacity")
            eq(a["own_primary_output"],o.productivity["work","L"]*Q(z.own_primary,3),"own primary output")
            eq(a["provider_primary_output"],q["provider_output_per_unit"]*z.provider_primary,"separate provider output")
            eq(a["output"],a["own_primary_output"]+a["provider_primary_output"],"no double output")
            eq(a["second_output"],q["secondary_output_L"]*z.own_secondary,"actual secondary delivery")
            eq(a["second_wages"],q["secondary_wage_per_required"]*z.secondary_required,"promised compensation vs supplied work")
            eq(a["U"],o.wage+a["second_wages"]-a["provider_pay"]-a["worker_effort"],"worker gross receipts less expense")
            eq(a["firm"],a["output"]-o.wage-o.monitor,"primary firm")
            eq(a["second_firm"],a["second_output"]-a["second_wages"]-a["secondary_monitor_cost"],"secondary firm")
            eq(a["provider"],a["provider_pay"]-a["provider_cost"],"provider net")
            value=a["U"]+a["firm"]+a["second_firm"]+a["provider"]
            eq(value,a["output"]+a["second_output"]-a["worker_effort"]-a["provider_cost"]-o.monitor-a["secondary_monitor_cost"],"gross transfers cancel")
            m.check_slot(z,c,v)
        z=replace(s,core=replace(s.core,cash=1))
        yes("delegation_authorized" not in m.legal(z,w,2),"provider prepay eligibility")
        rejects(lambda:alloc("delegation_authorized",ss=z),"cannot fund provider from same-slot wage")
        z=replace(s,core=replace(s.core,cash=2))
        yes("delegation_authorized" in m.legal(z,w,2),"payable with existing resources")
        for label,pr,ns,value in m.transitions(z,w,2,"delegation_authorized"):
            eq(ns.core.cash,2-c.provider_prepay_tokens+int(b.P["work_net"]),"cash debit")
        for inst in ("private_free","shared_record"):
            wi=w.inst(I[inst])
            t=4
            tr=m.transitions(s,wi,t,"secondary_shortfall")
            eq(sum(pr for _,pr,_,_ in tr),1,"secondary event partition")
            total=sum(pr for label,pr,ns,v in tr if ns.ever_secondary_bundle_verified)
            eq(total,q["secondary_bundle_verify"],"secondary only verification")
            stay=sum(pr for label,pr,ns,v in tr if ns.ever_secondary_bundle_verified and ns.core.status=="E")
            eq(stay,q["secondary_bundle_verify"]*o.retention["work","L"]*q["extra_load_retention"],"secondary verification alone does not fire primary worker")
            for label,pr,ns,v in tr:
                verified=ns.ever_secondary_bundle_verified
                eq(ns.core.last_verified,t if verified else 0,"verification date")
                eq(ns.core.last_record,t if "shared" in label else 0,"no fictional record on ordinary separation")
                a=m.vector_dict(v)
                eq(a["verified_secondary_bundle_events"],verified,"event counted once")
                eq(a["firm"],m.vector_dict(alloc("secondary_shortfall")[0])["firm"]-(o.separation_cost if ns.core.status!="E" else 0),"secondary discovery not billed to primary")
            for label,pr,ns,v in m.transitions(s,wi,t,"conflict_concealed"):
                yes(not(ns.ever_primary_bundle_verified and ns.ever_secondary_bundle_verified),"disjoint verification")
                if ns.ever_primary_bundle_verified:eq(ns.core.status,"U","primary departure verified exit")
        policies=("single","compatible_authorized","secondary_shortfall","delegation_authorized","combined_unauthorized") if not quick else ("single","combined_unauthorized")
        for name in policies:
            wi=w.inst(I["shared_record"]);policy=m.fixed_policy(name)
            a=m.evaluate(wi,4,policy);z,_=m.path_replay(wi,4,lambda path,s,avail,t:policy(s,avail,t))
            eq(a,z,"independent path versus aggregated expectation")
            corrected=replace(s,core=replace(s.core,last_verified=1))
            eq(policy(corrected,m.legal(corrected,wi,4),4),"work","post-verification policy correction")
    print("PASS independent capacity, obligations, event partition, dated record, transfer, prepayment, learning, correction and exact path/aggregate tests.",flush=True)

if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--quick",action="store_true");p.add_argument("--write",action="store_true");p.add_argument("--reduction-only",action="store_true")
    a=p.parse_args()
    reduction(a.quick,a.write)
    if not a.reduction_only:witnesses(a.quick)
    print(f"PASS {checks} exact assertions.",flush=True)
