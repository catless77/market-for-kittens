"""Independent raw-moment/certificate verifier for M11.
No import of M11 or M10 primary solver. Reuses the frozen, separate M10
audit's exact geometry/ledger functions; independently forms the new
epsilon-constraint inequalities, validates seeds and replays all M10
benchmark proof covers and all M11 proof covers.
"""
from pathlib import Path
from fractions import Fraction as Q
from itertools import product
from collections import defaultdict
import csv,json,importlib.util
ROOT=Path(__file__).resolve().parent
REF=ROOT/"inputs/m10-reference";M09=REF/"inputs/m09-reference";M08=M09/"inputs/m08-reference"
RESULT=ROOT/"m11-results"
spec=importlib.util.spec_from_file_location("frozen_independent_m10_audit",REF/"audit.py")
a=importlib.util.module_from_spec(spec);spec.loader.exec_module(a)
Z=a.Z;O=a.O;CAP=a.CAP;B=a.B
N=0;CACHE_HITS=0;CLIPS=0
def eq(x,y,label):
    global N
    assert x==y,(label,x,y);N+=1
def check(x,label):eq(bool(x),True,label)
def read(path):
    with open(path,newline="") as f:return list(csv.DictReader(f))
def keyed(rows,fields):
    out={}
    for z in rows:
        k=tuple(z[x] for x in fields);check(k not in out,"unique key");out[k]=z
    return out
def keygroup(rows,fields):
    out=defaultdict(list)
    for z in rows:out[tuple(z[x] for x in fields)].append(z)
    return out
def ledger_lines(z,fee):
    cap=[a.sub((CAP,Z,Z),l) for l in z["lower"]]
    firm0={a.sub((w[1],-w[3],Z),a.mul(fee,w[3])) for w in z["zs"]}
    joint={a.sub((w[2],Z,Z),a.mul(fee,w[3])) for w in z["zs"]}
    firm={a.sub(f,a.mul(l,2)) for f in firm0 for l in z["lower"]}
    return cap,firm,joint
def frontier_leaf(z,tech,poly,row,obj,floor,cache=None):
    """Check a simultaneous target, including the fixed other-objective floor.
    Memoization only uses a previously proved exclusion of a superset on the
    identical root/node/technology; no numerical approximations.
    """
    global CACHE_HITS,CLIPS
    target=Q(row["upper"]);check(target>=0 and floor>=0,"nonnegative proof thresholds")
    fee=a.outer_fee(tech,poly,z["poly"])
    if row["kind"]=="RESIDUAL":
        _,firm,joint=ledger_lines(z,fee)
        objls=firm if obj=="firm" else joint
        b=min(max(a.a(l,p) for p in poly) for l in objls)
        check(b<=target,"residual valid upper bound");return
    eq(row["kind"],"BOUND","bound leaf tag")
    ft,jt=(floor,target) if obj=="joint" else (target,floor)
    # Both required objectives must be enforced; lowering either is an
    # optimistic relaxation. A verified easier pair excludes a harder pair.
    ck=(id(z),tech["name"],tuple(poly))
    prev=cache.get(ck,[]) if cache is not None else []
    if any(f<=ft and j<=jt for f,j in prev):
        CACHE_HITS+=1;check(True,"monotone proof subset implication");return
    cap,firm,joint=ledger_lines(z,fee)
    constraints=cap+[a.sub(f,(ft,Z,Z)) for f in firm]+[a.sub(j,(jt,Z,Z)) for j in joint]
    pts=a.intersect(poly,constraints);CLIPS+=1
    check(not pts or not a.inroot(z["row"],a.center(pts)),"exact simultaneous floor/target exclusion")
    if cache is not None:
        cache[ck]=[(f,j) for f,j in prev if not (ft<=f and jt<=j)]+[(ft,jt)]
def direct_values(g,z,tech,cap,sc):
    p,q,k=map(Q,(z["pool"],z["q0"],z["signing"]))
    ww=a.direct(g,p,q,k,tech,cap,sc)
    fields=("worker_margin","firm_margin","joint_margin","false_victims","all_cooperate")
    for x,val in zip(fields,ww):eq(Q(z[x]),val,"direct exact witness "+x)
    return ww
def replay_prior(gn,tech,families,prior,prior_summ,prior_leaves,cap):
    name=tech["name"];bounds={};seeds=[]
    for sc,obj in product(("productive","cooperative"),("firm","joint")):
        key=(gn,name,sc,obj);s=prior.pop(key);su=prior_summ.pop(key)
        eq(s["qualification"],"GAP_CERTIFIED","prior qualification")
        roots=nn=nl=res=0;maxub=Z
        for (sch,t),(g,zs) in families.items():
            for i,z in enumerate(zs):
                kk=key+(sch,t,str(i))
                if z["suffix"]!="SCREEN_PASS" or sc=="cooperative" and not z["coop"]:
                    check(kk not in prior_leaves,"prior rejected root has no proof");continue
                ls=prior_leaves.pop(kk);roots+=1;nl+=len(ls);res+=sum(r["kind"]=="RESIDUAL" for r in ls)
                nn+=a.audit_tree(z,ls,tech,obj);maxub=max(maxub,*[Q(r["upper"]) for r in ls])
        for val,k in ((roots,"roots"),(nn,"nodes"),(nl,"leaves"),(res,"residuals")):eq(val,int(su[k]),"frozen M10 proof count")
        g,zs=families[s["schedule"],s["team_rate"]]
        values=direct_values(g,s,tech,cap,sc)
        lower,upper=Q(s["lower"]),Q(s["upper"])
        eq(lower,values[1 if obj=="firm" else 2],"frozen M10 lower bound")
        eq(upper,max(lower,maxub,Q(s["m09_sup"])),"frozen M10 upper bound")
        check(Q(s["m09_sup"])<=max(lower,maxub),"prior cover includes M09")
        check(0<lower<=upper and upper-lower<=Q(1,100000),"replayed M10 gap")
        bounds[sc,obj]=(lower,upper);seeds.append(s)
    return bounds,seeds
def proof_case(key,scope,obj,floor,tech,families,proof,summary,selected,cache):
    su=summary.pop(key+(scope,));roots=nodes=nl=res=0;ceiling=Z
    for (sch,t),(g,zs) in families.items():
        for i,z in enumerate(zs):
            kk=key+(scope,sch,t,str(i))
            if z["suffix"]!="SCREEN_PASS" or scope=="cooperative" and not z["coop"]:
                check(kk not in proof,"rejected root has no proof");continue
            ls=proof.pop(kk);roots+=1;nl+=len(ls);res+=sum(r["kind"]=="RESIDUAL" for r in ls)
            nodes+=a.audit_tree(z,ls,tech,None,lambda z,poly,row:frontier_leaf(z,tech,poly,row,obj,floor,cache))
            ceiling=max(ceiling,*[Q(r["upper"]) for r in ls])
    for n,k in ((roots,"roots"),(nodes,"nodes"),(nl,"leaves"),(res,"residuals")):eq(n,int(su[k]),"M11 proof cover "+k)
    ub=max(ceiling,Q(selected["lower"]))
    eq(ub,Q(su["proof_upper"]),"summary upper from complete proof cover")
    return ub,res
def main():
    des=json.loads((M09/"inputs/design.json").read_text());cfg=json.loads((ROOT/"inputs/design.json").read_text())
    groups={g["name"]:g for g in json.loads((M08/"inputs/design.json").read_text())["groups"]}
    data=a.data_load();tol=Q(cfg["absolute_objective_gap"])
    rrows=keygroup(read(REF/"m10-results/response-cells.csv"),("group","schedule","team_rate"))
    oldfields=("group","technology","screen","objective")
    prior=keyed(read(REF/"m10-results/selection.csv"),oldfields)
    prior_summ=keyed(read(REF/"m10-results/proof-summary.csv"),oldfields)
    prior_leaves=keygroup(read(REF/"m10-results/proof-leaves.csv"),oldfields+("schedule","team_rate","cell"))
    fields=("group","technology","direction","level")
    sel=keyed(read(RESULT/"frontier.csv"),fields+("screen",))
    summary=keyed(read(RESULT/"proof-summary.csv"),fields+("proof_scope",))
    proof=keygroup(read(RESULT/"proof-leaves.csv"),fields+("proof_scope","schedule","team_rate","cell"))
    bands=keyed(read(RESULT/"frontier-bands.csv"),("group","technology","direction","screen","low_level","high_level"))
    team_summary=keyed(read(RESULT/"team-restriction-summary.csv"),("test",))
    team_proof=keygroup(read(RESULT/"team-restriction-proof.csv"),("test","schedule","team_rate","cell"))
    for gn in des["groups"]:
        cap=Q(groups[gn]["false_cap"]);families={};cache={}
        for sch,t0 in product(des["schedules"],des["team_rates"]):
            t=Q(t0);g=a.make_games(data,groups[gn],sch,t)
            families[sch,str(t)]=(g,a.audit_family(rrows.pop((gn,sch,str(t))),g,cap))
        print("PASS frozen independent geometry",gn,flush=True)
        for tech in des["technologies"]:
            name=tech["name"]
            old_bounds,seeds=replay_prior(gn,tech,families,prior,prior_summ,prior_leaves,cap)
            print("PASS replay M10 benchmark proof",gn,name,flush=True)
            selected={}
            for direction,obj,ratios in (("firm_floor","joint",cfg["firm_retention_ratios"]),("welfare_floor","firm",cfg["welfare_retention_ratios"])):
                focus=cfg["exploratory_focus"]
                if direction=="welfare_floor" and gn==focus["group"] and name==focus["technology"]:
                    ratios=[str(x) for x in sorted(set(map(Q,ratios+focus["welfare_ratios"])))]
                other="firm" if obj=="joint" else "joint"
                anchor=min(old_bounds[sc,other][0] for sc in ("productive","cooperative"))
                refupper=max(old_bounds[sc,other][1] for sc in ("productive","cooperative"))
                levels=[(str(Q(x)),Q(x)*refupper) for x in ratios]+[("anchor",anchor)]
                check(cfg["include_anchor"] and levels[0]==("0",Z) and all(levels[i][1]<levels[i+1][1] for i in range(len(levels)-1)),"exact common floor roster")
                for level,floor in levels:
                    key=(gn,name,direction,level)
                    pr=sel.pop(key+("productive",));cr=sel.pop(key+("cooperative",))
                    eq(pr["proof_scope"],"productive","productive proof scope")
                    pu,res=proof_case(key,"productive",obj,floor,tech,families,proof,summary,pr,cache)
                    if cr["proof_scope"]=="productive":cu=pu
                    else:
                        eq(cr["proof_scope"],"cooperative","cooperative separate proof scope")
                        cu,_=proof_case(key,"cooperative",obj,floor,tech,families,proof,summary,cr,cache)
                    for sc,s,rawub in (("productive",pr,pu),("cooperative",cr,cu)):
                        eq(Q(s["floor"]),floor,"fixed objective floor")
                        eq(Q(s["common_anchor"]),anchor,"common feasible anchor")
                        eq(Q(s["common_upper"]),refupper,"common certified upper")
                        g,zs=families[s["schedule"],s["team_rate"]]
                        p,q,k=map(Q,(s["pool"],s["q0"],s["signing"]))
                        if s["origin"]=="M11":
                            z=zs[int(s["cell"])];check(a.inroot(z["row"],(p,p*q)),"exact M11 selected floor cell")
                            eq(z["suffix"],"SCREEN_PASS","selected root admitted")
                            if sc=="cooperative":check(z["coop"],"selected cooperative root")
                        else:
                            eq(s["origin"],"M10","frozen seed origin")
                            check(any(all(s[x]==w[x] for x in ("schedule","team_rate","pool","q0","signing")) for w in seeds),"unchanged M10 contract")
                        ww=direct_values(g,s,tech,cap,sc);f,j=ww[1],ww[2]
                        check((f if obj=="joint" else j)>=floor,"direct fixed objective retention")
                        eq(Q(s["x"]),4*q-3,"investment normalization");eq(Q(s["fee"]),a.cost(tech,q),"exact technology fee")
                        lower=Q(s["lower"]);upper=Q(s["upper"])
                        eq(lower,j if obj=="joint" else f,"exact feasible lower bound")
                        eq(Q(s["proof_upper"]),rawub,"new proof upper")
                        glo,ghi=old_bounds[sc,obj];olo,ohi=old_bounds[sc,other]
                        eq(upper,min(rawub,ghi),"global constrained upper")
                        check(lower<=upper,"nonempty objective bounds")
                        eq(Q(s["gap"]),upper-lower,"absolute frontier gap")
                        eq(s["qualification"],"GAP_CERTIFIED" if upper-lower<=tol else "BOUNDED_RESIDUAL","frontier qualification verdict")
                        eq(Q(s["floor_share_guaranteed"]),floor/ohi,"guaranteed share of unknown true maximum")
                        if level!="anchor":check(floor>=Q(level)*ohi,"ratio floor conservatively guarantees share")
                        eq(Q(s["objective_loss_lb"]),max(Z,O-upper/glo),"certified minimum proportional objective loss")
                        eq(Q(s["objective_loss_ub"]),max(Z,O-lower/ghi),"certified maximum proportional objective loss")
                        fl,fu=old_bounds[sc,"firm"];jl,ju=old_bounds[sc,"joint"]
                        check(f<=fu and j<=ju,"benchmark upper consistency")
                        for vv,x in ((f/fu,"firm_share_lb"),(min(O,f/fl),"firm_share_ub"),(j/ju,"joint_share_lb"),(min(O,j/jl),"joint_share_ub")):eq(Q(s[x]),vv,"guaranteed actual share "+x)
                        selected[direction,sc,level]=s
                    check(Q(cr["lower"])<=Q(pr["upper"]),"cooperative subset of productive domain")
                    print("PASS frontier",gn,name,direction,level,"scope",cr["proof_scope"],flush=True)
                for sc in ("productive","cooperative"):
                    for (l,ll),(h,hh) in zip(levels,levels[1:]):
                        a0=selected[direction,sc,l];a1=selected[direction,sc,h]
                        r=bands.pop((gn,name,direction,sc,l,h))
                        eq(Q(r["floor_lo"]),ll,"band lower floor")
                        eq(Q(r["floor_hi"]),hh,"band upper floor")
                        lb=Q(a1["lower"]);ub=Q(a0["upper"])
                        check(lb<=ub,"monotone value interval")
                        eq(Q(r["value_lb"]),lb,"band higher-floor witness")
                        eq(Q(r["value_ub"]),ub,"band lower-floor bound")
                        eq(Q(r["width"]),ub-lb,"band width")
            # Restricted team-rate test on all productive roots of the H3
            # convex zero-team menu, including direct check of each common witness.
            tc=cfg["restricted_team_case"]
            if gn==tc["group"] and name==tc["technology"]:
                target=selected["welfare_floor","cooperative",tc["ratio"]]
                jt=Q(target["floor"])
                tests=[("W99_FEASIBILITY",Z,jt),("W99_NEAR_BEST_FIRM",max(Z,Q((Q(target["lower"])-tol)*10**9//1,10**9)),jt)]
                for extra in tc["additional_welfare_tests"]:
                    longer=selected["welfare_floor","cooperative",extra["ratio"]]
                    tests.append((extra["test"],Z,Q(longer["floor"])))
                for test,ft,jt in tests:
                    r=team_summary.pop((test,));eq(Q(r["firm_threshold"]),ft,"restricted team firm target");eq(Q(r["joint_threshold"]),jt,"restricted team joint target");eq(Q(r["restricted_team_rate"]),Q(tc["team_rate"]),"restricted team rate")
                    eq((r["group"],r["technology"]),(gn,name),"restricted team reference")
                    roots=nodes=nl=res=common=cooperative_common=0
                    for (sch,t),(g,zs) in families.items():
                        for i,z in enumerate(zs):
                            kk=(test,sch,t,str(i))
                            if Q(t)!=Q(tc["team_rate"]) or z["suffix"]!="SCREEN_PASS":
                                check(kk not in team_proof,"restricted rejected root has no proof");continue
                            ls=team_proof.pop(kk);roots+=1;nl+=len(ls)
                            res+=sum(x["kind"]=="RESIDUAL" for x in ls)
                            common+=sum(x["kind"]=="COMMON_WITNESS" for x in ls)
                            nodes+=a.audit_tree(z,ls,tech,None,lambda z,poly,row:a.conflict_check(z,tech,poly,row,ft,jt))
                            for x in ls:
                                if x["kind"]!="COMMON_WITNESS":continue
                                p,y,k=map(Q,(x["pool"],x["y0"],x["signing"]));q=y/p if p else B
                                direct=a.direct(g,p,q,k,tech,cap,"cooperative" if z["coop"] else "productive")
                                check(direct[1]>=ft and direct[2]>=jt,"actual restricted team witness")
                                cooperative_common+=direct[4]
                    for val,k in ((roots,"roots"),(nodes,"nodes"),(nl,"leaves"),(res,"residuals"),(common,"common_witnesses")):eq(val,int(r[k]),"restricted proof roster "+k)
                    eq(r["verdict"],"EXCLUDED" if not res and not common else "COMMON_WITNESS" if common else "BOUNDED_RESIDUAL","restricted proof verdict")
                    print("PASS restricted team proof",test,r["verdict"],"cooperative witnesses",cooperative_common,flush=True)
    check(not rrows and not prior and not prior_summ and not prior_leaves and not sel and not summary and not proof and not bands and not team_summary and not team_proof,"all proof and frontier rosters consumed")
    print("PASS",N+a.N,"independent exact topology/ledger/leaf/witness/frontier assertions; new clips",CLIPS,"monotone proof implications",CACHE_HITS,flush=True)
if __name__=="__main__":main()
