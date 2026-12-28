# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M02 — capacity-constrained matching and displacement, v0.2.0 (2026-12-27).** Exploratory computational model, no real-world calibration or publication authorization. Builds on the verified II-M01 fixture. Exact M01 input files are frozen locally so the executable is standalone; the original M01 and Paper I are unchanged.

```sh
make qualify     # baseline hashes, independent verifier, core/negative tests, fresh reproduction
make run         # six generated CSVs in ignored results/
make plot        # optional PNG from the model and canonical outputs
```

Base R and Make only. No packages, network, randomness, or external testbed. From this directory without Make: Rscript --vanilla run.R results config; Rscript --vanilla verify.R results config; Rscript --vanilla tests/test-core.R; Rscript --vanilla tests/test-mutants.R results. Verify baseline hashes in baseline/ first: shasum -a 256 -c M01-INPUT-SHA256SUMS.

## Scope

M01's hypothetical preliminary probabilities become reachable pool fractions. Group candidate masses and vacancy capacity are assumed. A capped weighted allocation distributes screening opportunities, once per candidate mass, against either reserved screening slots (no refill) or realized starts (refill). This is a deterministic divisible-mass mechanism, **not an exact finite stochastic expectation, employer optimization, observed matching function or equilibrium.** Retention and rejection are stipulated group constants; weights are arbitrary priority parameters, not inferred or techniques that candidates can reliably induce. The three action classes are M01's hypothetical P, V and F; negative comparisons do not endorse inaccurate claims.

| Path | Purpose |
|---|---|
| MODEL.md | Mechanism, constraints, analytical properties, limitations |
| RESEARCH-NOTE.md | First computed outputs, matched counterfactuals and implications |
| SOURCES.md | Input custody and methodological references |
| baseline/ | Byte-identical M01 model, configs and expected funnel/utility fixtures; separate manifest |
| R/core.R | Pure bounded allocation, branch masses, capacity rules and roots |
| R/scenarios.R | Input/control-role validation, matched scenario generation |
| config/ | Cohort, priority/reach/retention interventions and capacity display points |
| run.R, verify.R | Generator and independent bisection-based verifier |
| tests/ | Independent oracle, exhaustive finite parameter grid and semantic mutation cases |
| expected/strata.csv | 792 stratum-market rows |
| expected/market.csv | 264 matched aggregate-market rows |
| expected/decomposition.csv | 220 focal/other/market differences against reference |
| expected/refill_comparison.csv | 132 fixed-input refill vs no-refill comparisons |
| expected/capacity_frontiers.csv | 168 analytic piecewise capacity-segment pairwise rows including slack tails |
| expected/m01_bridge.csv | 12 M01/M02 slack comparisons; opportunity, sustained and net utility |
| plot.R, preview/ | Reproducible base R figure and inspected local rendering |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and exact delivered source/result hashes |

The reference outputs are tracked under expected/, not the repository's ignored results/ directories. Change a copy of the scenario config for alternative *hypothetical* runs: Rscript --vanilla run.R results-experiment config-experiment. The generator constrains matched intervention roles and requires a slack display point for the M01 bridge and positive pool/charge masses for the continuous frontier outputs; the pure core also handles zero domains. The frozen independent verifier purposely rejects altered canonical inputs. This is not a calibrated career-advice tool.

II-M03 should model employer beliefs, verifiable signals, errors and selective screening. The priority parameters and screening probabilities are not strategic responses in M02. No changes were made to the original repository by this session; the package is staged for installation at paper-II/II-M02/.
