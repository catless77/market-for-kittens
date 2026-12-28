#!/usr/bin/env python3
"""Check exact source labels, scope, and evidence-bearing precision repairs."""
import csv, pathlib, re, sys, collections
root=pathlib.Path(__file__).resolve().parent
def check_sources(paths):
    labels=[]
    for p in paths:
        t=pathlib.Path(p).read_text()
        labels.extend(re.findall(r"\\label\{([^}]+)\}", t))
    dup=[a for a,n in collections.Counter(labels).items() if n>1]
    assert not dup, f"DUPLICATE_LABELS: {dup}"
    return labels
def check():
    labels=check_sources(root.glob("*.tex"))
    assert labels.count("tab:ledger")==labels.count("tab:fractional-ledger")==1
    paper=(root/"paper.tex").read_text()
    annex=(root/"model-appendix.tex").read_text()
    new=(root/"new-analysis.tex").read_text()
    assert r"Table~\ref{tab:ledger}. With discount" in paper
    assert "0.088498011" in paper and "that point excluded" in paper
    assert "22 central origin records form 12 groups" in annex and "Origins in a group can respond differently" in annex
    assert r"\label{tab:ledger}" in paper and r"\label{tab:fractional-ledger}" in new
    assert "not an optimized retention measure" in paper and "ex-ante lotteries" in paper
    assert "1.87" in paper and "2.16" in paper and "all 32 cells" in new
    assert r"\max(q,1-q)/4" in new and "regret $1/8$" in new
    assert "31 & 1" in (root/"generated/detref.tex").read_text()
    def rows(path):
        with (root/path).open() as f: return list(csv.DictReader(f))
    o=rows("evidence/II-M11/expected/origins.csv"); world=rows("evidence/II-M11/expected/worlds.csv")
    scenario="low_heavy_J3_B26"
    origins=collections.Counter(r["environment"] for r in o if r["scenario"]==scenario)
    reps={r["environment"]:int(r["source_count"]) for r in world if r["scenario"]==scenario}
    assert origins==reps and len(reps)==12 and sum(origins.values())==22 and sum(n>1 for n in reps.values())==6
    f=min(rows("evidence/II-M10/expected/frontiers.csv"),key=lambda x:float(x["prefix_end"]))
    assert float(f["prefix_end"])==.088498011 and f["prefix_end_included"]=="FALSE" and f["first_failure_kind"]=="point"
    g=rows("m38-results/ledger-grid.csv")
    assert len(g)==32 and len({(r["H"],r["wait"],r["basic"],r["bridge"],r["gate"]) for r in g})==32
    for r in g:
        lo,hi,gap=map(float,(r["lower"],r["upper"],r["gap"]))
        assert 0<=hi-lo<3e-10 and abs(hi-lo-gap)<1e-14
        if r["H"]=="5" and r["bridge"]=="0.5":
            assert lo==0 and hi<3e-10 and r["first"]=="stop" and float(r["best_nonstop"])<-.0253
        else:
            assert r["first"]=="bridge" and abs(lo-(.076015488976 if r["H"]=="3" else .000664534670))<3e-10
    f=rows("m38-results/fresh-witnesses.csv")
    assert len(f)==2 and all(r["worlds"]=="2457504" for r in f)
    e,k,h=map(float,[f[1]["E"],f[1]["K"],f[1]["FRESH"]]); assert abs(h-.01867159316)<1e-10 and h<e-k
    assert len(rows("m38-results/fresh-regimes.csv"))==16
    print("PASS M38 editorial correspondence: source labels, precise frontier, representative grouping, 32 binary cells, fresh-hire diagnostics, scope.")
if __name__=="__main__":
    if len(sys.argv)>1: check_sources([pathlib.Path(p) for p in sys.argv[1:]])
    else: check()
