# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M03 — Bayesian beliefs, costly screening and capacity, v0.3.0 (2026-12-27).** Constructed research model, not an estimate of actual behaviour or an operational résumé strategy recommendation.

```sh
make qualify   # independent reference, boundaries, mutations, exact fresh output
make run       # five CSV tables in results/
make plot      # optional PNG from expected outputs
```

Base R and Make only. Standalone: snapshots of the M01 funnel/payoffs and M02 capacity core and expected market/strata are in baseline/. The original modules are unchanged. M03 changes rejection and retention into outcomes of latent-state mixing, screening, and retention; it is not a request to reproduce the M02 scenarios with the new mechanism. Historical bridge tests replay M02 separately using the exact M02 parameters.

| Path | Contents |
|---|---|
| MODEL.md | Formal definitions, optimal conditional decisions, capacity interface, limitations |
| RESEARCH-NOTE.md | Matched hypothetical examples, counterexample, research direction |
| SOURCES.md | Input custody and methodological context |
| config/ | Constructed market composition, competence, signals, screening technology, costs, state payoffs and capacity |
| R/core.R | Posterior, test likelihood, optimal one-shot policy |
| R/scenarios.R | Pool construction, signal-level capacity allocation, candidate/market outcomes |
| expected/beliefs.csv | 168 rows: actual and perceived joint latent-state probabilities |
| expected/screening.csv | 126 rows: conditional decisions, EVSI, weights, realized and perceived values |
| expected/strata.csv | 1,008 rows: outcomes by hypothetical entrant package |
| expected/market.csv | 336 rows: outcomes, conditional errors, cost, utilization |
| expected/allocation.csv | 1,008 rows: signal-specific allocation and outcome masses |
| tests/oracle.R | Independent canonical input and output checks with all 16 contingent rules and numerical bisection |
| tests/test-core.R | Enumeration, domains, tie rules, M02 replay, matched controls and noncanonical counterexample |
| tests/test-mutants.R | Diagnostic-specific output mutations, not production-code mutation coverage |
| plot.R, preview/ | Base R figure and rendering |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and delivered file digests |

Change a copy of config/ for exploratory hypothetical runs:
```sh
cp -R config config-experiment
# Edit the copied files, then
Rscript --vanilla run.R results-experiment config-experiment
```
The canonical verifier deliberately rejects modified canonical inputs. The scenario generator requires each actual and assumed signal to have positive mass across the chosen mixes; the pure posterior function returns undefined probabilities for an empty signal. All denominators (including absent strategy cohorts and undefined conditional error rates) are explicit. The test probabilities describe a hypothetical diagnostic, not measured screening accuracy.

Installation target: paper-II/II-M03/. No files in the original repository have been changed by this session.
