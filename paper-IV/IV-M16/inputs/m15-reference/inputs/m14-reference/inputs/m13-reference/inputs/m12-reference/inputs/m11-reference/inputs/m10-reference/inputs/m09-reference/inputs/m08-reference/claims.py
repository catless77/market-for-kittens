"""Research claim witnesses, including fixed-p, k=0 paid robust margin bounds."""
from fractions import Fraction as Q
from collections import defaultdict
from itertools import product
import json
import audit as a
D=a.D/"m08-results"
def main():
    front=a.read(D/"attribution-frontier.csv");co=a.read(D/"cooperation-frontier.csv")
    bands=a.read(D/"cooperation-bands.csv");fee=a.read(D/"quality-fee-headroom.csv")
    assert len(front)==len(co)==900 and len(fee)==180 and len(bands)==360
    assert sum(int(z["feasible_cells"]) for z in front)==10154
    assert sum(int(z["cooperation_cells"]) for z in co)==9264
    assert sum(bool(z["cooperation_q_union"]) for z in co)==350
    assert sum(bool(z["cooperative_q_lo"]) for z in bands)==209
    assert all(not z["cooperation_q_union"] for z in co if z["license"]=="basic")
    assert any(z["q_union"] for z in front if z["license"]=="basic" and z["group"].startswith("C"))
    assert not any(int(z["zero_pool"]) for z in front)
    def row(rows,group,sch,lic="free_benchmark"):
        return next(z for z in rows if z["group"]==group and z["schedule"]==sch and z["team_rate"]=="0" and z.get("license",lic)==lic)
    for sch in ("reviewed","careful_review","precision_review","low_burden"):
        for group in ("H3_all_nominal","H3_all_cost_uncertain"):
            z=row(co,group,sch)
            q=Q(z["cooperation_q_infimum"])
            assert Q(858,1000)<q<Q(859,1000) and z["cooperation_q_infimum_closed"]=="0"
            assert z["cooperation_q_supremum"]=="1" and z["cooperation_q_supremum_closed"]=="1" and ";" not in z["cooperation_q_union"]
    for group in ("A5_both_cost_uncertain","H3_all_cost_uncertain","H5_private_cost_uncertain"):
        z=row(bands,group,"low_burden","complete")
        assert Q(z["cooperative_q_lo"])<Q(9,10) and z["cooperative_q_hi"]=="1"
    assert Q(row(bands,"H3_all_cost_uncertain","reviewed","complete")["cooperative_q_lo"])>Q(9,10)
    assert Q(row(fee,"H3_all_cost_uncertain","reviewed")["fee_supremum"])>Q(1,5)
    assert Q(row(fee,"H3_all_cost_uncertain","low_burden")["fee_supremum"])>Q(3,10)
    assert not any(z["right_censored"]=="1" for z in fee)
    # Independent robust certificate: low_burden, paid complete license, all
    # six short-horizon contexts, both cost scales, q continuously in [.9,1].
    z=row(bands,"H3_all_cost_uncertain","low_burden","complete");p=Q(z["fixed_p"]);k=Q(z["signing_transfer"])
    assert k==0
    raw=defaultdict(dict)
    for v in a.read(a.D/"inputs/m07-reference/m07-results/profile-moments.csv"):
        if v["schedule"]=="low_burden" and v["H"]=="3":raw[v["world"],int(v["H"]),v["institution"]][v["A_rule"],v["B_rule"]]=v
    games={"/".join(map(str,(*ctx,c))):{ab:a.game(v,Q(0),c) for ab,v in raw[ctx].items()} for ctx,c in product(raw,(Q(1),Q(3,2)))}
    cells=[v for v in a.read(D/"response-cells.csv") if v["schedule"]=="low_burden" and v["group"]=="H3_all_cost_uncertain" and v["team_rate"]=="0"]
    intersections=[];wm=[];fm=[];jm=[];err=[]
    for v in cells:
        cell=a.parse(v["cell_vertices"])
        poly=a.open_intersection(cell,[(-p,Q(1),Q(0)),(p,-Q(1),Q(0)),(-Q(9,10)*p,Q(0),Q(1))])
        if not poly:continue
        status,actual,sig=a.inspect(games,a.mean(poly),Q(1,50))
        assert status=="SCREEN_PASS" and all(x[10] for x in actual)
        intersections.append(a.proj(cell,poly))
        for pt in poly:
            for x in actual:
                wm.append(min(a.val(x[0],pt),a.val(x[1],pt))+k-x[5])
                fm.append(a.val(x[2],pt)-Q(1,10)*x[4]-2*k-x[6])
                jm.append(x[3]-Q(1,10)*x[4]-2*x[5]-x[6]);err.append(x[9])
    assert a.union(intersections)==[(Q(9,10),Q(1),True,True)]
    assert min(min(wm),min(fm),min(jm))>0 and max(err)<=Q(1,50)
    def f(x):return f"{float(x):.9f} ({x})"
    print("PASS complete cooperation frontier and fee headroom claims")
    print("PAID ROBUST WITNESS: low_burden H3 all, cost scales 1 and 3/2, q in [9/10,1], team rate 0, fee 1/10")
    for name,value in (("fixed_pool",p),("signing_transfer",k),("worst_worker_lower_bound",min(wm)),("worst_firm_lower_bound",min(fm)),("worst_joint_lower_bound",min(jm)),("worst_expected_false_victims",max(err))):print(name,f(value))
if __name__=="__main__":main()
