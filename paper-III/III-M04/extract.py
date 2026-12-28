#!/usr/bin/env python3
"""Read-only selection of the exact M38 ledger38.R named kernel inputs."""
import csv, hashlib, shutil, sys
from pathlib import Path
PINS={
"paper-II/II-M27/SHA256SUMS":"7796d9c80243207c0b78675d13fd19b5035e7b7e1f066468c18a07535cf1b13c",
"paper-II/II-M27/baseline/m16/expected/kernels.csv":"fc4c96fb65f62502903bd2908ef2645302510f08b775264e9f6178711d86f423",
"paper-II/II-M27/baseline/m17/expected/marginal.csv":"a4689411aa83e3e3e4897055730a3abbe406908d8baed0a2a44b25e93dec6f0c",
"paper-II/II-M27/baseline/m17/expected/reach_states.csv":"adf8abf30f821b785fe8648f14ec6134dfb8bb82024cae3b80fbac6b9839e41f",
"paper-II/II-M27/baseline/m17/expected/worlds.csv":"22acb22c78b5c36ab742615c301500edb4746dc0ecf54cadb2a679dd411e9661",
"paper-II/II-M27/expected/regimes.csv":"74b5e996fae9d9680dc7149a4278c5000512089b722afa1513c24e8bb5780a05",
"paper-II/II-M38/ledger38.R":"285cece16517d0337d2b4292f7c6689bd2f5feb089e4c80acf1d77022bd71bf0",
"paper-II/II-M38/SHA256SUMS":"ae323c2fed1e0f5b82b1853e04690f9492f2c925482b6510a906bb8610492552",
"paper-II/II-M38/m37-results/rescaled-rules.csv":"e4bef091c7d9d775e7010cc94aa4e527c1014f3729e9ba51419587d0ab19a3da",
"paper-II/II-M38/m37-results/rescaled-support.csv":"c2f03b2d19b0240c44a510438bb79978f10af975df434b5003c6e4a907f8502a",
"paper-II/II-M38/m37-results/ledger-results.csv":"a2c49588c9a05a7010a0b8d8d24ad8e0e74977cc697af4e79d5da7b5a5d38f34",
"paper-II/II-M38/m37-results/hold/rescaled-rules.csv":"19417221772e984d90809de557c22683ae451a2be9506c103947c8028eb80fdb",
"paper-II/II-M38/m37-results/hold/rescaled-support.csv":"329720483e4837aeb2f627729828e534cded3a8ee64ff3ccc1c30b29bd09c81d",
"paper-II/II-M38/m37-results/hold/ledger-results.csv":"1e2409ff3a4999508f40c542673849ae6c8be2fc62975ca96ccae83123d32ccc",
"paper-II/II-M38/m38-results/ledger-grid.csv":"4d1ef730003786a4723e1158dcaf8e88dc7c0bf188cf9d85f52a6e4a802b27ea",
}
SC="low_heavy_J3_B26"
def rows(p):
    with p.open(newline="") as f: yield from csv.DictReader(f)
def write(path, rows):
    rows=list(rows)
    assert rows
    with path.open("w",newline="") as f:
        w=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator="\n");w.writeheader();w.writerows(rows)
def extract(repo,out):
    repo=Path(repo);out=Path(out);out.mkdir(parents=True,exist_ok=True)
    for p,s in PINS.items():
        assert hashlib.sha256((repo/p).read_bytes()).hexdigest()==s,p
    a=repo/"paper-II/II-M27"
    b=repo/"paper-II/II-M38"
    f=list(rows(a/"baseline/m16/expected/kernels.csv"))
    m=list(rows(a/"baseline/m17/expected/marginal.csv"))
    edge=[r for r in rows(a/"baseline/m17/expected/reach_states.csv") if r["graph_id"]==SC+":baseline:2:0.75:2" and r["end"]=="2184"]
    assert {84,784,2184}<={int(r["start"]) for r in edge}
    w=[r for r in rows(a/"baseline/m17/expected/worlds.csv") if r["scenario"]==SC and r["base_environment"] in ("p01:w005","p01:w006","p01:w012")]
    assert w and all(float(r["train_success"])==.35 and float(r["pass_scale"])==.75 for r in w)
    reg=[r for r in rows(a/"expected/regimes.csv") if r["regime"]=="r110"]
    assert len(reg)==1 and tuple(float(reg[0][k]) for k in ("screen","retention","training"))==(.65,.8,1.)
    # Same names and path filters as M38 ledger38.R; retain unscaled text values.
    worlds={
        "A":[r for r in m if r["scenario"]==SC and r["base_environment"]=="p01:w006" and r["path_id"]=="early" and int(r["state"])==(784 if r["t"]=="1" else 2184)],
        "X":[r for r in f if r["scenario"]==SC and r["environment"]=="frozen:late_deep:p01:w012"],
        "Y":[r for r in m if r["scenario"]==SC and r["base_environment"]=="p01:w005" and r["path_id"]=="early" and int(r["state"])==(84 if r["t"]=="1" else 2184)]}
    outrows=[]
    for name,rs in worlds.items():
        assert len(rs)==16 and len({(r["t"],r["skill"],r["action"]) for r in rs})==16
        for r in sorted(rs,key=lambda r:(int(r["t"]),r["skill"],r["action"])):
            outrows.append({"world":name,"source_environment":r.get("base_environment",r.get("environment")),"path":r.get("path_id","late_deep"),"state":r.get("state",""),**{k:r[k] for k in ("t","skill","action","hire","flag","reject","retain")}})
    write(out/"kernels.csv",outrows);write(out/"regime.csv",reg)
    for h,sub in [(3,""),(5,"hold/")]:
        for name in ("rescaled-rules.csv","rescaled-support.csv","ledger-results.csv"):
            shutil.copyfile(b/("m37-results/"+sub+name),out/(f"H{h}-"+name))
    shutil.copyfile(b/"m38-results/ledger-grid.csv",out/"ledger-grid.csv")
    write(out/"source-pins.csv",({"repo_path":p,"sha256":v} for p,v in sorted(PINS.items())))
if __name__=="__main__":
    assert len(sys.argv)==3
    extract(sys.argv[1],sys.argv[2])
