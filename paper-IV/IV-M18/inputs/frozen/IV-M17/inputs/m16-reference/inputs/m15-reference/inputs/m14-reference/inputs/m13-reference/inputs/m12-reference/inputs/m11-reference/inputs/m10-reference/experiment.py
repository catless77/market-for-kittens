"""Generate full continuous proof roster and rational feasible contracts."""
from collections import defaultdict,Counter
from pathlib import Path
from itertools import product
import csv
import model10 as v
from model10 import Q,Z,O,B,P
R=v.HERE/"m10-results"
def read(path):
    with open(path,newline="") as f:return list(csv.DictReader(f))
def write(name,rows,fields=None):
    with open(R/name,"w",newline="") as f:
        w=csv.DictWriter(f,fields or list(rows[0]),lineterminator="\n");w.writeheader();w.writerows(rows)
def fmt(x):return str(x)
def ys(x):return ":".join(map(str,x))
def sig(rr):return ";".join(s+":"+"|".join("+".join(ab) for ab in r) for s,r in rr.items())
def witness(games,p,q,k,tech):
    cs=v.n.cells(games,p);fee=v.n.fee(tech,q)
    w=[];f=[];j=[];e=[];coop=[]
    for iv,rr in cs:
        if iv.hi<q or iv.hi==q and not iv.hc:continue
        for sc,rs in rr.items():
            assert rs
            for ab in rs:
                z=games[sc][ab];assert z.prod and not z.harm
                for d in v.n.profile_lines(z,p):
                    w.extend([k-v.n.val(d,max(q,iv.lo)),k-v.n.val(d,iv.hi)])
                f.append(z.f[0]-z.ff-p*z.d-fee*z.d-2*k)
                j.append(z.j-2*z.uf-z.ff-fee*z.d)
                e.append(z.error);coop.append(z.coop)
    assert w and min(w)>=0 and min(f)>=0
    return dict(worker_margin=min(w),firm_margin=min(f),joint_margin=min(j),false_victims=max(e),all_cooperate=int(all(coop)))
def run():
    design=v.n.design();cfg=v.cfg();tol=Q(cfg["absolute_objective_gap"]);assert Q(cfg["pool_max"])==P
    groups={z["name"]:z for z in v.m.design()["groups"]}
    data=v.m.load()
    prior={(z["group"],z["technology"],z["screen"],z["objective"]):z for z in read(v.REF/"m09-results/selection.csv")}
    responses=[];proof=[];selections=[];summaries=[];conflicts=[];conflict_proof=[]
    for gn in design["groups"]:
        cap=Q(groups[gn]["false_cap"])
        families={}
        for sch,t0 in product(design["schedules"],design["team_rates"]):
            t=Q(t0);games=v.n.group_games(data,groups[gn],sch,t)
            rows=v.decompose(games,cap)
            families[sch,t]=games,rows
            for i,r in enumerate(rows):
                responses.append(dict(group=gn,schedule=sch,team_rate=t,cell=i,p_lo=r["l"],p_hi=r["r"],y_lo=ys(r["lo"]),y_hi=ys(r["hi"]),polygon=v.g.poly_text(r["cell"]),status=r["status"],suffix=r["suffix"],all_cooperate=int(r["coop"]),false_victims=r["error"],responses=sig(r["rr"])))
        print("arrangement",gn,sum(len(z[1]) for z in families.values()),"passing",sum(r["suffix"]=="SCREEN_PASS" for _,rs in families.values() for r in rs),flush=True)
        for tech,screen,obj in product(design["technologies"],("productive","cooperative"),("firm","joint")):
            key=(gn,tech["name"],screen,obj);outkey=dict(zip(("group","technology","screen","objective"),key));old=prior[key]
            p,q,k=map(Q,(old["pool"],old["q0"],old["signing"]))
            ss=old["schedule"];tt=Q(old["team_rate"])
            best=dict(schedule=ss,team_rate=tt,cell="",pool=p,q0=q,signing=k,source="M09")
            oldw=witness(families[ss,tt][0],p,q,k,tech)
            for label,x in oldw.items():assert Q(old[label])==x
            best.update(oldw);inc=oldw[obj+"_margin"];seed=inc
            assert inc>0 and oldw["false_victims"]<=cap and (screen=="productive" or oldw["all_cooperate"])
            leaves_all=[];nodes=0;roots=0
            # Promising schedule first; proof still covers the full roster.
            order=sorted(families,key=lambda sch_t:(sch_t!=(ss,tt),sch_t[0]!="low_burden",sch_t))
            for sch,t in order:
                games,rows=families[sch,t]
                todo=[(i,r) for i,r in enumerate(rows) if r["suffix"]=="SCREEN_PASS" and (screen=="productive" or r["coop"])]
                # prioritise roots intersecting the seeded pool
                todo.sort(key=lambda ir:(not ir[1]["l"]<=p<=ir[1]["r"],ir[0]))
                for i,row in todo:
                    roots+=1
                    def improve(xy,k,f,j):
                        nonlocal best
                        pp,yy=xy;qq=yy/pp if pp else B
                        best=dict(schedule=sch,team_rate=t,cell=i,pool=pp,q0=qq,signing=k,source="M10",firm_margin=f,joint_margin=j)
                    inc,leaf,nn,res=v.optimize_root(row,tech,obj,inc,tol,cfg["max_depth"],cfg["max_nodes_per_root"],improve)
                    nodes+=nn
                    for path,kind,upper in leaf:
                        leaves_all.append(dict(**outkey,schedule=sch,team_rate=t,cell=i,path=path,kind=kind,upper=upper))
            upper=max([inc,Q(old["program_sup"]),*[x["upper"] for x in leaves_all]])
            # Leaves are checked at their local threshold, not claimed attained.
            ww=witness(families[best["schedule"],best["team_rate"]][0],best["pool"],best["q0"],best["signing"],tech)
            assert ww[obj+"_margin"]==inc and ww["false_victims"]<=cap and (screen=="productive" or ww["all_cooperate"])
            best.update(ww)
            best.update(x=4*best["q0"]-3,fee=v.n.fee(tech,best["q0"]))
            residuals=sum(x["kind"]=="RESIDUAL" for x in leaves_all)
            selections.append(dict(**outkey,m09_witness=seed,m09_sup=Q(old["program_sup"]),lower=inc,upper=upper,gap=upper-inc,qualification="GAP_CERTIFIED" if upper-inc<=tol else "BOUNDED_RESIDUAL",improvement_over_m09_sup=inc-Q(old["program_sup"]),**best))
            summaries.append(dict(**outkey,roots=roots,nodes=nodes,leaves=len(leaves_all),residuals=residuals))
            proof.extend(leaves_all)
            print("decision",*key,"lower",format(float(inc),".8f"),"upper",format(float(upper),".8f"),"nodes",nodes,"residuals",residuals,flush=True)
        # Exact exclusion of simultaneous near-optimality, on the more
        # permissive productive screen. Use the smaller of the two screen
        # lower bounds for each objective, so the proof covers both screens.
        for tech in design["technologies"]:
            name=tech["name"]
            ft=v.grid_floor(min(z["lower"] for z in selections if z["group"]==gn and z["technology"]==name and z["objective"]=="firm")-tol)
            jt=v.grid_floor(min(z["lower"] for z in selections if z["group"]==gn and z["technology"]==name and z["objective"]=="joint")-tol)
            assert ft>0 and jt>0
            roots=nodes=residuals=common=0
            for (sch,t),(games,rows) in families.items():
                for i,row in enumerate(rows):
                    if row["suffix"]!="SCREEN_PASS":continue
                    roots+=1
                    ll,nn=v.conflict_root(row,tech,ft,jt,cfg["max_depth"],cfg["max_nodes_per_root"])
                    nodes+=nn
                    for path,kind,p,y,k in ll:
                        residuals+=kind=="RESIDUAL";common+=kind=="COMMON_WITNESS"
                        conflict_proof.append(dict(group=gn,technology=name,schedule=sch,team_rate=t,cell=i,path=path,kind=kind,pool=p,y0=y,signing=k))
            conflicts.append(dict(group=gn,technology=name,firm_threshold=ft,joint_threshold=jt,roots=roots,nodes=nodes,leaves=(nodes+roots)//2,residuals=residuals,common_witnesses=common,verdict="DISJOINT" if not residuals and not common else "COMMON_WITNESS" if common else "BOUNDED_RESIDUAL"))
            print("simultaneous",gn,name,conflicts[-1]["verdict"],"nodes",nodes,flush=True)
    for name,rows in [("response-cells.csv",responses),("proof-leaves.csv",proof),("selection.csv",selections),("proof-summary.csv",summaries),("conflict-summary.csv",conflicts),("conflict-proof.csv",conflict_proof)]:
        write(name,rows);print(name,len(rows),flush=True)
if __name__=="__main__":run()
