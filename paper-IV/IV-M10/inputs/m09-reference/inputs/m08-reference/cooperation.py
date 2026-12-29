"""Separately project all-mutual-cooperation regions and fixed-contract bands."""
from collections import defaultdict
from itertools import product
from fractions import Fraction as Q
import geometry as g,model8 as m
D=m.HERE/"m08-results"
FIELDS="schedule group team_rate license cooperation_cells cooperation_q_union cooperation_q_infimum cooperation_q_infimum_closed cooperation_q_supremum cooperation_q_supremum_closed".split()
BANDS="schedule group team_rate license fixed_p signing_transfer cooperative_q_lo cooperative_q_lo_closed cooperative_q_hi cooperative_q_union".split()
def main():
    data=m.load();cfg=m.design();groups={z["name"]:z for z in cfg["groups"]};licenses={z["name"]:z for z in cfg["licenses"]}
    cells={(z["schedule"],z["group"],z["team_rate"],z["cell"]):z for z in m.read(D/"response-cells.csv")}
    admitted=defaultdict(list)
    for z in m.read(D/"admitted-regions.csv"):
        if z["all_mutual_cooperation"]=="1":admitted[z["schedule"],z["group"],z["team_rate"],z["license"]].append(z)
    results=[];bands=[]
    for z in m.read(D/"attribution-frontier.csv"):
        key=tuple(z[k] for k in ("schedule","group","team_rate","license"));r=admitted[key]
        its=[]
        for v in r:
            if v["zero_pool"]=="1":its.append((Q(0),Q(z["capacity"]),True,True))
            else:its.append((Q(v["q_lo"]),Q(v["q_hi"]),bool(int(v["q_lo_closed"])),bool(int(v["q_hi_closed"]))))
        u=g.unions(its)
        results.append((*key,len(r),g.interval_text(u),str(u[0][0]) if u else "",int(u[0][2]) if u else "",str(u[-1][1]) if u else "",int(u[-1][3]) if u else ""))
    for z in m.read(D/"fixed-contract-bands.csv"):
        key=sch,name,t,lic=tuple(z[k] for k in ("schedule","group","team_rate","license"))
        if not z["fixed_p"]:bands.append((*key,"","","","","",""));continue
        p=Q(z["fixed_p"]);k=Q(z["signing_transfer"]);group=groups[name];ctx=m.contexts(group,data);fee=Q(licenses[lic]["fee"]);cap=Q(licenses[lic]["capacity"])
        games={"/".join(map(str,(*c,s))):m.game(data,sch,c,Q(t),s) for c,s in product(ctx,map(Q,group["cost_scale"]))}
        qi=[]
        for row in admitted[key]:
            fp=g.parse_poly(row["polygon"])
            if not min(x for x,y in fp)<=p<=max(x for x,y in fp):continue
            cell=g.parse_poly(cells[sch,name,t,row["cell"]]["cell_vertices"])
            st,actual,rr=m.screen(games,g.centroid(cell),Q(group["false_cap"]))
            assert st=="SCREEN_PASS" and all(v.coop for v in actual)
            fp=g.feasible(cell,m.constraints(actual,fee,cap,k)+[(-p,Q(1),Q(0)),(p,-Q(1),Q(0))])
            if fp:
                q=g.projection(cell,fp)
                if q:qi.append(q)
        u=g.unions(qi);last=next((v for v in u if v[1]==1 and v[3]),None)
        bands.append((*key,str(p),str(k),str(last[0]) if last else "",int(last[2]) if last else "","1" if last else "",g.interval_text(u)))
    m.write(D/"cooperation-frontier.csv",FIELDS,results)
    m.write(D/"cooperation-bands.csv",BANDS,bands)
    print("PASS",len(results),"cooperation frontiers;",len(bands),"fixed-contract cooperation bands")
if __name__=="__main__":main()
