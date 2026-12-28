#!/usr/bin/env python3
"""Read-only, pinned M27 finite bank slice and M04 exact correspondence files."""
from pathlib import Path
import csv,hashlib,shutil,sys
M04="paper-III/III-M04/"
M27="paper-II/II-M27/"
MANIFEST="39ae993e6900a3e30ed526910f967d80ce2c97da530f24c44e540751d113b8e6"
PINS={
 M27+"SHA256SUMS":"7796d9c80243207c0b78675d13fd19b5035e7b7e1f066468c18a07535cf1b13c",
 M27+"baseline/m16/expected/kernels.csv":"fc4c96fb65f62502903bd2908ef2645302510f08b775264e9f6178711d86f423",
 M27+"expected/regimes.csv":"74b5e996fae9d9680dc7149a4278c5000512089b722afa1513c24e8bb5780a05",
 M04+"SHA256SUMS":MANIFEST,
}
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):
 with p.open(newline="") as f:yield from csv.DictReader(f)
def write(p,rows):
 rows=list(rows);assert rows
 with p.open("w",newline="") as f:
  w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator="\n");w.writeheader();w.writerows(rows)
def extract(repo,out):
 repo=Path(repo);out=Path(out);out.mkdir(parents=True,exist_ok=True)
 for p,h in PINS.items():assert digest(repo/p)==h,p
 m=repo/M04
 for row in (m/"SHA256SUMS").read_text().splitlines():
  h,p=row.split();assert digest(m/p)==h,p
 # Copy exact M04 model and small evidence for standalone executable comparison.
 for file in ("model.py","evidence/kernels.csv","generated/publication-breakpoint.csv","generated/publication-sensitivity.csv","generated/trigger-worlds.csv"):
  dest=out/"m04"/file;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(m/file,dest)
 fields=("t","action","hire","flag","reject","retain")
 raw=[r for r in read(repo/M27/"baseline/m16/expected/kernels.csv") if r["scenario"]=="low_heavy_J3_B26" and r["skill"]=="L"]
 labels={r["environment"] for r in raw}
 assert len(raw)==8640 and len(labels)==1080
 assert all(sum(x["environment"]==y for x in raw)==8 for y in labels)
 assert {y.split(":")[0] for y in labels}=={"frozen","worker_first","firm_first"}
 outrows=[{"label":r["environment"],**{k:r[k] for k in fields}} for r in raw]
 selected=list(read(m/"evidence/kernels.csv"))
 # X already belongs to finite bank, and A/Y are separately named closure paths.
 for r in selected:
  if r["skill"]!="L":continue
  if r["world"]=="X":
   z=[x for x in raw if x["environment"]=="frozen:late_deep:p01:w012" and x["t"]==r["t"] and x["action"]==r["action"]]
   assert len(z)==1 and all(z[0][k]==r[k] for k in fields),r
  else:
   assert r["world"] in ("A","Y")
   outrows.append({"label":"closure_named:"+r["world"],**{k:r[k] for k in fields}})
 assert len(outrows)==8656 and len({r["label"] for r in outrows})==1082
 write(out/"low-kernels.csv",sorted(outrows,key=lambda r:(r["label"],int(r["t"]),r["action"])))
 shutil.copyfile(repo/M27/"expected/regimes.csv",out/"regimes.csv")
 write(out/"source-pins.csv",({"repo_path":p,"sha256":v} for p,v in sorted(PINS.items())))
if __name__=="__main__":
 assert len(sys.argv)==3
 extract(sys.argv[1],sys.argv[2])
