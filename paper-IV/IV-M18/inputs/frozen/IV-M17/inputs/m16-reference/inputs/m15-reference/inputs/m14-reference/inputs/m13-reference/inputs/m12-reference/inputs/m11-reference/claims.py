"""Research-note assertions tied to sealed exact frontier data."""
from pathlib import Path
from fractions import Fraction as Q
import csv,collections
HERE=Path(__file__).resolve().parent
R=HERE/"m11-results";REF=HERE/"inputs/m10-reference/m10-results"
def read(path):
    with open(path,newline="") as f:return list(csv.DictReader(f))
s=read(R/"frontier.csv");p=read(R/"proof-summary.csv");b=read(R/"frontier-bands.csv")
team=read(R/"team-restriction-summary.csv");tp=read(R/"team-restriction-proof.csv")
old=read(REF/"selection.csv")
assert len(s)==410 and len(p)==205 and len(b)==350 and len(team)==4 and len(tp)==1105
assert all(z["qualification"]=="GAP_CERTIFIED" and 0<=Q(z["gap"])<=Q(1,100000) for z in s)
assert all(z["proof_scope"]=="productive" and z["all_cooperate"]=="1" and z["schedule"]=="low_burden" and Q(z["signing"])==0 and min(Q(z[k]) for k in ("worker_margin","firm_margin","joint_margin"))>0 for z in s)
assert collections.Counter(z["team_rate"] for z in s)=={"0":340,"1/20":70}
for col,value in (("roots",94596),("nodes",95812),("leaves",95204),("residuals",0)):
    assert sum(int(z[col]) for z in p)==value
assert sum(int(z["leaves"]) for z in team)==1105 and sum(int(z["residuals"]) for z in team)==0
by={(z["group"],z["technology"],z["direction"],z["screen"],z["level"]):z for z in s}
assert all(Q(z["lower"])==Q(by[g,t,d,"cooperative",l]["lower"]) for (g,t,d,sc,l),z in by.items() if sc=="productive")
def rr(direction,level):
    return [z for z in s if z["direction"]==direction and z["level"]==level and z["screen"]=="cooperative"]
a=rr("firm_floor","3/4");c=rr("firm_floor","9/10")
assert len(a)==len(c)==15 and all(Q(z["joint_share_lb"])>=Q(9,10) for z in a)
assert sum(Q(z["joint_share_lb"])>=Q(19,20) for z in a)==14
assert sum(Q(z["joint_share_lb"])>=Q(19,20) for z in c)==8
assert sum(Q(z["joint_share_lb"])>=Q(9,10) for z in c)==14
assert all(Q(z["firm_share_lb"])>=Q(9,10) for z in c)
inv=rr("welfare_floor","99/100")
worst=min(inv,key=lambda z:Q(z["firm_share_lb"]));best=max(inv,key=lambda z:Q(z["firm_share_lb"]))
assert (worst["group"],worst["technology"])==("H3_all_cost_uncertain","linear")
assert (best["group"],best["technology"])==("C3_both_cost_uncertain","steep")
def H(d,l):return by["H3_all_cost_uncertain","convex",d,"cooperative",l]
f90=H("firm_floor","9/10");i99=H("welfare_floor","99/100")
assert Q(f90["firm_share_lb"])>=Q(9,10) and Q(f90["joint_share_lb"])>=Q(9649,10000)
assert Q(i99["joint_share_lb"])>=Q(99,100) and Q(i99["firm_share_lb"])>=Q(8472,10000)
low=H("welfare_floor","497/500");high=H("welfare_floor","199/200")
fb=next(z for z in old if z["group"]=="H3_all_cost_uncertain" and z["technology"]=="convex" and z["screen"]=="cooperative" and z["objective"]=="firm")
diff=Q(low["lower"])-Q(high["upper"])
retention_diff=Q(low["lower"])/Q(fb["upper"])-Q(high["upper"])/Q(fb["lower"])
assert diff>Q(2287,100000) and retention_diff>Q(51,100)
assert low["team_rate"]=="0" and high["team_rate"]=="1/20"
assert Q(low["joint_share_lb"])>=Q(497,500) and Q(high["joint_share_lb"])>=Q(199,200)
ts={r["test"]:r for r in team}
assert ts["W99_FEASIBILITY"]["verdict"]=="COMMON_WITNESS" and ts["W99_NEAR_BEST_FIRM"]["verdict"]=="COMMON_WITNESS"
assert ts["W995_FEASIBILITY"]["verdict"]=="EXCLUDED" and ts["W999_FEASIBILITY"]["verdict"]=="EXCLUDED"
assert max(Q(z["width"]) for z in b)>Q(5,100) # continuum bands honestly not uniform-gap
print("H3 convex at 90% firm floor: guaranteed F/J shares",*[format(float(Q(f90[k])),".8f") for k in ("firm_share_lb","joint_share_lb")])
print("H3 convex at 99% welfare floor: guaranteed F/J shares",*[format(float(Q(i99[k])),".8f") for k in ("firm_share_lb","joint_share_lb")])
print("H3 convex 99.4% -> 99.5% welfare floor: certified minimum absolute F loss",format(float(diff),".10f"),"minimum share loss",format(float(retention_diff),".10f"))
print("PASS research-note aggregate, compromise, heterogeneity, cliff and restricted-team claims")
