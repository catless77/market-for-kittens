"""Generate certified employer/welfare epsilon-constraint frontiers.
All response cells are frozen M10 cells, independently regenerated here.
Proof leaves have short rational thresholds; root scope is explicit."""
from collections import defaultdict
from itertools import product
from pathlib import Path
import csv
import model11 as v
from model11 import Q,Z,O,B,P
m=v.m
R=v.HERE/"m11-results"
def read(path):
    with open(path,newline="") as f:return list(csv.DictReader(f))
def write(name,rows,fields=None):
    with open(R/name,"w",newline="") as f:
        w=csv.DictWriter(f,fields or list(rows[0]),lineterminator="\n");w.writeheader();w.writerows(rows)
def ys(x):return ":".join(map(str,x))
def sig(rr):return ";".join(s+":"+"|".join("+".join(ab) for ab in r) for s,r in rr.items())
def witness(games,p,q,k,tech):
    cs=m.n.cells(games,p);fee=m.n.fee(tech,q)
    w=[];f=[];j=[];e=[];coop=[]
    for iv,rr in cs:
        if iv.hi<q or iv.hi==q and not iv.hc:continue
        for sc,rs in rr.items():
            assert rs
            for ab in rs:
                z=games[sc][ab];assert z.prod and not z.harm
                for d in m.n.profile_lines(z,p):
                    w.extend([k-m.n.val(d,max(q,iv.lo)),k-m.n.val(d,iv.hi)])
                f.append(z.f[0]-z.ff-p*z.d-fee*z.d-2*k)
                j.append(z.j-2*z.uf-z.ff-fee*z.d)
                e.append(z.error);coop.append(z.coop)
    assert w and min(w)>=0 and min(f)>=0
    return dict(worker_margin=min(w),firm_margin=min(f),joint_margin=min(j),false_victims=max(e),all_cooperate=int(all(coop)))
def old_contract(old):
    fields=("schedule","team_rate","pool","q0","signing","worker_margin","firm_margin","joint_margin","false_victims","all_cooperate")
    w={k:(old[k] if k=="schedule" else int(old[k]) if k=="all_cooperate" else Q(old[k])) for k in fields}
    w.update(cell="",origin="M10")
    return w
def check_witness(w,families,tech,cap):
    ww=witness(families[w["schedule"],Q(w["team_rate"])][0],Q(w["pool"]),Q(w["q0"]),Q(w["signing"]),tech)
    for k,val in ww.items():
        if k in w:assert Q(w[k])==val,(k,w[k],val)
    assert ww["false_victims"]<=cap
    assert 0<=Q(w["pool"])<=P and B<=Q(w["q0"])<=O and Z<=Q(w["signing"])<=m.CAP
    return dict(**{k:x for k,x in w.items() if k not in ww},**ww)
def solve(families,tech,obj,floor,screen,seed,tol,cfg,key):
    best=dict(seed);inc=Q(seed[obj+"_margin"])
    proof=[];nodes=roots=0
    ss=seed["schedule"];tt=Q(seed["team_rate"]);p=Q(seed["pool"])
    order=sorted(families,key=lambda a:(a!=(ss,tt),a[0]!="low_burden",a))
    for sch,t in order:
        _,rows=families[sch,t]
        todo=[(i,r) for i,r in enumerate(rows) if r["suffix"]=="SCREEN_PASS" and (screen=="productive" or r["coop"])]
        todo.sort(key=lambda ir:(not ir[1]["l"]<=p<=ir[1]["r"],ir[0]))
        for i,row in todo:
            roots+=1
            def improve(xy,k,f,j):
                nonlocal best
                pp,yy=xy;qq=yy/pp if pp else B
                best=dict(schedule=sch,team_rate=t,cell=i,pool=pp,q0=qq,signing=k,origin="M11",firm_margin=f,joint_margin=j,all_cooperate=int(row["coop"]))
            inc,ll,nn=v.optimize_root(row,tech,obj,floor,inc,tol,cfg["max_depth"],cfg["max_nodes_per_root"],improve)
            nodes+=nn
            for path,kind,upper in ll:
                proof.append(dict(**key,proof_scope=screen,schedule=sch,team_rate=t,cell=i,path=path,kind=kind,upper=upper))
    ub=max([inc,*[z["upper"] for z in proof]])
    summary=dict(**key,proof_scope=screen,roots=roots,nodes=nodes,leaves=len(proof),residuals=sum(z["kind"]=="RESIDUAL" for z in proof),proof_upper=ub)
    return best,inc,ub,proof,summary
def finalize(w,screen,proof_scope,rawub,old_bounds,obj,floor,key,common_ref,tol):
    # Reuse frozen global bound as well as newly verified constrained cover.
    refother="firm" if obj=="joint" else "joint"
    glo,ghi=old_bounds[screen,obj]
    o_lo,o_hi=old_bounds[screen,refother]
    lower=Q(w[obj+"_margin"]);upper=min(rawub,ghi)
    assert lower<=upper and v.valid(Q(w["signing"]),Q(w["firm_margin"]),Q(w["joint_margin"]),obj,floor)
    f,j=Q(w["firm_margin"]),Q(w["joint_margin"])
    fl,fu=old_bounds[screen,"firm"];jl,ju=old_bounds[screen,"joint"]
    assert f<=fu and j<=ju
    assert screen=="productive" or w["all_cooperate"]
    # For optimal constrained objective relative to the unconstrained optimum:
    # both the constrained and unconstrained suprema have certified intervals.
    losslo=max(Z,O-upper/glo);losshi=max(Z,O-lower/ghi)
    assert losslo<=losshi
    clean={k:w[k] for k in ("schedule","team_rate","cell","pool","q0","signing","origin","worker_margin","firm_margin","joint_margin","false_victims","all_cooperate")}
    return dict(**key,screen=screen,proof_scope=proof_scope,floor=floor,common_anchor=common_ref[0],common_upper=common_ref[1],floor_share_guaranteed=floor/o_hi,lower=lower,proof_upper=rawub,upper=upper,gap=upper-lower,qualification="GAP_CERTIFIED" if upper-lower<=tol else "BOUNDED_RESIDUAL",objective_loss_lb=losslo,objective_loss_ub=losshi,firm_share_lb=f/fu,firm_share_ub=min(O,f/fl),joint_share_lb=j/ju,joint_share_ub=min(O,j/jl),x=4*Q(w["q0"])-3,fee=w["fee"],**clean)
def run():
    cfg=v.cfg();tol=Q(cfg["absolute_objective_gap"]);des=m.n.design()
    groups={z["name"]:z for z in m.m.design()["groups"]};data=m.m.load()
    prior={(z["group"],z["technology"],z["screen"],z["objective"]):z for z in read(v.REF/"m10-results/selection.csv")}
    frozen=defaultdict(list)
    for z in read(v.REF/"m10-results/response-cells.csv"):frozen[z["group"],z["schedule"],z["team_rate"]].append(z)
    out=[];proof=[];summaries=[];bands=[];team_summary=[];team_proof=[]
    for gn in des["groups"]:
        cap=Q(groups[gn]["false_cap"]);families={}
        for sch,t0 in product(des["schedules"],des["team_rates"]):
            t=Q(t0);games=m.n.group_games(data,groups[gn],sch,t);rows=m.decompose(games,cap)
            old=frozen.pop((gn,sch,str(t)));assert len(rows)==len(old)
            for i,(r,z) in enumerate(zip(rows,old)):
                rec=dict(group=gn,schedule=sch,team_rate=t,cell=i,p_lo=r["l"],p_hi=r["r"],y_lo=ys(r["lo"]),y_hi=ys(r["hi"]),polygon=m.g.poly_text(r["cell"]),status=r["status"],suffix=r["suffix"],all_cooperate=int(r["coop"]),false_victims=r["error"],responses=sig(r["rr"]))
                assert {k:str(x) for k,x in rec.items()}==z
            families[sch,t]=games,rows
        print("frozen geometry",gn,sum(len(z[1]) for z in families.values()),flush=True)
        for tech in des["technologies"]:
            name=tech["name"]
            old_bounds={};candidates=[]
            for sc,obj in product(("productive","cooperative"),("firm","joint")):
                r=prior.pop((gn,name,sc,obj));assert r["qualification"]=="GAP_CERTIFIED"
                old_bounds[sc,obj]=(Q(r["lower"]),Q(r["upper"]))
                w=check_witness(old_contract(r),families,tech,cap);assert Q(w[obj+"_margin"])==Q(r["lower"])
                candidates.append(w)
            # Same floors for both screens. Use max U across both for genuine
            # retention guarantee and min L as a shared feasible endpoint.
            for direction,obj,ratios in (("firm_floor","joint",cfg["firm_retention_ratios"]),("welfare_floor","firm",cfg["welfare_retention_ratios"])):
                focus=cfg["exploratory_focus"]
                if direction=="welfare_floor" and gn==focus["group"] and name==focus["technology"]:
                    ratios=[str(x) for x in sorted(set(map(Q,ratios+focus["welfare_ratios"])))]
                other="firm" if obj=="joint" else "joint"
                anchor=min(old_bounds[sc,other][0] for sc in ("productive","cooperative"))
                refupper=max(old_bounds[sc,other][1] for sc in ("productive","cooperative"))
                levels=v.levels(ratios,anchor,refupper)
                assert cfg["include_anchor"]
                local={sc:[] for sc in ("productive","cooperative")}
                # Descending floors let a tighter-floor witness seed every
                # later, looser-floor problem. Prior results in either direction
                # are also eligible; no extrapolated seed is accepted.
                for level,floor in reversed(levels):
                    key=dict(group=gn,technology=name,direction=direction,level=level)
                    ps=v.feasible_seed(candidates,obj,floor,"productive")
                    pb,pl,pu,pp,psu=solve(families,tech,obj,floor,"productive",ps,tol,cfg,key)
                    pb=check_witness(pb,families,tech,cap);assert Q(pb[obj+"_margin"])==pl
                    pb["fee"]=m.n.fee(tech,Q(pb["q0"]))
                    candidates.append(pb);proof.extend(pp);summaries.append(psu)
                    pr=finalize(pb,"productive","productive",pu,old_bounds,obj,floor,key,(anchor,refupper),tol)
                    # A product-screen bound applies to its cooperative subset.
                    cb=v.feasible_seed(candidates,obj,floor,"cooperative")
                    cl=Q(cb[obj+"_margin"])
                    if min(pu,old_bounds["cooperative",obj][1])-cl<=tol:
                        cb=check_witness(cb,families,tech,cap)
                        cb["fee"]=m.n.fee(tech,Q(cb["q0"]))
                        cr=finalize(cb,"cooperative","productive",pu,old_bounds,obj,floor,key,(anchor,refupper),tol)
                    else:
                        cb,cl,cu,cp,csu=solve(families,tech,obj,floor,"cooperative",cb,tol,cfg,key)
                        cb=check_witness(cb,families,tech,cap);assert Q(cb[obj+"_margin"])==cl
                        cb["fee"]=m.n.fee(tech,Q(cb["q0"]))
                        proof.extend(cp);summaries.append(csu);candidates.append(cb)
                        cr=finalize(cb,"cooperative","cooperative",cu,old_bounds,obj,floor,key,(anchor,refupper),tol)
                    for z in (pr,cr):out.append(z);local[z["screen"]].append(z)
                    print("frontier",gn,name,direction,level,
                          "floor",format(float(floor),".7f"),
                          "prod",format(float(pr["lower"]),".8f"),"coop",format(float(cr["lower"]),".8f"),
                          "gap",format(float(max(pr["gap"],cr["gap"])),".8f"),
                          "roots",psu["roots"],"reuse",cr["proof_scope"]=="productive",flush=True)
                for sc,rs in local.items():
                    rs=sorted(rs,key=lambda z:z["floor"])
                    for a,b in zip(rs,rs[1:]):
                        lb,ub=v.band(a,b)
                        bands.append(dict(group=gn,technology=name,direction=direction,screen=sc,low_level=a["level"],high_level=b["level"],floor_lo=a["floor"],floor_hi=b["floor"],value_lb=lb,value_ub=ub,width=ub-lb))
            # Restricted team-rate counterfactual, H3 convex, 99% welfare floor.
            tc=cfg["restricted_team_case"]
            if gn==tc["group"] and name==tc["technology"]:
                target=next(z for z in out if z["group"]==gn and z["technology"]==name and z["direction"]=="welfare_floor" and z["screen"]=="cooperative" and z["level"]==tc["ratio"])
                jt=Q(target["floor"])
                tests=[("W99_FEASIBILITY",Z,jt),("W99_NEAR_BEST_FIRM",max(Z,m.grid_floor(Q(target["lower"])-tol)),jt)]
                for extra in tc["additional_welfare_tests"]:
                    longer=next(z for z in out if z["group"]==gn and z["technology"]==name and z["direction"]=="welfare_floor" and z["screen"]=="cooperative" and z["level"]==extra["ratio"])
                    tests.append((extra["test"],Z,Q(longer["floor"])))
                for test,ft,jt in tests:
                    roots=nodes=residuals=common=0
                    for (sch,t),(games,rows) in families.items():
                        if t!=Q(tc["team_rate"]):continue
                        for i,row in enumerate(rows):
                            if row["suffix"]!="SCREEN_PASS":continue
                            roots+=1
                            ll,nn=m.conflict_root(row,tech,ft,jt,cfg["max_depth"],cfg["max_nodes_per_root"]);nodes+=nn
                            for path,kind,p,y,k in ll:
                                residuals+=kind=="RESIDUAL";common+=kind=="COMMON_WITNESS"
                                team_proof.append(dict(test=test,schedule=sch,team_rate=t,cell=i,path=path,kind=kind,pool=p,y0=y,signing=k))
                    verdict="EXCLUDED" if not residuals and not common else "COMMON_WITNESS" if common else "BOUNDED_RESIDUAL"
                    team_summary.append(dict(test=test,group=gn,technology=name,restricted_team_rate=Q(tc["team_rate"]),firm_threshold=ft,joint_threshold=jt,roots=roots,nodes=nodes,leaves=(nodes+roots)//2,residuals=residuals,common_witnesses=common,verdict=verdict))
                    print("restricted team",test,verdict,"roots",roots,flush=True)
    assert not frozen and not prior
    for name,rows in [("frontier.csv",out),("frontier-bands.csv",bands),("proof-summary.csv",summaries),("proof-leaves.csv",proof),("team-restriction-summary.csv",team_summary),("team-restriction-proof.csv",team_proof)]:
        write(name,rows);print(name,len(rows),flush=True)
if __name__=="__main__":run()
