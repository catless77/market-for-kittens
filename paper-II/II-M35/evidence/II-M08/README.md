# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M08 — Information, Exploration, and Adaptive Stopping; v0.8.0, 2026-12-27.**

Exploratory finite-horizon control model. All economic quantities and signal/exit parameters are inherited or constructed; no empirical calibration and no recommendation to misrepresent credentials. M08 asks whether credible information, a costly delayed experiment, or the option to leave the target occupation's search path can improve robust outcomes.

```sh
make qualify   # baseline hashes, analytical/core controls, independent history-tree verification, targeted output mutations, byte reproduction
make run       # ten CSV tables in results/
make plot      # optional PNG from the canonical outputs
```

Base R and Make only; no external solver, package installation, network access or simulation noise. Allow several minutes for full qualification; 4.16 million history-tree nodes are independently enumerated. Run from the module directory. Expected outputs are intentionally tracked.

| Path | Purpose |
|---|---|
| MODEL.md | Persistent worlds, diagnostic channel, optional delayed probe, stopping, information hierarchy, robust optimization and numerical certificates |
| RESEARCH-NOTE.md | Main results and bounded interpretation; proposed continuation |
| SOURCES.md | Source custody and methodological references |
| baseline/ | Eleven frozen M07 source/input/output snapshots and manifest |
| config/ | 17 case cells, constructed signal design, known outside-option design |
| R/design.R | Frozen event reader and exact signal channel, inherited small-row LP |
| R/graph.R | Four graph families, arbitrary initial signal handling, DP pricing and world-conditional policy replay |
| R/solve.R | Robust phase-I/phase-II column generation, runway and comparator outputs |
| expected/signals.csv | Four signal labels and exact likelihood encodings |
| expected/graphs.csv | 68 reachable graphs (17 cases × four graph families; fee-only probe variant shares graph) |
| expected/columns.csv | 3,525 generated deterministic policy metric vectors |
| expected/rules.csv | 175,548 reachable decision rules; outer cash is initial runway, node_cash is current cash |
| expected/solutions.csv | 6,800 optimization problems; 24 conditional-world metrics and robust extrema when feasible |
| expected/certificates.csv | 10,586 phase certificates |
| expected/support.csv | 15,173 phase-specific mixture-support rows |
| expected/dual.csv | 77,380 dual multiplier rows |
| expected/runway.csv | 800 first-feasible-tested-runway summaries (explicit tested grid and exhaustive flag) |
| expected/comparison.csv | 11,560 pairwise policy/information comparisons; infeasibility rescue separate from feasible value gain |
| verify.R, tests/oracle.R | Separate explicit **unmerged history tree**, direct conditional-world replay and likelihood-weighted global pricing, all result/certificate coverage, information hierarchy and M07 correspondence |
| tests/test-core.R, tests/test-mutants.R | 284 core and analytical checks, 33 diagnostic-specific output mutations |
| plot.R, preview/ | Reproducible base R figure |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and delivered content digests |

Five information modes: no new signal; one optional delayed diagnostic with a utility fee; the same with no additional fee; free initial signal; perfect initial world information. The two diagnostic modes consume a whole period and one cash token, exactly matching an idle wait physically. Fee `.03` is modeled utility disutility, not an extra cash payment. Recovery is retained from M07 and available throughout. Stop off/on is a separate policy-set comparison; the hypothetical outside option is not a hire into the target occupation.

The matched U0 context exhaustively tests 0..12 integer initial cash. The stress U1 context tests only 4,6,8,12. Its first feasible entry is **first tested** only, not a proven minimum over missing values. If no tested cash qualifies, the result says nothing about untested levels.

Global results apply to the model's attainable randomized, perfect-recall policy space and the four inherited prior hulls, to numerical tolerance. The signal channel and outside option are hypotheses, and the structural bundles remain the finite M07 choices; no prior credibility is asserted.

To experiment, copy config/ to another directory; edit within documented domains. The known cases must belong to frozen M07 contexts, and cash must be within its design support. The independent verify target expects canonical config/. Optional third argument is a single context:cash smoke case; it produces partial results and must not be used for canonical qualification.

```sh
cp -R config config-experiment
Rscript --vanilla run.R results-experiment config-experiment
Rscript --vanilla run.R results-smoke config matched:8
```

Installation destination: paper-II/II-M08/. Prior milestones and Paper I are unchanged.
