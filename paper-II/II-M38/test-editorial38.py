#!/usr/bin/env python3
"""Reject selected editorial or numerical semantic corruptions in disposable fixtures."""
from pathlib import Path
import tempfile, shutil, subprocess, sys
root=Path(__file__).resolve().parent
needed=["verify-editorial38.py","paper.tex","new-analysis.tex","model-appendix.tex","generated/detref.tex",
        "evidence/II-M10/expected/frontiers.csv","evidence/II-M11/expected/origins.csv","evidence/II-M11/expected/worlds.csv",
        "m38-results/ledger-grid.csv","m38-results/fresh-witnesses.csv","m38-results/fresh-regimes.csv"]
mutations=[
    ("DUPLICATE_LABEL","new-analysis.tex",r"\label{tab:fractional-ledger}",r"\label{tab:ledger}"),
    ("EXCLUDED_ENDPOINT","paper.tex","0.088498011","0.0885"),
    ("ORIGIN_SELECTION","model-appendix.tex","22 central origin records form 12 groups","22 central origin records form 22 groups"),
    ("DETERMINISTIC_COUNT","generated/detref.tex","31 & 1","30 & 1"),
    ("FRESH_NOT_DIFFERENCE","m38-results/fresh-witnesses.csv","0.0186715931603728","0.0215816982819801"),
    ("LEDGER_WRONG_ACTION","m38-results/ledger-grid.csv",'"stop"','"bridge"')]
with tempfile.TemporaryDirectory() as d:
    p=Path(d)
    for name in needed:
        target=p/name; target.parent.mkdir(parents=True,exist_ok=True); shutil.copyfile(root/name,target)
    args=[sys.executable,str(p/"verify-editorial38.py")]
    subprocess.run(args,check=True)
    for name,rel,a,b in mutations:
        f=p/rel; original=f.read_text(); assert a in original,name
        f.write_text(original.replace(a,b,1))
        r=subprocess.run(args,capture_output=True,text=True)
        assert r.returncode!=0 and "AssertionError" in r.stderr,name
        f.write_text(original); print("PASS rejected M38_"+name)
print("PASS six M38 semantic mutants.")
