"""Enumerate exact institutional feasibility, decompose scenario-specific vs common admission."""
from itertools import product
from collections import defaultdict,Counter
from fractions import Fraction as Q
import json
from kernel import *

D=HERE/"m07-results"
FIELDS="group team_rate cell scenarios false_cap cell_lo cell_hi cell_lo_closed cell_hi_closed status feasible_lo feasible_hi feasible_lo_closed feasible_hi_closed witness_pool transfer_min transfer_max worst_worker_margin worst_firm_margin worst_joint_margin worst_false_victims all_mutual_cooperation response_sets".split()
WIT_FIELDS=FIELDS[14:22]
SUMMARY_FIELDS="group team_rate scenarios false_cap cells feasible_cells no_pure_cells harm_cells nonproductive_cells error_cap_cells participation_cells feasible_infimum feasible_supremum".split()
EXTRA_FIELDS="feasible_width connected_components all_cooperation_cells individually_feasible_scenarios common_status".split()
SEL_FIELDS="group status team_rate cell pool transfer_per_worker transfer_max worst_worker_margin worst_firm_margin worst_joint_margin worst_false_victims all_mutual_cooperation".split()
SINGLE_FIELDS="schedule world H institution accuracy cost_scale team_rate false_cap cells feasible_cells no_pure_cells harm_cells nonproductive_cells error_cap_cells participation_cells all_cooperation_cells feasible_width cell_union".split()

def intervals(z):
    """Union of sorted, potentially disconnected exact intervals; preserve endpoints."""
    u=[]
    for a in z:
        if u and (u[-1].hi>a.lo or u[-1].hi==a.lo and (u[-1].hc or a.lc)):
            b=u[-1]
            if a.hi>b.hi:u[-1]=r.Interval(b.lo,a.hi,b.lc,a.hc)
            elif a.hi==b.hi:u[-1]=r.Interval(b.lo,b.hi,b.lc,b.hc or a.hc)
        else:u.append(a)
    return u

def union_string(z):return ";".join(("[" if i.lc else "(")+str(i.lo)+","+str(i.hi)+("]" if i.hc else ")") for i in z)
def width(z):return sum((a.hi-a.lo for a in z),Q(0))
def arr(z):return (str(z.lo),str(z.hi),str(int(z.lc)),str(int(z.hc))) if z else ("","","","")
def wvalues(w):return (*map(str,w[:7]),str(int(w[7]))) if w else ("",)*8
def result_status(n,admitted,individual):
    if admitted:return "COMMON_FEASIBLE"
    if individual<n:return "SOME_SCENARIO_NOT_ADMITTED"
    return "COMMON_ONLY_NONADMISSION"

def main():
    rows=read(D/"profile-moments.csv");data=defaultdict(dict)
    for z in rows:data[z["schedule"],context(z)][z["A_rule"],z["B_rule"]]=z
    assert len(rows)==640 and len(data)==40 and all(len(g)==16 for g in data.values())
    cfg=json.loads((HERE/"inputs/design.json").read_text())
    assert tuple(map(Q,cfg["budget_range"]))==(0,r.MAX_POOL) and Q(cfg["transfer_cap_per_worker"])==r.TRANSFER_CAP
    teams=list(map(Q,cfg["team_rates"]))
    outputs=[];summaries=[];selections=[];singles={};games={}
    arc={(z["group"],z["team_rate"],z["cell"]):z for z in read(REF/"m06-results/budget-regions.csv")}
    arc_s={(z["group"],z["team_rate"]):z for z in read(REF/"m06-results/region-summary.csv")}
    arc_sel=read(REF/"m06-results/selection.csv")
    parity=0
    def sc(schedule,ctx,q,c,t):
        key=(schedule,ctx,q,c,t)
        if key not in games:
            table=data[schedule,ctx]
            a,b=next(iter(table))
            z=table[a,b]
            games[key]=("/".join(map(str,(*ctx,q,c))),{k:gameprofile(v,q,c,t) for k,v in table.items()},Q(z["worker_reservation"]),Q(z["firm_reservation"]))
        return games[key]
    def single(schedule,ctx,q,c,t,cap):
        key=(schedule,ctx,q,c,t,cap)
        if key not in singles:
            case=sc(schedule,ctx,q,c,t)
            admitted=[];n=0;counts=Counter();coop=0
            for cell in r.cells([case[1]]):
                n+=1
                status,z,w,resp=r.analyze(cell,[case],cap);counts[status]+=1
                if z:admitted.append(z);coop+=int(w[-1])
            u=intervals(admitted)
            singles[key]=dict(zip(SINGLE_FIELDS,(schedule,*ctx,*map(str,(q,c,t,cap)),n,len(admitted),*(counts[k] for k in ("UNRESOLVED_NO_PURE","HARM_RESPONSE","NONPRODUCTIVE_RESPONSE","FALSE_DISCIPLINE_CAP","PARTICIPATION")),coop,str(width(u)),union_string(u))))
        return bool(singles[key]["feasible_cells"])
    for g in cfg["groups"]:
        name=g["name"];ctx=g["contexts"]
        if isinstance(ctx,str):ctx=[z for z in x.CONTEXTS if (z[1]==3 if ctx=="H3_all" else z[1]==5 and z[2]=="private_free")]
        else:ctx=list(map(tuple,ctx))
        qs=list(map(Q,g["accuracy"]));cs=list(map(Q,g["cost_scale"]));cap=Q(g["false_cap"])
        cases=list(product(ctx,qs,cs))
        for schedule in g["schedules"]:
            candidates=[]
            for t in teams:
                scenarios=[sc(schedule,ctx,q,c,t) for ctx,q,c in cases]
                n=len(scenarios);individual=sum(single(schedule,ctx,q,c,t,cap) for ctx,q,c in cases)
                status_count=Counter();admitted=[];cooperative=0;cells_count=0
                for index,cell in enumerate(r.cells(z[1] for z in scenarios)):
                    status,region,w,resp=r.analyze(cell,scenarios,cap);status_count[status]+=1;cells_count+=1
                    sig=";".join(s+":"+",".join(a+"|"+b for a,b in rr) for s,rr in resp)
                    z=dict(zip(FIELDS,(name,str(t),str(index),str(n),str(cap),*arr(cell),status,*arr(region),*wvalues(w),sig)))
                    if schedule=="reviewed" and g["replicate_m06"]:
                        assert z==arc[name,str(t),str(index)],("M06 cell parity",name,t,index)
                        parity+=1
                    outputs.append({"schedule":schedule,**z})
                    if region:
                        admitted.append(region);cooperative+=int(w[7]);candidates.append((t,index,w))
                u=intervals(admitted)
                ss=dict(zip(SUMMARY_FIELDS,(name,str(t),str(n),str(cap),str(cells_count),*(str(status_count[k]) for k in ("FEASIBLE","UNRESOLVED_NO_PURE","HARM_RESPONSE","NONPRODUCTIVE_RESPONSE","FALSE_DISCIPLINE_CAP","PARTICIPATION")),str(u[0].lo) if u else "",str(u[-1].hi) if u else "")))
                if schedule=="reviewed" and g["replicate_m06"]:assert ss==arc_s[name,str(t)],("M06 summary parity",name,t)
                status=result_status(n,bool(u),individual)
                summaries.append({"schedule":schedule,**ss,**dict(zip(EXTRA_FIELDS,(str(width(u)),len(u),cooperative,individual,status)))})
            if candidates:
                max_firm=max(z[2][4] for z in candidates)
                for t,i,w in candidates:
                    if w[4]==max_firm:selections.append({"schedule":schedule,**dict(zip(SEL_FIELDS,(name,"SELECTED_REPRESENTATIVE",str(t),str(i),*wvalues(w))))})
            else:selections.append({"schedule":schedule,**dict(zip(SEL_FIELDS,(name,"NO_FEASIBLE_REGION",*([""]*10))))})
            print("PASS",name,schedule,"cells",sum(int(z["cells"]) for z in summaries[-len(teams):]),"feasible",sum(int(z["feasible_cells"]) for z in summaries[-len(teams):]),flush=True)
    assert parity==len(arc)==1204
    expected=[{k:v for k,v in z.items() if k!="schedule"} for z in selections if z["schedule"]=="reviewed" and any(g["name"]==z["group"] and g["replicate_m06"] for g in cfg["groups"])]
    assert expected==arc_sel
    write(D/"budget-regions.csv",["schedule",*FIELDS],outputs)
    write(D/"group-summary.csv",["schedule",*SUMMARY_FIELDS,*EXTRA_FIELDS],summaries)
    write(D/"selected-representatives.csv",["schedule",*SEL_FIELDS],selections)
    write(D/"scenario-admission.csv",SINGLE_FIELDS,singles.values())
    print("PASS",parity,"exact IV-M06 arrangement cells and original summaries/selections;",len(outputs),"total cells;",len(summaries),"group/rate rows;",len(singles),"scenario/rate/cap rows",flush=True)
if __name__=="__main__":main()
