# The Market for Kittens IV — M03

**Multiple commitments, delegated work and the economics of contractual departure**

A synthetic finite-horizon research module, not an empirical estimate, an equilibrium model, a legal classification, or advice on worker/employer conduct.

## Reproduce

Python 3 (standard library only), make, shasum and POSIX tools.

```sh
make source-check REPO=/path/to/market-for-kittens
make qualify
```

Qualification first checks the sealed inventory, runs compiled semantic mutants, then reconstructs all output CSVs in a temporary directory, including the full exact reduction before the new comparison sweep. It does not write into the payload. `make verify` runs the full exact assertions independently, `make mutants` tests the counterfactual defects. The `verification/` receipts document the authoring run and the independent installed predecessor qualification.

## Inputs and outputs

- `inputs/m02-reference/`: byte-identical frozen IV-M02 model, complete inputs and dynamic outcomes CSV. Source pins bind them to the installed chain II-M27, II-M38, IV-M01 and IV-M02.
- `inputs/bundle-worlds.json`: three constructed economic worlds, rational parameters in normalized units; no frequencies or empirical calibration.
- `inputs/bundles.json`: explicit primary and secondary commitments, supplied time, contract permissions and disclosure conditions.
- `m03-results/IV-M02-null-reduction.csv`: exact reduction receipt for every inherited dynamic row.
- `m03-results/dynamic-bundle-outcomes.csv`: all 198 conditional fixed-policy rows; the 27 predecessor metrics plus new resource, obligation, event and counterparty metrics.
- `m03-results/single-comparisons.csv`: 180 contrasts against the single-job comparator.
- `m03-results/matched-bundle-comparisons.csv`: 108 matched contrasts (including equal physical allocation under different contractual facts).
- `m03-results/slot-audit.csv`: 33 per-work-slot conditional audits; four mutually exclusive event masses. The dynamic CSVs include the expectation over hiring and nonemployment histories.

Comparisons are computed as exact fractions before output formatting to twelve decimal places. Utility, output and payoff-like flows use the inherited discount factor. Resource quantities and event counts are undiscounted. Terminal state indicators are probabilities, career measures retain their IV-M02 definitions. `joint4` sums discounted worker utility (including terminal utility), primary and secondary firm payoff, and provider net payoff. It is not complete social welfare. `joint` remains the inherited partial worker/primary-firm sum. `total_output` is modeled realized primary plus secondary output, not compensation.

Read `RESEARCH-NOTE.md` before interpreting contrasts or using the results in a paper.
