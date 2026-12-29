"""Reproducible research-claim witnesses over independently audited CSVs."""
from pathlib import Path
from fractions import Fraction as Q
import csv
D=Path(__file__).parent/"m07-results"
def read(n):
    with open(D/n,newline="") as f:return list(csv.DictReader(f))
s=read("group-summary.csv");single=read("scenario-admission.csv");sel=read("selected-representatives.csv")
schedules=("reviewed","careful_review","precision_review","low_burden")
def rows(group,sch="reviewed"):return [z for z in s if z["group"]==group and z["schedule"]==sch]
def admitted(group,sch="reviewed"):return sum(int(z["feasible_cells"]) for z in rows(group,sch))
def rate0(group,sch="reviewed"):return next(z for z in rows(group,sch) if z["team_rate"]=="0")
def winner(group,sch="reviewed"):return next(z for z in sel if z["group"]==group and z["schedule"]==sch and z["status"]=="SELECTED_REPRESENTATIVE")
assert len(s)==230 and sum(int(z["cells"]) for z in s)==8736
assert sum(int(z["feasible_cells"]) for z in s)==783
assert all(z["feasible_cells"]==z["all_cooperation_cells"] for z in s)
assert len(single)==1340 and len(sel)==46
assert admitted("A5_private_nominal")==17 and admitted("H3_all_nominal")==42
for g in ("A5_private","A5_both","H3_all","H5_private"):
    assert admitted(g+"_attribution_only")==0
    assert admitted(g+"_cost_only")>0
assert admitted("A5_both_nominal")>0 and admitted("H3_private_nominal")>0 and admitted("H3_all_nominal")>0
assert admitted("A5_private_strict_errors")==0
for sch in schedules[1:]:
    assert admitted("A5_private_strict_errors",sch)>0
    assert Q(winner("A5_private_strict_errors",sch)["worst_false_victims"])<=Q(1,100)
for sch in schedules:
    for g in ("A5_records_uncertain","H3_all_uncertain","H5_private_uncertain"):
        assert admitted(g,sch)==0
        assert all(z["common_status"]=="SOME_SCENARIO_NOT_ADMITTED" for z in rows(g,sch))
    for h,qs,inst in ((3,("1/2","3/4"),("private_free","shared_record")),(5,("3/4",),("private_free",))):
        for w in ("constructed_A","constructed_B","constructed_C"):
            for q in qs:
                for c in ("1","3/2"):
                    for i in inst:
                        rr=[z for z in single if (z["schedule"],int(z["H"]),z["world"],z["accuracy"],z["cost_scale"],z["institution"],z["false_cap"])==(sch,h,w,q,c,i,"1/50")]
                        assert len(rr)==5
                        if w!="constructed_C":assert not any(int(z["feasible_cells"]) for z in rr)
                        else:assert int(next(z for z in rr if z["team_rate"]=="0")["feasible_cells"])>0
    for g in ("H3_all_nominal","H5_private_nominal","A5_private_nominal"):
        assert admitted(g,sch)>0
        assert Q(rate0(g,"low_burden")["feasible_width"])>=Q(rate0(g,sch)["feasible_width"])
for z in s:
    assert z["common_status"]!="COMMON_ONLY_NONADMISSION"
# In H3 A/B the non-admission diagnosis is complete even at individual
# scenario level: none of these cells is unresolved or fails on harm/error.
for sch in schedules:
    for q,nonprod,part in (("1/2",392,240),("3/4",488,240)):
        rr=[z for z in single if z["schedule"]==sch and z["H"]=="3" and z["world"] in ("constructed_A","constructed_B") and z["accuracy"]==q and z["false_cap"]=="1/50"]
        assert len(rr)==40
        assert sum(int(z["nonproductive_cells"]) for z in rr)==nonprod
        assert sum(int(z["participation_cells"]) for z in rr)==part
        assert all(int(z[k])==0 for z in rr for k in ("feasible_cells","no_pure_cells","harm_cells","error_cap_cells"))
assert Q(winner("A5_private_strict_errors","precision_review")["worst_false_victims"])<Q(winner("A5_private_strict_errors","low_burden")["worst_false_victims"])
assert Q(winner("A5_private_strict_errors","low_burden")["worst_firm_margin"])>Q(winner("A5_private_strict_errors","precision_review")["worst_firm_margin"])
print("PASS claim witnesses: attribution-only non-admission, cost-only feasibility, stricter error-cap restoration, scenario-level failure and nominal width comparison")
