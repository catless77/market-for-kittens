"""Independent audit of M07 CSVs: no simulator, production Aff or solver imports."""
import csv,json
from collections import defaultdict,Counter
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
D=Path(__file__).parent
def read(n):
    with open(D/"m07-results"/n,newline="") as f:return list(csv.DictReader(f))
design=json.loads((D/"inputs/design.json").read_text())
P0,P1=map(Q,design["budget_range"]);K=Q(design["transfer_cap_per_worker"])
roles=("neutral","improve","cooperate","harm")
checks=0
def eq(a,b,label):
    global checks
    assert a==b,(label,a,b)
    checks+=1
def value(l,p):return l[0]+l[1]*p
def lines(z,q,c,t):
    v=lambda k:Q(z[k])
    team=t*v("team_output")
    a=(v("worker_A_before_bonus")+team/2,(1-q)*v("raw_A")+q*v("credit_A"))
    b=(v("worker_B_before_bonus")+team/2,(1-q)*v("raw_B")+q*v("credit_B"))
    f=(v("firm_before_bonus")-(c-1)*v("monitor_review_cost")-team,-v("eligible_discounted_slots"))
    j=v("joint_nominal")-(c-1)*v("monitor_review_cost")
    u,h,j0=map(v,("worker_reservation","firm_reservation","joint_reservation"))
    eq(j0,2*u+h,"outside joint accounting")
    eq(a[1]+b[1]+f[1],0,"transfer slope")
    return a,b,f,j,u,h,Q(z["expected_false_victims"]),int(z["harm"]),int(z["productive"]),int(z["mutual_cooperation"])
def equilibria(g,p):
    a={k:value(z[0],p) for k,z in g.items()}
    b={k:value(z[1],p) for k,z in g.items()}
    ma={j:max(a[i,j] for i in roles) for j in roles}
    mb={i:max(b[i,j] for j in roles) for i in roles}
    return tuple((i,j) for i,j in product(roles,repeat=2) if a[i,j]==ma[j] and b[i,j]==mb[i])
def bounds(actual,lo,hi,lc,hc):
    lower=[(Q(0),Q(0))];upper=[(K,Q(0))]
    for z in actual:
        a,b,f,j,u,h,*_=z
        lower += [(u-a[0],-a[1]),(u-b[0],-b[1])]
        upper += [((f[0]-h)/2,f[1]/2)]
    # Calculate all lower/upper crossing limits, then intersect at once.
    # Unlike region.py, don't successively mutate the candidate interval.
    ll=[lo];hh=[hi]
    for la,lb in set(lower):
        for ua,ub in set(upper):
            d=ua-la;s=ub-lb
            if s==0:
                if d<0:return None
            elif s>0:ll.append(-d/s)
            else:hh.append(-d/s)
    left=max(ll);right=min(hh)
    lclosed=left!=lo or lc;rclosed=right!=hi or hc
    if left>right or left==right and not(lclosed and rclosed):return None
    return left,right,lclosed,rclosed,lower,upper

def roots(game):
    out={P0,P1}
    for actor in (0,1):
        for fixed in roles:
            ls=[game[(a,fixed) if actor==0 else (fixed,a)][actor] for a in roles]
            for i,(a,b) in enumerate(ls):
                for c,d in ls[i+1:]:
                    if b!=d:
                        p=(c-a)/(b-d)
                        if P0<p<P1:out.add(p)
    return out

def arrangement(points):
    pts=sorted(points)
    for i,p in enumerate(pts):
        yield (p,p,True,True)
        if i+1<len(pts):yield (p,pts[i+1],False,False)

def solve(games,cell,cap):
    lo,hi,lc,hc=cell;p=(lo+hi)/2
    resp={k:equilibria(g,p) for k,g in games.items()}
    actual=[games[k][ab] for k,rr in resp.items() for ab in rr]
    reasons=[("UNRESOLVED_NO_PURE",any(not r for r in resp.values())),
             ("HARM_RESPONSE",any(v[7] for v in actual)),
             ("NONPRODUCTIVE_RESPONSE",any(not v[8] for v in actual)),
             ("FALSE_DISCIPLINE_CAP",any(v[6]>cap for v in actual))]
    status=next((k for k,b in reasons if b),"FEASIBLE")
    if status!="FEASIBLE":return status,None,None,resp
    region=bounds(actual,*cell)
    if region is None:return "PARTICIPATION",None,None,resp
    l,h,lc0,hc0,lower,upper=region
    p=l if lc0 else (l+h)/2
    k=max(value(v,p) for v in lower);kmax=min(value(v,p) for v in upper)
    wm=min(min(value(v[0],p),value(v[1],p))+k-v[4] for v in actual)
    fm=min(value(v[2],p)-2*k-v[5] for v in actual)
    jm=min(v[3]-2*v[4]-v[5] for v in actual)
    err=max(v[6] for v in actual);co=int(all(v[9] for v in actual))
    eq(wm>=0 and fm>=0 and k<=kmax,True,"valid transfer")
    return status,(l,h,lc0,hc0),(p,k,kmax,wm,fm,jm,err,co),resp

def union(intervals):
    # Sweep start/end events by exact coordinates. Here intervals are disjoint
    # subcells, so only adjacent endpoints can be joined.
    u=[]
    for l,h,lc,hc in intervals:
        if u and l==u[-1][1] and (lc or u[-1][3]):
            prev=u.pop();u.append((prev[0],h,prev[2],hc))
        else:
            if u:eq(u[-1][1]<=l,True,"disjoint cells")
            u.append((l,h,lc,hc))
    return u

def uniontext(u):
    return ";".join(("[" if lc else "(")+str(l)+","+str(h)+("]" if hc else ")") for l,h,lc,hc in u)
def width(u):return sum((h-l for l,h,_,_ in u),Q(0))

def main():
    m=read("profile-moments.csv");rows=read("budget-regions.csv")
    summaries=read("group-summary.csv");selections=read("selected-representatives.csv");singles=read("scenario-admission.csv")
    cases=defaultdict(dict)
    for z in m:
        key=(z["schedule"],(z["world"],int(z["H"]),z["institution"]))
        ab=(z["A_rule"],z["B_rule"])
        assert ab not in cases[key]
        cases[key][ab]=z
    eq(len(cases),40,"schedule/context coverage");eq(len(m),640,"profile census")
    for (_,ctx),case in cases.items():
        eq(set(case),set(product(roles,repeat=2)),"oriented coverage")
        for (a,b),z in case.items():
            v=case[b,a]
            for p,q in (("raw_A","raw_B"),("credit_A","credit_B"),("worker_A_before_bonus","worker_B_before_bonus")):eq(z[p],v[q],"orientation parity")
            for p in ("eligible_discounted_slots","team_output","firm_before_bonus","joint_nominal","monitor_review_cost","expected_false_victims","worker_reservation","firm_reservation","joint_reservation","harm","productive","mutual_cooperation"):eq(z[p],v[p],"symmetric ledger")
    ref=list(csv.DictReader(open(D/"inputs/m06-reference/m06-results/payoff-moments.csv")))
    eq([{k:v for k,v in z.items() if k!="schedule"} for z in m if z["schedule"]=="reviewed"],ref,"frozen baseline rows")
    cells_index=defaultdict(list);sel_index=defaultdict(list);sum_index={};single_index={}
    for z in rows:cells_index[z["schedule"],z["group"],Q(z["team_rate"])].append(z)
    for z in summaries:
        key=z["schedule"],z["group"],Q(z["team_rate"]);assert key not in sum_index
        sum_index[key]=z
    for z in selections:sel_index[z["schedule"],z["group"]].append(z)
    for z in singles:
        key=(z["schedule"],(z["world"],int(z["H"]),z["institution"]),Q(z["accuracy"]),Q(z["cost_scale"]),Q(z["team_rate"]),Q(z["false_cap"]))
        assert key not in single_index;single_index[key]=z
    cache={};single_cache={};seen=set();checked_groups=set()
    def get(schedule,ctx,q,c,t):
        key=(schedule,ctx,q,c,t)
        if key not in cache:
            game={k:lines(z,q,c,t) for k,z in cases[schedule,ctx].items()}
            cache[key]=game,roots(game)
        return cache[key]
    def individual(schedule,ctx,q,c,t,cap):
        key=(schedule,ctx,q,c,t,cap)
        if key not in single_cache:
            g,pts=get(schedule,ctx,q,c,t);ok=[];n=0;counts=Counter();coops=0
            for cell in arrangement(pts):
                n+=1;st,z,w,_=solve({"one":g},cell,cap);counts[st]+=1
                if z:ok.append(z);coops+=w[-1]
            u=union(ok);z=single_index[key]
            eq((int(z["cells"]),int(z["feasible_cells"]),Q(z["feasible_width"]),z["cell_union"]),(n,len(ok),width(u),uniontext(u)),"single-scenario region")
            for tag,col in [("UNRESOLVED_NO_PURE","no_pure_cells"),("HARM_RESPONSE","harm_cells"),("NONPRODUCTIVE_RESPONSE","nonproductive_cells"),("FALSE_DISCIPLINE_CAP","error_cap_cells"),("PARTICIPATION","participation_cells")]:eq(int(z[col]),counts[tag],"single-scenario reason count")
            eq(int(z["all_cooperation_cells"]),coops,"single-scenario cooperative cell count")
            single_cache[key]=bool(ok)
        return single_cache[key]
    for cfg in design["groups"]:
        name=cfg["name"];ctx=cfg["contexts"]
        if isinstance(ctx,str):ctx=[k for s,k in cases if s=="reviewed" and k[1]==(3 if ctx=="H3_all" else 5) and (ctx=="H3_all" or k[2]=="private_free")]
        else:ctx=list(map(tuple,ctx))
        qs=list(map(Q,cfg["accuracy"]));cs=list(map(Q,cfg["cost_scale"]));cap=Q(cfg["false_cap"])
        scenario=list(product(ctx,qs,cs))
        for schedule in cfg["schedules"]:
            candidates=[];checked_groups.add((schedule,name))
            for t0 in design["team_rates"]:
                t=Q(t0);key=schedule,name,t;seen.add(key);games={};points={P0,P1}
                individual_count=0
                for c,q,s in scenario:
                    label="/".join(map(str,(*c,q,s)))
                    game,pts=get(schedule,c,q,s,t);games[label]=game;points.update(pts)
                    individual_count+=int(individual(schedule,c,q,s,t,cap))
                rr=cells_index[key];cells=list(arrangement(points))
                eq(len(rr),len(cells),"complete cell count");counts=Counter();intervals=[];coops=0
                for index,(z,cell) in enumerate(zip(rr,cells)):
                    lo,hi,lc,hc=cell
                    eq((int(z["cell"]),Q(z["cell_lo"]),Q(z["cell_hi"]),bool(int(z["cell_lo_closed"])),bool(int(z["cell_hi_closed"]))),(index,*cell),"cell identity")
                    eq((int(z["scenarios"]),Q(z["false_cap"])),(len(games),cap),"cell domain")
                    status,region,w,resp=solve(games,cell,cap)
                    # All breakpoints are independently complete; sample one other
                    # interior point per cell and game to detect correspondence drift.
                    if lo!=hi:
                        for k,g in games.items():eq(equilibria(g,(2*lo+hi)/3),resp[k],"interior response")
                    sig=";".join(k+":"+",".join(a+"|"+b for a,b in rr0) for k,rr0 in resp.items())
                    eq(z["response_sets"],sig,"complete pure correspondence")
                    eq(z["status"],status,"classification");counts[status]+=1
                    if not region:
                        eq(z["feasible_lo"],"","no infeasible witness");continue
                    eq((Q(z["feasible_lo"]),Q(z["feasible_hi"]),bool(int(z["feasible_lo_closed"])),bool(int(z["feasible_hi_closed"]))),region,"maximal feasible subinterval")
                    eq(tuple(Q(z[n]) for n in ("witness_pool","transfer_min","transfer_max","worst_worker_margin","worst_firm_margin","worst_joint_margin","worst_false_victims","all_mutual_cooperation")),w,"witness utility and firm margins")
                    intervals.append(region);coops+=w[-1];candidates.append((t,index,w))
                row=sum_index[key];u=union(intervals)
                for tag,col in [("FEASIBLE","feasible_cells"),("UNRESOLVED_NO_PURE","no_pure_cells"),("HARM_RESPONSE","harm_cells"),("NONPRODUCTIVE_RESPONSE","nonproductive_cells"),("FALSE_DISCIPLINE_CAP","error_cap_cells"),("PARTICIPATION","participation_cells")]:eq(int(row[col]),counts[tag],"summary count")
                eq(int(row["cells"]),sum(counts.values()),"summary total")
                eq(row["feasible_infimum"],str(u[0][0]) if u else "","infimum")
                eq(row["feasible_supremum"],str(u[-1][1]) if u else "","supremum")
                tag="COMMON_FEASIBLE" if u else "COMMON_ONLY_NONADMISSION" if individual_count==len(games) else "SOME_SCENARIO_NOT_ADMITTED"
                eq((Q(row["feasible_width"]),int(row["connected_components"]),int(row["all_cooperation_cells"]),int(row["individually_feasible_scenarios"]),row["common_status"]),(width(u),len(u),coops,individual_count,tag),"common width, scenario census and status")
                if u:eq(individual_count,len(games),"common implies individual admission")
            ss=sel_index[schedule,name]
            if not candidates:
                eq([z["status"] for z in ss],["NO_FEASIBLE_REGION"],"no selection")
                continue
            best=max(v[2][4] for v in candidates);winners=[v for v in candidates if v[2][4]==best]
            eq(len(ss),len(winners),"retain selection ties")
            for z,(t,i,w) in zip(ss,winners):
                eq((Q(z["team_rate"]),int(z["cell"]),z["status"]),(t,i,"SELECTED_REPRESENTATIVE"),"selected candidate")
                eq(tuple(Q(z[v]) for v in ("pool","transfer_per_worker","transfer_max","worst_worker_margin","worst_firm_margin","worst_joint_margin","worst_false_victims","all_mutual_cooperation")),w,"selected witness")
            print("PASS independent",schedule,name,flush=True)
    eq(seen,set(cells_index),"no extra cell families");eq(seen,set(sum_index),"no extra summaries");eq(checked_groups,set(sel_index),"no extra selections");eq(set(single_cache),set(single_index),"complete single census")
    print("PASS",checks,"independent assertions;",len(rows),"common cells;",len(singles),"single-scenario regions;",len(selections),"selection rows")
if __name__=="__main__":main()
