# The Market for Kittens IV — M04

**Cooperation, relative compensation and competitive externalities**

An exact finite-horizon, two-worker economic model. Constructed primitives, not empirical calibration, individual advice, a legal or factual claim about an employer, or instructions for harming a coworker. The harmful action has no operational interpretation; it is only a nonnegative abstract output-loss externality.

## Reproduce

Python 3 standard library, make, shasum and POSIX tools.

```sh
make source-check REPO=/path/to/market-for-kittens
make qualify
```

Qualification runs the manifest and semantic mutant checks, then reconstructs the six CSVs in a fresh temporary directory. The complete 198-row exact disabled-interaction gate runs before the comparison sweep. Neither the predecessor nor the payload is modified. `make verify` and `make mutants` run their respective checks independently. The larger rational replay and pair experiment may take several minutes; no network access is needed.

## Experiment

- `inputs/m03-reference/`: byte-identical frozen IV-M03 model and full inputs plus sealed dynamic outcome CSV. The source checks attest II-M27, II-M38, IV-M01, IV-M02 and IV-M03.
- `inputs/interaction-worlds.json`: three constructed parameter worlds and two fixed-pool bonus allocation schedules.
- `m04-results/IV-M03-null-reduction.csv`: exact 198-row x 72-metric disabled-extension reduction receipt.
- `m04-results/dynamic-pair-outcomes.csv`: 384 oriented conditional profiles, including two complete individual ledgers (A/B) and pair-level metrics.
- `m04-results/matched-deviations.csv`: 384 matched A-role policy contrasts against neutral and (for harm) productive improvement; same counterpart and institutional context.
- `m04-results/reward-scheme-contrasts.csv`: 192 relative-minus-equal comparisons holding the two fixed policies constant. The same pool is allocated differently, not increased.
- `m04-results/slot-audits.csv`: 96 conditional same-skill simultaneous-slot audits, before verification.
- `m04-results/bundle-capacity-contrasts.csv`: 24 cross-mechanism comparisons of interaction rules with inherited legitimate bundle choices.

All expectations and contrasts are calculated as exact fractions before twelve-decimal rendering. The first 72 individual metrics preserve M03 ledger conventions over the realized coupled career histories. For example, `A_U`, `A_firm`, `A_output`, `A_wages`, `A_joint4` are inherited base-flow quantities, not corrected for external interaction contributions. Use `A_actual_U`, `A_actual_firm`, `A_actual_output`, `A_actual_wages`, `A_actual_joint4` (and B equivalents) for economic comparisons. Inherited `A_E` etc. are actual coupled career endpoints. Extra effort/time is debited from `worker_slack` to `unused_worker_slack`; inherited time fields remain the pre-interaction allocation. `pair_joint_modeled` is the sum of both adjusted worker utilities, aggregate primary firm payoff and their secondary-firm and provider payoffs. It is not complete social welfare.

For economic interpretation and the exact scope of reduction and pair dynamics, see `RESEARCH-NOTE.md`.
