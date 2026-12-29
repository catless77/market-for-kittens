"""Exact two-dimensional response geometry, quality licenses and headroom."""
from itertools import product
from collections import Counter
from fractions import Fraction as Q
import geometry as g,model8 as m
D=m.HERE/"m08-results"
CELL="schedule group team_rate cell dimension cell_vertices screen_status response_sets".split()
REG="schedule group team_rate license cell polygon q_lo q_hi q_lo_closed q_hi_closed zero_pool witness_p witness_q signing_transfer transfer_max worst_worker_margin worst_firm_margin worst_joint_margin worst_false_victims all_mutual_cooperation".split()
SUM="schedule group team_rate license capacity fee cells screen_pass feasible_cells participation_or_capacity_rejected q_union q_infimum q_infimum_closed q_supremum q_supremum_closed zero_pool all_cooperation_cells".split()
FEE="schedule group team_rate zero_fee_admitted fee_supremum fee_supremum_attained right_censored".split()
BAND="schedule group team_rate license fixed_p signing_transfer guaranteed_q_lo guaranteed_q_lo_closed guaranteed_q_hi q_union".split()

def sig(rr):
    return ";".join(k+":"+",".join(a+"|"+b for a,b in r) for k,r in rr.items())
def interval(v):return (str(v[0]),str(v[1]),int(v[2]),int(v[3])) if v else ("","","","")
def qone(cell):return all(x==y for x,y in cell)
def fee_headroom(screened,maxfee):
    candidates=[]
    for cell,z in screened:
        if not qone(cell):continue
        pl,ph=cell[0][0],cell[-1][0]
        if len(cell)>2:continue
        domain=g.hull([(pl,Q(0)),(ph,Q(0)),(ph,maxfee),(pl,maxfee)])
        lower={(Q(0),Q(0),Q(0))};upper={(m.CAP,Q(0),Q(0))}
        for v in z:
            lower.update((v.uf-l[0],-l[1]-l[2],Q(0)) for l in (v.a,v.b))
            upper.add(((v.f[0]-v.ff)/2,(v.f[1]+v.f[2])/2,-v.d/2))
        poly=g.intersect(domain,[g.sub(u,l) for l in lower for u in upper])
        if not poly:continue
        def admitted(p):return pl<p[0]<ph if pl<ph else p[0]==pl
        if not admitted(g.centroid(poly)):continue
        h=max(p[1] for p in poly)
        attained=admitted(g.centroid([p for p in poly if p[1]==h]))
        candidates.append((h,attained))
    if not candidates:return (0,"","","")
    h=max(v[0] for v in candidates)
    return 1,str(h),int(any(x==h and a for x,a in candidates)),int(h==maxfee)
def robust_band(screened,fee):
    pints=[]
    for cell,z in screened:
        if not qone(cell):continue
        poly=g.feasible(cell,m.constraints(z,fee,fixed_k=Q(0)))
        if poly:
            it=g.projection(cell,poly,ratio=False)
            if it:pints.append(it)
    pp=g.unions(pints)
    if not pp:return ("","","","","","")
    a,b,_,_=max(pp,key=lambda v:(v[1]-v[0],-v[0]))
    p=(a+b)/2
    if not p:return ("","","","","","") # q unidentified at p=0
    qi=[]
    for cell,z in screened:
        poly=g.feasible(cell,m.constraints(z,fee,fixed_k=Q(0))+[(-p,Q(1),Q(0)),(p,-Q(1),Q(0))])
        if poly:
            q=g.projection(cell,poly)
            if q:qi.append(q)
    qu=g.unions(qi)
    last=next((v for v in qu if v[1]==1 and v[3]),None)
    assert last,"chosen positive pool must admit q=1"
    return str(p),"0",str(last[0]),int(last[2]),"1",g.interval_text(qu)

def main():
    data=m.load();cfg=m.design();records=[];regs=[];summ=[];fees=[];bands=[];cache={}
    assert Q(cfg["pool_max"])==g.P and Q(cfg["signing_cap"])==m.CAP
    configs=[(v["name"],Q(v["capacity"]),Q(v["fee"])) for v in cfg["licenses"]]
    for schedule in cfg["schedules"]:
      for group in cfg["groups"]:
        ctx=m.contexts(group,data);cs=list(map(Q,group["cost_scale"]));cap=Q(group["false_cap"])
        for t in map(Q,cfg["team_rates"]):
            key=(schedule,tuple(ctx),t)
            if key not in cache:
                base=[m.game(data,schedule,c,t,Q(1)) for c in ctx]
                cache[key]=g.cells(l for game in base for l in m.lines(game))
            cells=cache[key]
            games={"/".join(map(str,(*c,v))):m.game(data,schedule,c,t,v) for c,v in product(ctx,cs)}
            screened=[]
            # Pure responses do not depend on monitor expense scaling or the
            # licensing fee; only participation uses those firm costs.
            for i,cell in enumerate(cells):
                st,z,rr=m.screen(games,g.centroid(cell),cap)
                records.append((schedule,group["name"],str(t),i,min(len(cell)-1,2),g.poly_text(cell),st,sig(rr)))
                if st=="SCREEN_PASS":screened.append((i,cell,z))
            for name,qcap,fee in configs:
                qi=[];zero=False;count=coop=0
                for i,cell,z in screened:
                    poly=g.feasible(cell,m.constraints(z,fee,qcap))
                    if not poly:continue
                    p=g.centroid(poly);iszero=p==g.ORIGIN
                    if iszero:zero=True;it=None
                    else:
                        it=g.projection(cell,poly)
                        assert it and it[1]<=qcap
                        qi.append(it)
                    w=m.margins(z,p,fee);count+=1;coop+=w[-1]
                    regs.append((schedule,group["name"],str(t),name,i,g.poly_text(poly),*interval(it),int(iszero),str(p[0]),str(p[1]/p[0]) if not iszero else "",*map(str,w[:6]),w[-1]))
                if zero:qi.append((Q(0),qcap,True,True))
                u=g.unions(qi)
                summ.append((schedule,group["name"],str(t),name,str(qcap),str(fee),len(cells),len(screened),count,len(screened)-count,g.interval_text(u),str(u[0][0]) if u else "",int(u[0][2]) if u else "",str(u[-1][1]) if u else "",int(u[-1][3]) if u else "",int(zero),coop))
                if name in cfg["band_licenses"]:
                    bands.append((schedule,group["name"],str(t),name,*robust_band([(c,z) for _,c,z in screened],fee)))
            fees.append((schedule,group["name"],str(t),*fee_headroom([(c,z) for _,c,z in screened],Q(cfg["fee_headroom_cap"]))))
        print("PASS arrangement",schedule,group["name"],flush=True)
    m.write(D/"response-cells.csv",CELL,records)
    m.write(D/"admitted-regions.csv",REG,regs)
    m.write(D/"attribution-frontier.csv",SUM,summ)
    m.write(D/"quality-fee-headroom.csv",FEE,fees)
    m.write(D/"fixed-contract-bands.csv",BAND,bands)
    print("PASS",len(records),"response cells;",len(regs),"admitted subcells;",len(summ),"frontier rows;",len(fees),"fee rows;",len(bands),"band rows",flush=True)
if __name__=="__main__":main()
