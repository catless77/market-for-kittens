"""IV-M02 qualification: R-source replay, M01 exact reduction and transition witnesses."""
from dataclasses import replace
from fractions import Fraction as Q
import csv, json, importlib.util, sys
from pathlib import Path
import model as m

HERE=Path(__file__).resolve().parent
ZERO,ONE=Q(0),Q(1)
TOL=Q(1,10**12)
checks=0
def check(ok,label):
    global checks
    if not ok:raise AssertionError(label)
    checks+=1
def near(x,y,label):check(abs(x-Q(y))<=TOL,label)
def rows(name):return list(csv.DictReader(open(HERE/"inputs/ii-reference"/name)))
def baseline_reduction():
    cases,worlds=m.load_ii(); ref=rows("paths.csv"); rules=rows("rules.csv"); totals=rows("totals.csv")
    summaries=[];branches=0
    for c in cases:
        k=c["case"];H=int(c["H"]);w=worlds[k]
        rr={r["path"]:r for r in rules if r["case"]==k}
        used=set()
        def policy(path,s,avail,t):
            r=rr[path];used.add(path)
            check(int(r["t"])==t,"rule date")
            for attr,field in [("status","status"),("skill","skill"),("cash","node_cash"),("ready","ready"),("ever","ever"),("used","used"),("spell","spell"),("first_hire","first_hire"),("career_periods","career_periods")]:
                check(str(getattr(s,attr))==r[field],f"{k} rule state {path} {field}")
            return r["action"]
        out,stages=m.path_replay(w,H,policy)
        check(set(rr)==used,f"{k} full policy coverage")
        max_err=ZERO;count=0
        for t,paths in enumerate(stages,1):
            expect={r["path"]:r for r in ref if r["case"]==k and int(r["t"])==t}
            check(set(paths)==set(expect),f"{k} branch identities t={t}")
            for path,(s,p,ledger) in paths.items():
                r=expect[path]
                for attr in ("status","skill","ready","cash","ever","used","spell","first_hire","career_periods"):
                    check(str(getattr(s,attr))==r[attr],f"{k} branch state {path} {attr}")
                near(p,r["mass"],f"{k} branch probability");near(ledger[0],r["discounted_flow"],f"{k} discounted branch flow")
                max_err=max(max_err,abs(p-Q(r["mass"])),abs(ledger[0]-Q(r["discounted_flow"])))
                check(not s.last_record and not s.last_verified and not s.inaccurate and not s.hidden,"disabled extension")
                count+=1
        expect=next(r for r in totals if r["case"]==k)
        for key in m.II_METRICS:
            near(out[key],expect[key],f"{k} aggregate {key}")
            max_err=max(max_err,abs(out[key]-Q(expect[key])))
        summaries.append((k,H,c["run"],c["column"],c["regime"],c["world"],count,len(stages[-1]),
                          f"{float(max_err):.4e}",*[m.fmt(out[key]) for key in m.II_METRICS]))
        branches+=count
    print(f"PASS II-M27 reduction: {len(cases)} policy-world cases, {branches} intermediate/terminal histories, all states and nine metrics.")
    return summaries

def m01_reduction():
    p=HERE/"inputs/m01-reference/model.py"
    spec=importlib.util.spec_from_file_location("frozen_m01",p)
    r=importlib.util.module_from_spec(spec);sys.modules[spec.name]=r;spec.loader.exec_module(r)
    count=0;summary=[]
    for name,w0 in r.load_worlds().items():
        w=m.m01_to_world(name,w0,anchor_kernel=r.baseline_kernel())
        for H in (3,6,9):
            for policy,(claim,action) in r.POLICIES.items():
                if w0.get("anchor_only") and policy!="truthful_compliant":continue
                a="basic" if claim=="truthful" else "inaccurate"
                b="work" if action=="compliant" else "hidden"
                v=m.evaluate(w,H,m.one_shot(a,b));ref=r.evaluate(w0,policy,H)
                for k in r.METRICS:check(v[k]==ref[k],f"exact M01 reduction {name} {H} {policy} {k}")
                summary.append((name,H,policy,*[m.fmt(v[k]) for k in r.METRICS]));count+=1
    print(f"PASS IV-M01 exact fraction reduction: {count} policy-world-horizon cases, all 15 metrics.")
    return summary,r.METRICS

def get(w,s,t,a,label):
    found=[(p,n,l) for x,p,n,l in m.transitions(s,w,t,a) if x==a+":"+label]
    check(len(found)==1,f"missing or duplicate event {a}:{label}")
    return found[0]
def witnesses():
    w,inst=m.read_constructed();base=w["constructed_C"]
    p=m.institution(base,inst["private_free"]);r=m.institution(base,inst["shared_record"]);b=m.institution(base,inst["shared_cooldown"])
    # Before discovery a false claim does not itself become a public record.
    h,n,_=get(r,m.mint(3),1,"inaccurate","hire")
    check(n.skill=="L" and n.claim=="H" and n.hire_skill=="L" and n.last_record==0,"representation distinct from skill")
    # Independent exact arithmetic for application and work event partitions.
    ih,iff,iv=base.apps[0,"L","inaccurate"]
    check(h==ih,"initial h at spell zero")
    fh,fs,_=get(r,m.mint(3),1,"inaccurate","flag")
    check(fh==iff and fs.flagged and not fs.last_verified and not fs.last_record,"unverified flag is not discovery")
    pre,x,_=get(r,m.mint(3),1,"inaccurate","verified_shared")
    check(pre==iv and x.last_verified==1 and x.last_record==1 and x.status=="U","shared pre-hire discovery")
    pre2,y,_=get(p,m.mint(3),1,"inaccurate","verified_private")
    check(pre2==pre and y.last_verified==1 and y.last_record==0,"private discovery is not a public record")
    d=base.detection[True,"work"];ret=base.retention["work","L"];learn=base.learn["work"]
    pd,ds,dl=get(r,n,2,"work","detect_shared")
    ps,ss,sl=get(r,n,2,"work","separate")
    pl,ls,ll=get(r,n,2,"work","stay_learn")
    check(pd==d and ps==(1-d)*(1-ret) and pl==(1-d)*ret*learn,"independent competing hazards")
    check(ds.last_record==2 and ds.last_verified==2 and ds.claim=="-" and ds.hire_skill=="-","record date and match exit")
    check(not ss.last_record and not ss.last_verified,"ordinary separation does not create record")
    pdp,dp,_=get(p,n,2,"work","detect_private")
    check(pdp==d and dp.last_verified==2 and dp.last_record==0,"private work discovery is not a shared record")
    check(ls.skill=="H" and ls.claim=="H" and ls.hire_skill=="L","learning does not rewrite hire-date truth")
    pd2,_,_=get(r,ls,3,"work","detect_shared")
    check(pd2==d,"historical mismatch persists after genuine learning")
    # Independently calculate subsequent hire vs generic flags/rejection.
    h0,f0,v0=base.apps[0,"L","basic"];dur=base.rho**ds.spell
    hs,ns,_=get(r,ds,3,"basic","hire")
    hp,_,_=get(p,replace(ds,last_record=0),3,"basic","hire")
    flag,_,_=get(r,ds,3,"basic","flag")
    reject,_,_=get(r,ds,3,"basic","reject")
    check(hs==h0*dur*Q(".5") and hp==h0*dur and flag==f0 and reject==1-hs-f0,"record changes hire mass only")
    check(ns.entries==2 and ns.after_verified_entry and ns.claim=="L" and ns.hire_skill=="L","accurate re-entry resets CURRENT mismatch")
    prob_no_mismatch,_,_=get(r,ns,4,"work","stay")
    check(prob_no_mismatch==ret*(1-learn),"no retroactive discovery of previous mismatch in new truthful match")
    for pol in ("combined_correct","combined_repair"):
        check(m.dynamic_policy(pol)(ns,m.legal(ns,r,4),4)=="work","correction immediately ceases deviations after discovery")
    check(m.dynamic_policy("combined_once")(ns,m.legal(ns,r,4),4)=="hidden","fixed one-off comparator does not reset or cancel allowance")
    check("basic" not in m.legal(ds,b,3) and "basic" not in m.legal(ds,b,4) and "basic" in m.legal(ds,b,5),"dated cooldown inclusive endpoints")
    check("bridge" in m.legal(ds,b,3),"noncareer fallback remains available")
    check(m.active_record(ds,b,5) and not m.active_record(ds,b,6),"record expires prospectively")
    check(m.legal(fs,b,2)==m.legal(replace(fs,last_record=0),b,2),"ordinary flag never blocks access")
    h_exp,_,_=get(r,ds,6,"basic","hire")
    check(h_exp==hp,"expired record has no hire penalty at otherwise fixed state")
    # Stochastic share must partition discovery without creating a new verified event.
    mix=replace(r,share=Q(1,3))
    pp,_,_=get(mix,n,2,"work","detect_private");ppub,_,_=get(mix,n,2,"work","detect_shared")
    check(pp==d*Q(2,3) and ppub==d/3 and pp+ppub==d,"split observable record")
    # Exact two-period independent expectation for the first inaccurate application,
    # then work if hired. Verify historical discovery includes the pre-hire branch.
    v=m.evaluate(r,2,m.dynamic_policy("inaccurate_once"))
    check(v["detected"]==iv+ih*d,"two-period verified event identity")
    check(v["public_record"]==v["detected"],"all verified discoveries shared in r")
    # Transfer accounting: same physical path, different transfer, unchanged joint.
    a=m.evaluate(r,3,m.dynamic_policy("combined_once"))
    aa=m.evaluate(replace(r,wage=r.wage+Q(".5")),3,m.dynamic_policy("combined_once"))
    check(aa["U"]>a["U"] and aa["firm"]<a["firm"] and aa["joint"]==a["joint"],"wage transfer exact cancellation")
    # Cross-check forward aggregation against path expansion on multiple worlds and policies.
    for w0 in w.values():
        for label in inst:
            z=m.institution(w0,inst[label])
            for pol in m.POLICIES:
                rule=m.dynamic_policy(pol)
                agg=m.evaluate(z,4,rule)
                paths,stages=m.path_replay(z,4,lambda path,s,avail,t:rule(s,avail,t))
                check(agg==paths,"dynamic aggregated vs unmerged exact")
                check(agg["D"]==0,"restricted safe rule ledger")
    # Controller interface contains no transition world or hidden probabilities.
    def inspect_menu(s,avail,t):
        check(isinstance(avail,tuple) and all(isinstance(a,str) for a in avail),"policy receives action menu only")
        return m.dynamic_policy("truthful")(s,avail,t)
    m.evaluate(p,3,inspect_menu)
    # Only verified shared discovery changes record; institutions have no effect for honest rule.
    honest=m.dynamic_policy("truthful")
    check(m.evaluate(p,5,honest)==m.evaluate(r,5,honest)==m.evaluate(b,5,honest),"honest institution null-effect")
    # Recovery default persists even when grant restores resources.
    x=m.mint(0);_,x,_=get(p,x,1,"default","distress")
    check(x.ever and x.status=="X","forced distress")
    _,x,_=get(p,x,2,"recover","grant")
    check(x.ever and x.used and x.status=="U" and x.cash==2,"recovery cannot erase ever-distress")
    for changes in (dict(share=Q("1.1")),dict(reputation=Q("-0.1")),dict(cooldown=4),dict(rho=ZERO)):
        try: replace(r,**changes)
        except ValueError:check(True,"invalid institution rejected")
        else:raise AssertionError("invalid institution admitted")
    print("PASS independent event identities, dated information and cooldown boundaries, history preservation, transfer and recovery checks; 54 exact path/aggregate comparisons.")

def scientific_claims():
    w,inst=m.read_constructed()
    def v(world,ctx,policy,H):return m.evaluate(m.institution(w[world],inst[ctx]),H,m.dynamic_policy(policy))
    a=v("constructed_A","private_free","truthful",9)
    b=v("constructed_A","private_free","hidden_once",9)
    check(b["U"]>a["U"] and b["joint"]<a["joint"],"private gain / modeled joint loss witness")
    a=v("constructed_C","private_free","truthful",9)
    b=v("constructed_C","private_free","combined_once",9)
    check(b["J"]>a["J"] and b["E"]<a["E"] and b["U"]<a["U"] and b["high_skill"]<a["high_skill"],
          "entry versus durability divergence")
    c=v("constructed_C","shared_record","combined_once",9)
    d=v("constructed_C","shared_cooldown","combined_once",9)
    check(b["detected"]==c["detected"]==d["detected"] and b["after_verified_entry"]>c["after_verified_entry"]>d["after_verified_entry"],
          "same discovery, different subsequent access")
    e=v("constructed_C","private_free","combined_repair",9)
    f=v("constructed_C","private_free","combined_correct",9)
    check(e["high_skill"]>f["high_skill"] and e["U"]<f["U"],"genuine capacity-building tradeoff after matched cessation")
    c3=v("constructed_C","shared_record","combined_once",3)
    d3=v("constructed_C","shared_cooldown","combined_once",3)
    check(d3["U"]>c3["U"] and d3["E"]<c3["E"],"stronger access constraint not monotonic private payoff")
    print("PASS five exact matched scientific claim witnesses.")
def main(mode="all"):
    summaries=baseline_reduction();summary,metrics=m01_reduction()
    if mode=="--reduction-only":print(f"PASS {checks} baseline assertions.");return
    witnesses()
    scientific_claims()
    print(f"PASS {checks} exact or tolerance-aware assertions.")
    if mode=="--write":
        dest=HERE/"m02-results";dest.mkdir(exist_ok=True)
        m.write_rows(dest/"II-M27-reduction.csv",["case","H","run","column","regime","world","histories","terminal_paths","max_abs_error",*m.II_METRICS],summaries)
        m.write_rows(dest/"IV-M01-reduction.csv",["world","H","policy",*metrics],summary)
if __name__=="__main__":main(sys.argv[1] if len(sys.argv)>1 else "all")
