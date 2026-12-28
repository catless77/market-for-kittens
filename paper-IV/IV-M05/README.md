# The Market for Kittens IV — M05

**Costly imperfect monitoring, contribution attribution and bounded employer choice**

Exact finite-model research: seven announced institutional schedules, observable lagged employer response, imperfect screening and pre-discipline review, wrongful findings and participation-constrained contract selection. All economic values are constructed, not calibrated. Abstract harmful action has no operational meaning; this package is not practical advice, a legal conclusion, or a full labour-market equilibrium.

## Reproduce

Python 3.10+ standard library, make, shasum and POSIX tools. No network.

```sh
make source-check REPO=/path/to/market-for-kittens
make qualify
```

Qualification first checks the sealed inventory and semantic mutants, then reconstructs all output CSVs in a fresh temporary directory. The complete exact M04 reduction precedes the new experiments. It can take several minutes. Neither the payload nor any predecessor is modified. `make verify` and `make mutants` run independent gates.

## Files and outcome semantics

- `inputs/m04-reference/`: byte-identical frozen IV-M04 model, full nested inputs and outcome CSV.
- `inputs/institutions.json`: fixed bonus-pool allocation, monitoring and review parameters, seven declared contract schedules.
- `model.py`: joint career dynamics, observed raw signals, adjudication, false-versus-true record separation and cost ledger.
- `decision.py`: complete weak pure fixed-rule response correspondence, robust participation screen and set-valued employer selection; no choice of favourable equilibrium or invented mixed response.
- `m05-results/IV-M04-null-reduction.csv`: all 384 oriented M04 rows × 210 inherited metrics.
- `m05-results/fixed-profile-outcomes.csv`: all oriented fixed-rule profiles across institution contexts.
- `m05-results/pure-response-envelopes.csv`: each contract's complete pure response set, worst/best modeled payoffs, adverse record exposure and explicit unresolved cases.
- `m05-results/employer-admission.csv`: per-contract participation and optional harm-free constraint verdicts under each employer screen.
- `m05-results/employer-selection.csv`: set-valued maximum of admitted lower-envelope employer payoffs; blank when no contract is admitted.
- `m05-results/fixed-contract-contrasts.csv`: matched profile contrasts, holding worker rules fixed.
- `m05-results/signal-audits.csv`: exact conditional one-slot signal, review and resource accounts.

The inherited M04 individual and pair metrics remain the base/interaction ledger along the realised M05 histories. Use `A_net_U`, `A_net_firm`, `A_net_joint` and B equivalents, and `pair_net_primary_firm`, `pair_net_worker`, `pair_net_joint` for fully adjusted economic comparisons. `actual_U`/ `actual_firm` exclude new institutional costs; `net_*` subtract those costs precisely once. `detected` and `public_record` continue to refer to actual verified events, not false upheld findings. `ever_false_upheld`, `ever_false_shared`, `active_false_record` and `any_adverse` separately report mistaken discipline and observed adverse histories. Pair expected false victims is the sum of the two individual ever-false probabilities, not the probability of at least one. Counts are undiscounted; utility/resource costs discounted; decimal output is rendered from exact fractions.

See `RESEARCH-NOTE.md` before using the results.
