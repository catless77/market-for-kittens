# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M09 — Endogenous Applicant Competition, Screening and Congestion; v0.9.0, 2026-12-27.**

Exploratory finite anonymous strategic market model. A fixed cohort competes for finite vacancies and a finite employer processing budget. Applicants select withdrawal, basic truthful claims, enhanced truthful claims supported by evidence, or an abstract inaccurate enhanced claim. The employer selects one of four screening regimes. All parameters are constructed; no estimated deception rate, operational deception technique, or real-world recommendation follows.

```sh
make qualify   # baseline, core, independent exhaustive audit, output mutants, byte reproduction
make run       # twelve CSVs in results/
make plot      # optional PNG from the canonical outputs
```

Base R and Make only; no external solver, dependencies, network or simulation noise. Run from the module directory. Allow a few minutes for all gates; 38 MB of uncompressed canonical CSVs are intentional and should be tracked. Complete qualification is for the frozen canonical config.

| Path | Purpose |
|---|---|
| MODEL.md | Finite normal-form game, exact queue, capacity, payoffs, exhaustive pure best-response tests, accounting and scope |
| RESEARCH-NOTE.md | Main conditional findings, comparisons, non-identification and next steps |
| SOURCES.md | Source custody and methodological context |
| baseline/ | M08 model and research note; frozen M08 manifest; independent custody hashes |
| config/ | 12 scenarios: 2 compositions × 3 vacancy caps × 2 processing budgets; 4 regimes; synthetic payoff, screen, retention and effort primitives |
| R/design.R, R/queue.R, R/game.R | Validated inputs, anonymous profile universe, Bellman queue and exhaustive strategic evaluation |
| expected/profiles.csv | 2,240 count vectors (1,120 per composition) |
| expected/scenarios.csv | 12 market scenarios |
| expected/outcomes.csv | 53,760 scenario/profile/regime outcomes and per-category payoffs |
| expected/strategic.csv | 63,840 scope/profile/regime records, unilateral regret and witnesses |
| expected/equilibria.csv | 48 pure-equilibrium records across scopes, including policy ties |
| expected/planner.csv | 48 maximizers including ties across scopes |
| expected/summary.csv | 24 summaries; explicit no-pure result, min-max regret, equilibrium ranges, planner gaps |
| expected/fixed_screen.csv | 96 regime-specific candidate-equilibrium summaries |
| expected/externalities.csv | 96 category-edge externality summaries |
| expected/witnesses.csv | 144 largest welfare-loss examples of profitable deviations (when they exist) |
| expected/equilibrium_deviations.csv | 421 applicant and employer unilateral deviations from pure equilibria |
| expected/paths.csv | 480 controlled profile/regime observations; conditional employer best response |
| verify.R, tests/oracle.R, tests/audit-case.R | Independent forward weighted-prefix / Poisson-binomial queue, resource accounting, separate count/edge enumeration, all table checks |
| tests/test-core.R, tests/test-mutants.R | 1,288 core assertions including labeled-person enumeration; 34 diagnostic-specific corrupted-output tests |
| plot.R, preview/ | Reproducible base R figure |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and delivered content digests |

A pure equilibrium is a pair of applicant count profile and employer regime with no profitable unilateral deviation in the selected policy space (tolerance 1e-9 normalized utility units). Tied employer regimes remain distinct strategies even when they have identical outcomes at that profile. No pure equilibrium does not imply nonexistence of mixed equilibria or market collapse. The planner is a welfare upper benchmark over the same finite choices, not a feasible decentralized mechanism.

Experiment by copying config/ and changing declared primitives within validated domains. The model admits small cohorts (1–10 total, positive counts of each type), nonnegative integer vacancies and budgets sufficient to process every possible intake; strict/light regimes and all six type-action probabilities must be defined. Interpretation and reported counts apply only to the canonical configuration. The optional third positional argument selects a single scenario for a smoke run; do not use partial output for canonical qualification.

```sh
cp -R config config-experiment
Rscript --vanilla run.R results-experiment config-experiment
Rscript --vanilla run.R results-smoke config high_heavy_J2_B26
```

M09 is an independent strategic abstraction, not a composition of the M08 controlled Markov process. Installation destination: paper-II/II-M09/. No prior milestone or Paper I edits.
