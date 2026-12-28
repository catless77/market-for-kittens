# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M06 — Persistent prior ambiguity and globally constrained randomized career policies; v0.6.0, 2026-12-27.**

Exploratory finite-horizon control model. No empirical transition probabilities, real-world prevalence estimates, legal conclusions, or advice to misrepresent credentials. All quantities are inherited or constructed; the optimization establishes implications of these assumptions.

```sh
make qualify   # baseline hashes, 101 core checks, independent verification, 23 output mutations, byte reproduction
make run       # nine CSV tables in results/
make plot      # optional PNG from the canonical outputs
```

Base R and Make only; no external solver, package installation, network access or simulation noise. Allow a few minutes for a complete qualification. Use Rscript with the module as the working directory. Expected outputs are intentionally tracked. The graph size grows substantially with time; canonical design caps H at six.

| Path | Purpose |
|---|---|
| MODEL.md | Finite control, fixed-world uncertainty, reference belief, policy convexification, feasibility and dual certificate derivation |
| RESEARCH-NOTE.md | Main numerical results, interpretation and next research step |
| SOURCES.md | Exact source custody and methodological reference |
| config/ | Eight scenario cells, three prior intervals, five mandates |
| R/core.R | Domain, small-row two-phase simplex, feasibility and utility masters |
| R/graph.R | Reachable graph, pricing DP, independent-of-prior conditional-world policy evaluation |
| R/solve.R | Column generation, restricted M05 comparisons, complete result tables |
| expected/graphs.csv | Eight graph counts, including terminal nodes |
| expected/columns.csv | 146 generated deterministic global policy columns |
| expected/rules.csv | 7,542 reachable decision rules, keyed by case/set/column and observed state |
| expected/menu_columns.csv | 224 distinct frozen M05 candidate metric vectors |
| expected/solutions.csv | 480 optimization problems, including both scopes; status and endpoint outcomes |
| expected/certificates.csv | 782 phase-specific primal/dual certificates and solver diagnostics |
| expected/support.csv | 1,066 support rows: deterministic column identities and policy mixture weights |
| expected/dual.csv | 4,514 constraint multiplier rows and right-hand sides |
| expected/comparison.csv | 240 discrete-menu vs mixed-menu vs global comparisons |
| verify.R, tests/oracle.R | Separate vectorized staged reference, exact coverage, policy forward replay, independent pricing and certificate recomputation |
| tests/test-core.R, tests/test-mutants.R | Analytical toy controls, vertex enumeration, boundary checks, output-certificate mutation rejection |
| plot.R, preview/ | Reproducible base R figure |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and delivered content digests |

A global policy is any randomized history-dependent decision rule in this finite model (with perfect recall and an independent pre-world random seed). It does not get to observe the true world or the actual prior. Constraints are robust across a specified *initial* prior interval; they are not bounds on occupational outcomes in nature. The global primal mixture and independent pricing upper bound certify optimality, or a positive minimum violation, to the documented floating-point tolerance. This does not enumerate every deterministic policy or the continuous Pareto frontier. M05 menu outcomes are inherited frozen vectors, not independently re-estimated here.

To experiment, copy config/ to another directory; restrict cases to supported M05 matched/stress pairs, cash and initial state combinations with corresponding mixed-prior menu evaluations, H=1–6 with baseline support, and prior/mandate endpoints in [0,1]. For noncanonical experiments the inherited M05 menu can be unavailable, in which case the run fails closed rather than silently dropping the comparator. The independent verification is specific to canonical config/.

```sh
cp -R config config-experiment
Rscript --vanilla run.R results-experiment config-experiment
```

Install destination: paper-II/II-M06/. Prior milestones are unchanged.
