from bounds import *
import json,sys
from collections import Counter
ROOT=Path(__file__).parent
OUTPUT=Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/"results"
OUTPUT.mkdir(exist_ok=True,parents=True)
def write(name,rows):
    rows=list(rows)
    with (OUTPUT/name).open("w",newline="") as fp:
        w=csv.DictWriter(fp,fieldnames=list(rows[0]))
        w.writeheader()
        for row in rows:
            w.writerow({k:(format(float(v),".12g") if isinstance(v,F) else v) for k,v in row.items()})
labels=cases(ROOT/"evidence.csv")
case_rows=[]; grid=[]; witnesses=[]; joints=[]
for label,source,basis,p0,p1 in labels:
    blo,bhi,hlo,hhi=response_bounds(p0,p1)
    case_rows.append(dict(case=label,source=source,basis=basis,p0=p0,p1=p1,delta=p1-p0,benefit_lo=blo,benefit_hi=bhi,harm_lo=hlo,harm_hi=hhi))
    for s,c,d,mode in product(map(F,("0",".1",".25",".5",".75",".9","1")),map(F,("0",".05",".1",".2",".4",".6","1")),map(F,("0",".01",".03",".1")),MODES):
        grid.append({"case":label,**analyze(p0,p1,s,c,d,mode)})
    if basis in ("reported_pair","constructed_ITT_pair"):
        for mode,target in product(MODES,("low","high","independent")):
            for sig,y0,y1,mass in witness(p0,p1,F(".5"),mode,target):
                witnesses.append(dict(case=label,variant=mode,target=target,sig=sig,y0=y0,y1=y1,mass=mass))
        for target,b in [("low",blo),("high",bhi)]:
            for y0,y1,mass in [(0,0,1-p0-b),(0,1,b),(1,0,b-(p1-p0)),(1,1,p1-b)]:
                joints.append(dict(case=label,target=target,y0=y0,y1=y1,mass=mass))
assert len(grid)==10976
write("cases.csv",case_rows)
write("policy-grid.csv",grid)
write("signal-witnesses.csv",witnesses)
write("response-witnesses.csv",joints)
ref=[r for r in grid if r["case"] in ("PS_point","WB_point") and r["s"]==F(".5") and ((r["c"]==F(".2") and r["d"]==F(".03")) or (r["case"]=="WB_point" and r["c"]==F(".05") and r["d"]==F(".01")))]
write("reference.csv",ref)
summary=[]
for label,_,_,_,_ in labels:
    for mode in MODES:
        r=[x for x in grid if x["case"]==label and x["variant"]==mode]
        summary.append(dict(case=label,variant=mode,rows=len(r),possible_strict_gain=sum(v["possible_strict_gain"] for v in r),uniform_strict_gain=sum(v["uniform_strict_gain"] for v in r),minimax_screen_only=sum(not any(x in v["minimax_policy"].split("|") for x in ("NEVER","ALWAYS")) for v in r),maximin_screen_only=sum(not any(x in v["maximin_policy"].split("|") for x in ("NEVER","ALWAYS")) for v in r)))
write("grid-summary.csv",summary)
print("PASS",len(grid),"exact policy rows,",len(witnesses),"signal witness cells,",len(joints),"response witness cells")
