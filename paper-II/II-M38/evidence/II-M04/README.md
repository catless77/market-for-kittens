# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M04 — finite-horizon career entry, genuine skill development and robust policy choice; v0.4.0, 2026-12-27.**

Exploratory computational model. All market and career-transition inputs are constructed, not estimates. No recommendation to misrepresent credentials or claim about the current labour market follows.

```sh
make qualify   # independent oracle, exhaustive small game, bridge, mutations, reproduction
make run       # ten CSVs in results/
make plot      # optional PNG from the canonical tables
```

Base R and Make only. No packages, network, randomness, or external testbed. II-M04 is standalone, with frozen II-M03 output/input snapshots in baseline/. The original modules remain unchanged.

| Path | Purpose |
|---|---|
| MODEL.md | Timing, information structure, actions, transitions, objectives, Bellman rules and limitations |
| RESEARCH-NOTE.md | Computed results, matched counterfactuals, robustness and next research step |
| SOURCES.md | Input custody and methodological sources |
| config/ | Five hypothetical market paths and career parameters, action costs, four horizons |
| R/core.R | Conditional M03 funnel, state/action definitions, local Bellman step |
| R/model.R | Input validation, M03 bridge, transition kernel, DP and forward policy evaluation |
| expected/bridge.csv | 1,008 M03 cohort-market reconstructions |
| expected/funnel.csv | 2,688 conditional search-action/skill/matched-market funnels |
| expected/kernel.csv | 1,200 market-time-state-action reward/event/transition rows |
| expected/terminal.csv | 10 terminal-value and terminal-employment values |
| expected/policy.csv | 6,000 state-time decisions, objective, value, ties and action margin |
| expected/action_values.csv | 11,400 feasible action comparisons, conditional extrema and worst world(s) |
| expected/evaluation.csv | 1,200 policy x fixed-world x initial-state evaluations across horizons |
| expected/trajectory.csv | 7,500 per-period marginal expectations |
| expected/bounds.csv | 240 policy/initial-state/horizon fixed-world extrema and rectangular bounds |
| expected/menu.csv | 32 restricted candidate-menu criteria, preserving ties |
| tests/oracle.R | Independent hard-coded canonical config, event enumeration, dense-array Bellman and backward/forward evaluation |
| tests/test-core.R | 4,096 exhaustive toy-game policy/adversary combinations, boundaries, baseline bridge and matched tests |
| tests/test-mutants.R | 30 diagnostic-specific output mutations (not production source mutation coverage) |
| plot.R, preview/ | Reproducible base R figure and inspected PNG |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and exact delivered file digests |

The two optimized objectives are normalized discounted utility (wage flows, modeled costs, unemployment flow and stipulated terminal continuation) and probability of employment at the horizon (costs are not optimized in that objective). The latter is not a welfare measure.

Known-world policy knows the selected exogenous world and its future path. Rectangular robust policy can withstand a hypothetical nature choosing any of five full world rows separately at each time/state/action. This permits adverse switches that no fixed scenario needs to realize. Menu comparisons of precomputed policies in fixed worlds are a separate restricted decision exercise, not a global fixed-world minimax-regret solution. No empirical probabilities over worlds are assumed.

For exploratory runs, copy config/ to a new directory and edit the copy:
```sh
cp -R config config-experiment
Rscript --vanilla run.R results-experiment config-experiment
```
The three directly bridged search packages must retain their M03 reach factors; only the additional truthful search-effort multiplier can vary them here. The market path must use combinations present in the frozen M03 snapshot; action/learning/wage/terminal parameters can be explored within the documented domains. The independent canonical verifier intentionally rejects modified canonical configurations. New M03 screening worlds require a separate re-generation of the frozen input snapshot, with provenance.

Installation destination: paper-II/II-M04/. No tracked repository files, Git index, branch or remote modified by this session.
