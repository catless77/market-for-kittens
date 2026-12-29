"""Audit cooperation-only projections and fixed-p, k=0 bands.
Depends on independently checked response/region CSVs; no production imports."""
from collections import defaultdict
from itertools import product
from fractions import Fraction as Q
import csv,json
import audit as a
D=a.D/"m08-results"
def main():
    cfg=json.loads((a.D/"inputs/design.json").read_text())
    groups={z["name"]:z for z in cfg["groups"]};licenses={z["name"]:z for z in cfg["licenses"]}
    raw=defaultdict(dict)
    for z in a.read(a.D/"inputs/m07-reference/m07-results/profile-moments.csv"):
        key=z["schedule"],(z["world"],int(z["H"]),z["institution"])
        raw[key][z["A_rule"],z["B_rule"]]=z
    cells={(z["schedule"],z["group"],z["team_rate"],z["cell"]):z for z in a.read(D/"response-cells.csv")}
    rr=defaultdict(list)
    for z in a.read(D/"admitted-regions.csv"):
        if z["all_mutual_cooperation"]=="1":rr[z["schedule"],z["group"],z["team_rate"],z["license"]].append(z)
    front={tuple(z[k] for k in ("schedule","group","team_rate","license")):z for z in a.read(D/"cooperation-frontier.csv")}
    bands={tuple(z[k] for k in ("schedule","group","team_rate","license")):z for z in a.read(D/"cooperation-bands.csv")}
    n=0
    for z in a.read(D/"attribution-frontier.csv"):
        key=tuple(z[k] for k in ("schedule","group","team_rate","license"));r=rr[key]
        its=[]
        for row in r:
            if row["zero_pool"]=="1":its.append((Q(0),Q(z["capacity"]),True,True))
            else:
                it=a.proj(a.parse(cells[key[:3]+(row["cell"],)]["cell_vertices"]),a.parse(row["polygon"]))
                assert it;its.append(it)
        u=a.union(its);f=front[key]
        a.eq((int(f["cooperation_cells"]),f["cooperation_q_union"],f["cooperation_q_infimum"],f["cooperation_q_infimum_closed"],f["cooperation_q_supremum"],f["cooperation_q_supremum_closed"]),(len(r),a.ut(u),str(u[0][0]) if u else "",str(int(u[0][2])) if u else "",str(u[-1][1]) if u else "",str(int(u[-1][3])) if u else ""),"cooperation-only quality union")
        n+=1
    a.eq(n,len(front),"frontier census")
    n=0
    for z in a.read(D/"fixed-contract-bands.csv"):
        key=sch,name,t,lic=tuple(z[k] for k in ("schedule","group","team_rate","license"));out=bands[key];n+=1
        if not z["fixed_p"]:
            a.eq((out["fixed_p"],out["cooperative_q_union"]),("",""),"no fixed witness");continue
        p=Q(z["fixed_p"]);k=Q(z["signing_transfer"]);group=groups[name];ctx=group["contexts"]
        if isinstance(ctx,str):ctx=[v for s,v in raw if s==sch and (v[1]==3 if ctx=="H3_all" else v[1]==5 and v[2]=="private_free")]
        else:ctx=list(map(tuple,ctx))
        fee=Q(licenses[lic]["fee"]);cap=Q(licenses[lic]["capacity"])
        games={"/".join(map(str,(*c,s))):{ab:a.game(v,Q(t),s) for ab,v in raw[sch,c].items()} for c,s in product(ctx,map(Q,group["cost_scale"]))}
        qi=[]
        for row in rr[key]:
            fp=a.parse(row["polygon"])
            if not min(x for x,y in fp)<=p<=max(x for x,y in fp):continue
            cell=a.parse(cells[sch,name,t,row["cell"]]["cell_vertices"])
            st,actual,sig=a.inspect(games,a.mean(cell),Q(group["false_cap"]))
            a.eq(st=="SCREEN_PASS" and all(v[10] for v in actual),True,"cooperative response correspondence")
            # Independent candidate-intersection check, fixing p and k.
            fp=a.open_intersection(cell,a.constraints(actual,fee,cap,k)+[(-p,Q(1),Q(0)),(p,-Q(1),Q(0))])
            if fp:
                it=a.proj(cell,fp)
                if it:qi.append(it)
        u=a.union(qi);last=next((v for v in u if v[1]==1 and v[3]),None)
        expected=(str(p),str(k),str(last[0]) if last else "",str(int(last[2])) if last else "","1" if last else "",a.ut(u))
        a.eq(tuple(out[v] for v in ("fixed_p","signing_transfer","cooperative_q_lo","cooperative_q_lo_closed","cooperative_q_hi","cooperative_q_union")),expected,"fixed cooperation band")
    a.eq(n,len(bands),"band census")
    print("PASS",a.checks,"independent cooperation-only assertions;",len(front),"frontiers;",len(bands),"fixed-contract bands")
if __name__=="__main__":main()
