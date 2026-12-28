# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M01 — static employment funnel, v0.1.0 (2026-12-27).** Exploratory computational research. No empirical calibration, causal claims, or public-release authorization. No input from Paper I private evidence, transcripts, or respondent-level records.

### Execute

Requires base R and (optionally) Make. No packages, network, randomness or external services.

```sh
make qualify       # frozen fixture, exhaustive properties, mutations, fresh reproduction
make run           # generate new CSVs in results/
make plot          # optional PNG from the verified expected scale table
```

Without Make, from this directory:

```sh
Rscript --vanilla run.R results config
Rscript --vanilla verify.R results config
Rscript --vanilla tests/test-core.R
Rscript --vanilla tests/test-mutants.R results
```

The versioned expected/ CSVs are canonical, intentionally NOT under a repository-ignored results/ directory. The independent verifier recognizes the fixed example in config/ and refuses modified inputs pretending to be that example. To try other hypothetical values, copy config/ to a new directory, edit the scenarios, and run Rscript --vanilla run.R results-experiment config-experiment; the canonical verifier will (correctly) reject that changed fixture. The generator requires exactly the three action labels and two world labels, complete payoff keys, an employment-only objective, and common opportunity and comparator constraints for the matched factorial exercise. Config probabilities are integer basis points; utility quantities are integer thousandths of a normalized unit. These bounds are input representation constraints, not real parameter bounds.

### Files

| Path | Purpose |
|---|---|
| MODEL.md | Event definition, utility, frontiers, assumptions, proofs and limitations |
| RESEARCH-NOTE.md | First computed results and milestone handoff |
| SOURCES.md | Methodological context, input provenance, and non-transportability |
| R/model.R | Pure probability and utility functions, tie-aware affine boundary |
| R/scenarios.R | Input validation and deterministic scenario generator |
| config/funnel.csv, config/payoffs.csv | Explicit constructed probability and payoff scenarios |
| run.R, verify.R | Generator and independent reference verifier |
| tests/oracle.R | Separate frozen literals, exact count path enumeration, nested evaluation |
| tests/test-core.R | Exhaustive core property and boundary checks |
| tests/test-mutants.R | Input and output diagnostic-specific mutants |
| expected/funnel.csv | 6 strategy-world rows with four disjoint terminal masses |
| expected/utility.csv | 12 full-scale objective-world-strategy rows and conditional regret |
| expected/decision_summary.csv | Worst/best utilities, max regret and all ties in the two worlds |
| expected/world_weight_frontier.csv | Exact pairwise two-world weight crossings |
| expected/factorial.csv | Four matched screening/retention combinations, F only, common V |
| expected/common_scale.csv | 60 rows over 5 illustrative common opportunity scales |
| expected/scale_frontier.csv | 12 analytic pairwise scale crossings (not grid inference) |
| plot.R | Optional base-R plot; no claims beyond generated expected scenario values |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Qualification receipt and exact delivered file digests |

### Admission boundary

M01 is a price-taking, static, deliberately bounded example. It assumes at most one designated opportunity, no further transitions after the terminal horizon, and not-rejected implies started. It does NOT implement a matching market, endogenous vacancy demand, response to widespread claim inflation, actual probabilities of screening outcomes, legal consequences, dynamics, cost calibration, or general equilibrium. Neither the two invented worlds nor the common-scale multiplier define a defensible uncertainty set for a real labour market. "Best", "maximin", and "minimax_regret" refer only to the constructed objective and enumerated worlds/actions. No practical deceptive application technique is described or endorsed.

All Paper I source and artifacts are unchanged. II-M02 will address finite capacity, crowding and displacement, before later signalling, dynamics and uncertainty analysis. This package is a standalone candidate for paper-II/II-M01/.
