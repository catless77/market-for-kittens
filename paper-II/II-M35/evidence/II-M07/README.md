# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M07 — Structural Robustness and the Value of Liquidity Recovery; v0.7.0, 2026-12-27.**

Exploratory finite-horizon control model. All economic quantities are inherited or constructed; no empirical calibration and no recommendation to misrepresent credentials. This milestone asks how sensitive robust career-entry decisions are to coherent alternative transition models, known search expenses and a one-time assistance option.

```sh
make qualify   # baseline hashes, core checks, independent history-tree verification, output mutations, byte reproduction
make run       # nine CSV tables in results/
make plot      # optional PNG from the canonical outputs
```

Base R (>=4.1) and Make only; no external solver, package installation, network access or simulation noise. Allow a few minutes for a complete qualification on slower machines. Run with the module as the working directory. Expected outputs are intentionally tracked. The canonical horizon is four periods and cash runs from zero through twelve tokens inclusive.

| Path | Purpose |
|---|---|
| MODEL.md | Four persistent worlds, event transformations, accounting, prior hulls, constrained control and numerical certificates |
| RESEARCH-NOTE.md | Main results, runway frontiers, recovery and inaccuracies; proposed next milestone |
| SOURCES.md | Exact source custody and methodological references |
| baseline/ | Eight immutable M06 input/source snapshots and manifest |
| config/ | Three observable contexts, two structural bundles, recovery design, eleven prior vertices in four hulls, five mandates |
| R/design.R | Baseline custody input, coherent event transformation; exact inherited M06 small-row LP solver |
| R/graph.R | Reachable four-world posterior graph, masked pricing DP, fixed-world policy evaluation |
| R/solve.R | Robust phase-I/phase-II column generation, extraction and exhaustive runway aggregation |
| expected/events.csv | 732 transformed event rows across three contexts, with exact hexadecimal probabilities for rule-key correspondence |
| expected/graphs.csv | 39 reachable all-action/recovery graph counts |
| expected/columns.csv | 1,111 generated deterministic policy metric vectors |
| expected/rules.csv | 30,186 reachable decision rules; outer cash is initial runway, node_cash is current cash |
| expected/solutions.csv | 3,120 optimization problems; statuses, six robust outcomes and sixteen fixed-world metrics when feasible |
| expected/certificates.csv | 4,636 phase certificates |
| expected/support.csv | 5,972 phase-specific mixture-support rows |
| expected/dual.csv | 33,652 dual multiplier rows |
| expected/runway.csv | 240 exhaustive minimum-tested-runway summaries |
| verify.R, tests/oracle.R | Separate explicit **unmerged history tree**, direct conditional-world replay and likelihood-weighted global pricing, all result/certificate coverage, M06 comparison |
| tests/test-core.R, tests/test-mutants.R | 1,228 core/accounting/analytical checks and 30 local diagnostic-specific output mutations |
| plot.R, preview/ | Reproducible base R figure |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and delivered content digests |

M07 deliberately distinguishes ever entering liquidity distress (D), which is the constrained risk measure, from terminal distress (X). A recovery action cannot erase past distress. Recovery is an independently modeled one-time external assistance opportunity; it has a utility cost, consumes a period, and may fail. It does not imply actual access to credit, benefits or transfers.

The first feasible runway is the minimum over every *tested integer* cash value, not an extrapolation or a guarantee about untested levels. An absent value means all 0–12 grid cells are infeasible for the canonical case, not infeasibility for arbitrary cash, skill or horizon.

The global results apply to the model's attainable randomized, perfect-recall policy space and fixed prior hulls, up to numerical tolerances. The finite bundle design is not a continuous uncertainty set over every transition parameter; no prior credibility is asserted.

To experiment, copy config/ to another directory; edit within documented domains. The model reader caps H at four and the cash grid at 20; graph/tree size grows rapidly. Keep the two bundle names/order and four world columns; the supplied independent verify target is canonical.

```sh
cp -R config config-experiment
Rscript --vanilla run.R results-experiment config-experiment
```

Installation destination: paper-II/II-M07/. Prior milestones and Paper I are unchanged.
