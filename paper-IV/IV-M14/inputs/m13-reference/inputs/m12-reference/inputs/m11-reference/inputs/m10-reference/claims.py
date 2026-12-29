"""Research-note claim checks bound to sealed CSVs and independent audit."""
from pathlib import Path
from fractions import Fraction as Q
import csv,collections
R=Path(__file__).resolve().parent/"m10-results"
def read(n):
    with open(R/n,newline="") as f:return list(csv.DictReader(f))
s=read("selection.csv");r=read("response-cells.csv");p=read("proof-summary.csv");c=read("conflict-summary.csv")
assert len(s)==60 and len(r)==5488 and len(c)==15
assert collections.Counter(z["suffix"] for z in r)=={"SCREEN_PASS":2284,"NONPRODUCTIVE_RESPONSE":2352,"UNRESOLVED_NO_PURE":778,"FALSE_DISCIPLINE_CAP":74}
assert sum(z["suffix"]=="SCREEN_PASS" and z["all_cooperate"]=="1" for z in r)==1674
assert all(z["qualification"]=="GAP_CERTIFIED" and 0<=Q(z["gap"])<=Q(1,100000) for z in s)
assert sum(Q(z["lower"])>Q(z["m09_sup"]) for z in s)==50
assert collections.Counter(z["objective"] for z in s if Q(z["lower"])>Q(z["m09_sup"]))=={"firm":30,"joint":20}
assert all(z["schedule"]=="low_burden" and Q(z["signing"])==0 and z["all_cooperate"]=="1" and min(Q(z[x]) for x in ("worker_margin","firm_margin","joint_margin"))>0 for z in s)
assert all(z["verdict"]=="DISJOINT" and int(z["residuals"])==int(z["common_witnesses"])==0 for z in c)
assert sum(int(z["nodes"]) for z in p)==24012
assert sum(int(z["roots"]) for z in p)==23748
assert sum(int(z["leaves"]) for z in p)==23880
assert sum(int(z["residuals"]) for z in p)==0
assert sum(int(z["leaves"]) for z in c)==6852
by={(z["group"],z["technology"],z["screen"],z["objective"]):z for z in s}
assert all(Q(z["lower"])==Q(by[g,t,"cooperative",o]["lower"]) for (g,t,sc,o),z in by.items() if sc=="productive")
f,j=[by["H3_all_cost_uncertain","convex","cooperative",o] for o in ("firm","joint")]
assert Q(f["firm_margin"])>Q(j["firm_margin"]) and Q(j["joint_margin"])>Q(f["joint_margin"])
assert Q(f["q0"])>Q(j["q0"]) and Q(f["fee"])>Q(j["fee"]) and Q(f["pool"])<Q(j["pool"])
assert Q(j["worker_margin"])>Q(f["worker_margin"])
for z in (f,j):
    print("H3 convex",z["objective"],"p/q0/fee/W/F/J:",
          *[format(float(Q(z[k])),".9f") for k in ("pool","q0","fee","worker_margin","firm_margin","joint_margin")],
          "certified interval",format(float(Q(z["lower"])),".9f"),format(float(Q(z["upper"])),".9f"))
print("PASS research-note aggregate and H3 directional claims; 15 dual exclusions")
