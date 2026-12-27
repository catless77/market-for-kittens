# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M05 — persistent market uncertainty, Bayesian search, cash runway and risk-aware career decisions; v0.5.0, 2026-12-27.**

Exploratory computational model. All priors, transition inputs, cash tokens, losses, rewards and thresholds are constructed; no estimate of real labour-market conditions or recommendation to misrepresent credentials follows.

```sh
make qualify   # M04 hashes, boundary tests, full independent layered reference, mutations, reproduction
make run       # nine CSV tables in results/
make plot      # optional PNG from the canonical tables
```

Base R and Make only. No packages, network, randomness or external testbed. The exact rounded M04 kernel/terminal/config snapshots are frozen in baseline/; original M01–M04 modules remain unchanged. The full qualification performs two independent exhaustive reachable-graph computations (reference and fresh production); allow a few minutes on slower machines.

| Path | Purpose |
|---|---|
| MODEL.md | Persistent-world POMDP, observation/reward timing, cash ledger, Bayes recursion, objectives, caveats |
| RESEARCH-NOTE.md | Matched runway cases, posterior updates, learning benchmarks, risk trade-offs, proposed II-M06 |
| SOURCES.md | Input custody and methodological sources |
| config/ | Two world pairs, four/six-period horizons, runway/prior/weight grids, hypothetical cash and mandate thresholds |
| R/core.R | Bayes support, exact-double cache key and three-objective dominance |
| R/model.R | M04 event bridge, liquidity state, recursive memoized multi-objective solver, fixed-world policy evaluation, restricted menu |
| expected/bridge.csv | 400 M04 world-time-state-action reconstructions |
| expected/events.csv | 610 joint observable event rows for the two pairs |
| expected/posterior.csv | 610 one-observation posterior examples at prior .5 |
| expected/evaluation.csv | 4,608 root policy evaluations, actual mixture and conditional fixed-world outcomes |
| expected/information.csv | 1,404 mixed-prior adaptive/frozen/perfect-information score comparisons |
| expected/action_sets.csv | 702 mixed-prior unrestricted/truthful comparisons |
| expected/frontier.csv | 5,594 nondominated policy-alias rows in 180 deterministic candidate menus |
| expected/mandates.csv | 720 explicit employment-floor/distress-ceiling menu choices |
| expected/graph.csv | 24 reachable-graph computation receipts |
| tests/oracle.R | Separate explicit layered graph and bottom-up matrix Bellman evaluation, canonical input and output checks |
| tests/test-core.R | Two-period persistent probe game, action-set counterexample, exact Bayes/cash boundaries and canonical consistency |
| tests/test-mutants.R | 30 diagnostic-specific output mutations; not production source mutation coverage |
| plot.R, preview/ | Reproducible base R figure and inspected PNG |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and delivered file digests |

M05 solves finite-horizon Bayesian expected scalarized objectives for a specified initial prior by exact reachable-belief recursion in floating arithmetic, not a discretized belief grid. The market state persists for the complete trajectory. The fixed-belief planning baseline treats the market as resampled for planning but is correctly evaluated in a persistent actual world; it is not the optimal policy under a no-learning restriction. Perfect information is an upper benchmark under the same liquidity and feasible-action set.

The nondominated set is computed among the evaluated deterministic scalarized policies and fixed benchmarks, not the complete attainable Pareto set. Mandate selection maximizes utility among that **restricted** menu subject to user-specified modeled terminal-employment and distress constraints. NO_MENU_POLICY means no policy in the menu meets the constraints, not that the full stochastic constrained control problem is infeasible.

For exploratory runs, copy config/ to another directory; edit within documented domains (the canonical independent reference intentionally rejects changed canonical inputs):
```sh
cp -R config config-experiment
Rscript --vanilla run.R results-experiment config-experiment
```
Horizon is limited to 8 periods by the scenario reader to control exact-graph growth; the two canonical pairs use at most six and four. The user can choose different frozen M04 pairs only if rewards/costs for the same observable branch agree (the pair bridge rejects silent observation via different prices/rewards). Cash tokens are integer artificial resources, not monetarily calibrated. Work wage tokens must cover the modeled living charge. Point priors supply same-world oracle bounds; unsupported conditional outcomes are NA, not zero. Mixed-prior policies are evaluated in each world with fixed decision rules and no clairvoyant switching.

Installation destination: paper-II/II-M05/. No original repository files, Git index, branch or remote modified by this session.
