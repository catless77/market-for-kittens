"""Reproduce the fixed synthetic experiment, and tally the documented gate."""
import csv, json
from itertools import product
from pathlib import Path
from synthetic import POLICIES, admit, fixtures, solve, required_n, mde
DIR=Path(__file__).resolve().parent

def write(name,rows):
    rows=list(rows)
    with (DIR/name).open("w",newline="") as f:
        writer=csv.DictWriter(f,fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)

def num(x): return f"{float(x):.12f}"
def main():
    with (DIR/"source-audit.csv").open(newline="") as f:
        audits=list(csv.DictReader(f))
    gates=[f"criterion_C{i}" for i in range(1,7)]
    if not audits or len({a["source_id"] for a in audits})!=len(audits):
        raise ValueError("bad audit roster")
    for a in audits:
        verdict="ADMITTED" if admit([a[x] for x in gates]) else "NO_ADMISSION"
        if verdict != a["disposition"]:
            raise ValueError("inconsistent audit disposition")
    assert not any(admit([a[x] for x in gates]) for a in audits)
    disposition=dict(milestone="V-M07", terminal="ACQUISITION_GATE_CLOSED_NO_ADMISSION",
                     source_rows=len(audits), admitted=0, real_joint_data=False,
                     individual_calibration=False, H1_H4="NOT_ADMITTED",
                     H5="CONDITIONAL_ONLY", next="V-M08_METHODOLOGICAL_MANUSCRIPT")
    (DIR/"disposition.json").write_text(json.dumps(disposition,indent=2)+"\n")
    cellrows=[]
    results=[]
    for name,cells in fixtures().items():
        cellrows += [dict(case=name,block=b,S=s,A=a,n_assigned=n,n_observed=m,n_success=y)
                     for b,s,a,n,m,y in cells]
        r=solve(cells)
        row=dict(case=name,synthetic="YES",p=num(r["p"]))
        for s in (0,1):
            for a in (0,1):
                row[f"risk{s}{a}_lo"],row[f"risk{s}{a}_hi"]=map(num,r["arms"][s,a])
            row[f"d{s}_lo"],row[f"d{s}_hi"]=num(r["lo"][s]),num(r["hi"][s])
        for k in ("delta_lo","delta_hi","x_lo","x_hi"): row[k]=num(r[k])
        for k in POLICIES:
            for stat in ("min","max","regret"): row[f"{k}_{stat}"]=num(r[stat][k])
        for k in ("PLUS_uniform","PLUS_possible","MINUS_uniform","MINUS_possible"):
            row[k]=str(r[k]).upper()
        row["maximin"],row["minimax"]=r["maximin"],r["minimax"]
        results.append(row)
    write("synthetic-cells.csv",cellrows)
    write("completion-results.csv",results)
    write("planning.csv",(dict(p=p,interaction=h,retention=r,n_eff=n,n_nominal=N)
                         for p,h,r in product((.2,.5,.8),(.05,.10,.15,.20),(.7,.85,1.))
                         for n,N in [required_n(p,h,r)]))
    write("mde-reference.csv", (dict(hypothetical_n=n,p=.5,retention=1,
                                    mde=num(mde(n,.5)),source_label=label)
                               for n,label in [(803,"WB eligible, not effective N"),(1500,"BRA planned, not attained N")]))
    print(f"PASS: {len(audits)} audit rows, zero admitted; {len(results)} synthetic cases, {len(cellrows)} fabricated cells, 36 planning cases.")
if __name__=="__main__": main()
