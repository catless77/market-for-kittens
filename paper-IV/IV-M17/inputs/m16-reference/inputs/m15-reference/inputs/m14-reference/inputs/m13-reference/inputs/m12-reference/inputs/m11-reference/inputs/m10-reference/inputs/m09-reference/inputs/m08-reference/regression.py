"""Reconstruct every M07 fixed-q cell and individual union with the lifted ledger."""
from collections import defaultdict,Counter
from itertools import product
from fractions import Fraction as Q
import json
import geometry as g,model8 as m
DATA=m.load()
OLD=m.REF/"m07-results"
checks=0
def eq(a,b,label):
    global checks
    assert a==b,(label,a,b)
    checks+=1
def roots(game,q):
    pts={Q(0),g.P}
    for l in m.lines(game):
        b=l[1]+q*l[2]
        if b:
            p=-l[0]/b
            if 0<p<g.P:pts.add(p)
    return pts
def cells(pts):
    pts=sorted(pts)
    for i,p in enumerate(pts):
        yield p,p,True,True
        if i+1<len(pts):yield p,pts[i+1],False,False
def solve(scenarios,cell,cap):
    a,b,lc,hc=cell;p=(a+b)/2
    responses={};actual=[]
    for label,game,q in scenarios:
        rr=m.response(game,(p,p*q));responses[label]=rr
        actual += [(game[k],q) for k in rr]
    sig=";".join(k+":"+",".join(a+"|"+b for a,b in rr) for k,rr in responses.items())
    if any(not r for r in responses.values()):return "UNRESOLVED_NO_PURE",None,None,sig
    if any(v.harm for v,q in actual):return "HARM_RESPONSE",None,None,sig
    if any(not v.prod for v,q in actual):return "NONPRODUCTIVE_RESPONSE",None,None,sig
    if any(v.error>cap for v,q in actual):return "FALSE_DISCIPLINE_CAP",None,None,sig
    lower={(Q(0),Q(0))};upper={(m.CAP,Q(0))}
    for v,q in actual:
        lower.update((v.uf-l[0],-l[1]-q*l[2]) for l in (v.a,v.b))
        upper.add(((v.f[0]-v.ff)/2,(v.f[1]+q*v.f[2])/2))
    ll=[a];hh=[b]
    for la,lb in lower:
      for ua,ub in upper:
        aa,bb=ua-la,ub-lb
        if bb==0:
            if aa<0:return "PARTICIPATION",None,None,sig
        elif bb>0:ll.append(-aa/bb)
        else:hh.append(-aa/bb)
    l=max(ll);h=min(hh);cl=l!=a or lc;ch=h!=b or hc
    if l>h or l==h and not(cl and ch):return "PARTICIPATION",None,None,sig
    p=l if cl else (l+h)/2
    k=max(x+y*p for x,y in lower);kh=min(x+y*p for x,y in upper)
    w=min(min(g.aff(v.a,(p,p*q)),g.aff(v.b,(p,p*q)))+k-v.uf for v,q in actual)
    f=min(g.aff(v.f,(p,p*q))-2*k-v.ff for v,q in actual)
    j=min(v.j-2*v.uf-v.ff for v,q in actual)
    return "FEASIBLE",(l,h,cl,ch),(p,k,kh,w,f,j,max(v.error for v,q in actual),int(all(v.coop for v,q in actual))),sig
def main():
    singles=m.read(OLD/"scenario-admission.csv");archive=m.read(OLD/"budget-regions.csv")
    cfg=json.loads((m.REF/"inputs/design.json").read_text())
    cache={};groups=defaultdict(list)
    for z in archive:groups[z["schedule"],z["group"],Q(z["team_rate"])].append(z)
    def get(sch,ctx,t,c,q):
        key=sch,ctx,t,c,q
        if key not in cache:
            game=m.game(DATA,sch,ctx,t,c);cache[key]=(game,roots(game,q))
        return cache[key]
    def scenario(z):
        return z["world"],int(z["H"]),z["institution"]
    for z in singles:
        sch=z["schedule"];ctx=scenario(z);q,c,t,cap=map(Q,(z["accuracy"],z["cost_scale"],z["team_rate"],z["false_cap"]))
        gg,pts=get(sch,ctx,t,c,q);counts=Counter();u=[]
        for cell in cells(pts):
            st,it,w,sig=solve([("one",gg,q)],cell,cap);counts[st]+=1
            if it:u.append(it)
            if w and w[-1]:counts["COOP"]+=1
        uu=g.unions(u)
        eq(g.interval_text(uu),z["cell_union"],"individual union")
        eq(sum(counts[k] for k in ("FEASIBLE","UNRESOLVED_NO_PURE","HARM_RESPONSE","NONPRODUCTIVE_RESPONSE","FALSE_DISCIPLINE_CAP","PARTICIPATION")),int(z["cells"]),"individual count")
        for tag,col in [("FEASIBLE","feasible_cells"),("UNRESOLVED_NO_PURE","no_pure_cells"),("HARM_RESPONSE","harm_cells"),("NONPRODUCTIVE_RESPONSE","nonproductive_cells"),("FALSE_DISCIPLINE_CAP","error_cap_cells"),("PARTICIPATION","participation_cells"),("COOP","all_cooperation_cells")]:
            eq(counts[tag],int(z[col]),"individual status")
    print("PASS",len(singles),"IV-M07 individual regions and failure counts",flush=True)
    total=0
    for group in cfg["groups"]:
        ctx=m.contexts(group,DATA)
        for sch in group["schedules"]:
            for t in map(Q,cfg["team_rates"]):
                sc=[];points={Q(0),g.P}
                for c,q,s in product(ctx,map(Q,group["accuracy"]),map(Q,group["cost_scale"])):
                    gg,pts=get(sch,c,t,s,q);points.update(pts)
                    sc.append(("/".join(map(str,(*c,q,s))),gg,q))
                cc=list(cells(points));rr=groups[sch,group["name"],t];eq(len(cc),len(rr),"common partition")
                for i,(cell,z) in enumerate(zip(cc,rr)):
                    eq((int(z["cell"]),Q(z["cell_lo"]),Q(z["cell_hi"]),bool(int(z["cell_lo_closed"])),bool(int(z["cell_hi_closed"]))),(i,*cell),"cell identity")
                    st,it,w,signature=solve(sc,cell,Q(group["false_cap"]))
                    eq(st,z["status"],"common status");eq(signature,z["response_sets"],"pure correspondence")
                    if it:
                        eq((Q(z["feasible_lo"]),Q(z["feasible_hi"]),bool(int(z["feasible_lo_closed"])),bool(int(z["feasible_hi_closed"]))),it,"exact participation interval")
                        eq(tuple(Q(z[k]) for k in ("witness_pool","transfer_min","transfer_max","worst_worker_margin","worst_firm_margin","worst_joint_margin","worst_false_victims","all_mutual_cooperation")),w,"exact witness")
                    else:eq(z["feasible_lo"],"","no admission")
                    total+=1
    eq(total,len(archive),"all archived cells")
    print("PASS",total,"IV-M07 common cells;",checks,"fixed-q regression assertions")
if __name__=="__main__":main()
