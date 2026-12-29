"""Independent output-level witness: reconstruct arrangement using rational CSV
moments without importing the simulator, Aff, regions, or experiment."""
import csv,json
from collections import defaultdict,Counter
from fractions import Fraction as Q
from itertools import product
from pathlib import Path
D=Path(__file__).parent
def read(n):return list(csv.DictReader(open(D/"m06-results"/n)))
m=read("payoff-moments.csv");rows=read("budget-regions.csv")
summaries=read("region-summary.csv");selections=read("selection.csv");witnesses=read("selected-response-witnesses.csv")
cases=defaultdict(dict)
roles=("neutral","improve","cooperate","harm")
for z in m:
    cases[z["world"],int(z["H"]),z["institution"]][z["A_rule"],z["B_rule"]]=z
assert len(cases)==10 and len(m)==160
design=json.loads((D/"inputs/design.json").read_text())
P0,P1=map(Q,design["budget_range"]);K=Q(design["transfer_cap_per_worker"])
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
selected_expected=[]
witness_expected=[]
for cfg in design["groups"]:
    name=cfg["name"];ctx=cfg["contexts"]
    if isinstance(ctx,str):ctx=[k for k in cases if k[1]==(3 if ctx=="H3_all" else 5) and (ctx=="H3_all" or k[2]=="private_free")]
    else:ctx=list(map(tuple,ctx))
    cap=Q(cfg["false_cap"]);candidates=[]
    for t0 in design["team_rates"]:
        t=Q(t0);games={};roots={P0,P1}
        for c,q,s in product(ctx,map(Q,cfg["accuracy"]),map(Q,cfg["cost_scale"])):
            label="/".join(map(str,(*c,q,s)))
            game={k:lines(z,q,s,t) for k,z in cases[c].items()}
            games[label]=game
            for actor in (0,1):
                for fixed in roles:
                    ls=[game[(a,fixed) if actor==0 else (fixed,a)][actor] for a in roles]
                    for i,(a,b) in enumerate(ls):
                        for c0,d in ls[i+1:]:
                            if b!=d:
                                p=(c0-a)/(b-d)
                                if P0<p<P1:roots.add(p)
        pts=sorted(roots);cells=[]
        for i,p in enumerate(pts):
            cells.append((p,p,True,True))
            if i+1<len(pts):cells.append((p,pts[i+1],False,False))
        rr=[z for z in rows if z["group"]==name and Q(z["team_rate"])==t]
        eq(len(rr),len(cells),"complete cell count");counts=Counter();intervals=[]
        for index,(z,cell) in enumerate(zip(rr,cells)):
            lo,hi,lc,hc=cell;p=(lo+hi)/2
            eq((int(z["cell"]),Q(z["cell_lo"]),Q(z["cell_hi"]),bool(int(z["cell_lo_closed"])),bool(int(z["cell_hi_closed"]))),(index,*cell),"cell identity")
            eq((int(z["scenarios"]),Q(z["false_cap"])),(len(games),cap),"cell domain")
            resp={k:equilibria(g,p) for k,g in games.items()}
            if lo!=hi:
                for k,g in games.items():
                    eq(equilibria(g,(2*lo+hi)/3),resp[k],"first interior response")
                    eq(equilibria(g,(lo+2*hi)/3),resp[k],"second interior response")
            sig=";".join(k+":"+",".join(a+"|"+b for a,b in rr0) for k,rr0 in resp.items())
            eq(z["response_sets"],sig,"complete pure correspondence")
            actual=[games[k][ab] for k,rr0 in resp.items() for ab in rr0]
            reasons=[("UNRESOLVED_NO_PURE",any(not r for r in resp.values())),("HARM_RESPONSE",any(v[7] for v in actual)),("NONPRODUCTIVE_RESPONSE",any(not v[8] for v in actual)),("FALSE_DISCIPLINE_CAP",any(v[6]>cap for v in actual))]
            status=next((k for k,b in reasons if b),"FEASIBLE")
            region=None
            if status=="FEASIBLE":
                region=bounds(actual,*cell)
                if region is None:status="PARTICIPATION"
            eq(z["status"],status,"classification");counts[status]+=1
            if status!="FEASIBLE":
                eq(z["feasible_lo"],"","no infeasible witness");continue
            l,h,lc0,hc0,lower,upper=region
            eq((Q(z["feasible_lo"]),Q(z["feasible_hi"]),bool(int(z["feasible_lo_closed"])),bool(int(z["feasible_hi_closed"]))),(l,h,lc0,hc0),"maximal feasible subinterval")
            intervals.append((l,h));p=l if lc0 else (l+h)/2
            k=max(value(v,p) for v in lower);kmax=min(value(v,p) for v in upper)
            wm=min(min(value(v[0],p),value(v[1],p))+k-v[4] for v in actual)
            fm=min(value(v[2],p)-2*k-v[5] for v in actual)
            jm=min(v[3]-2*v[4]-v[5] for v in actual)
            err=max(v[6] for v in actual);co=int(all(v[9] for v in actual))
            values=(p,k,kmax,wm,fm,jm,err,co)
            eq(tuple(Q(z[n]) for n in ("witness_pool","transfer_min","transfer_max","worst_worker_margin","worst_firm_margin","worst_joint_margin","worst_false_victims","all_mutual_cooperation")),values,"witness utility and firm margins")
            eq(wm>=0 and fm>=0 and k<=kmax,True,"valid transfer")
            candidates.append((t,index,values,games,resp))
        row=next(z for z in summaries if z["group"]==name and Q(z["team_rate"])==t)
        for tag,col in [("FEASIBLE","feasible_cells"),("UNRESOLVED_NO_PURE","no_pure_cells"),("HARM_RESPONSE","harm_cells"),("NONPRODUCTIVE_RESPONSE","nonproductive_cells"),("FALSE_DISCIPLINE_CAP","error_cap_cells"),("PARTICIPATION","participation_cells")]:eq(int(row[col]),counts[tag],"summary count")
        eq(int(row["cells"]),sum(counts.values()),"summary total")
        eq(row["feasible_infimum"],str(min(v[0] for v in intervals)) if intervals else "","infimum")
        eq(row["feasible_supremum"],str(max(v[1] for v in intervals)) if intervals else "","supremum")
    ss=[z for z in selections if z["group"]==name]
    if not candidates:
        eq([z["status"] for z in ss],["NO_FEASIBLE_REGION"],"no selection")
        continue
    best=max(v[2][4] for v in candidates);winners=[v for v in candidates if v[2][4]==best]
    eq(len(ss),len(winners),"retain all selection ties")
    for z,(t,i,values,games,resp) in zip(ss,winners):
        p,k,*_=values
        eq((Q(z["team_rate"]),int(z["cell"]),z["status"]),(t,i,"SELECTED_REPRESENTATIVE"),"selected candidate")
        eq(tuple(Q(z[v]) for v in ("pool","transfer_per_worker","transfer_max","worst_worker_margin","worst_firm_margin","worst_joint_margin","worst_false_victims","all_mutual_cooperation")),values,"selected witness")
        for label,rr0 in resp.items():
            for a,b in rr0:
                v=games[label][a,b]
                witness_expected.append((name,t,i,label,a,b,p,k,value(v[0],p)+k,value(v[1],p)+k,value(v[2],p)-2*k,v[3],v[4],v[5],v[6],v[7],v[8],v[9]))
eq(len(witnesses),len(witness_expected),"selected response census")
for z,w in zip(witnesses,witness_expected):
    eq((z["group"],Q(z["team_rate"]),int(z["cell"]),z["scenario"],z["A_rule"],z["B_rule"],*(Q(z[k]) for k in ("pool","transfer","worker_A","worker_B","firm","joint","worker_floor","firm_floor","expected_false_victims","harm","productive","mutual_cooperation"))),w,"selected response exact ledger")
assert {z["group"] for z in selections if z["status"]=="SELECTED_REPRESENTATIVE"}=={"A5_private_nominal","H3_all_nominal"}
print("PASS",checks,"independent CSV/cell assertions;",len(rows),"complete cells;",len(witnesses),"selected response ledgers")
