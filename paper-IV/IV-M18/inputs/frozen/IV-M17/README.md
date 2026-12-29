# IV-M17 — Welfare-constrained institutional choice

Read RESEARCH-NOTE.md for the model, results, limitations and manuscript handoff.

Run `make -j3 qualify` with Python 3, Bash, make, shasum and normal temporary scratch access. This validates the sealed manifest, 34 exact fixtures, 22 compiled semantic mutants, three independent raw-ledger audits, fourteen semantic evidence tamper probes and byte-identical regeneration of all nine CSVs.

- `policy.csv`: 1,260 decisions across 90 contexts, two guaranteed worker floors and seven verification costs.
- `attempts.csv` / `covers.csv`: direct tier decisions and the full continuous necessary-set certificate leaves.
- `ungated.csv` / `ungated-attempts.csv` / `ungated-covers.csv`: unrestricted low-welfare-rival counterfactual, tier challenges and continuous covers.
- `cost-brackets.csv`: continuous adoption lower and nonadoption upper endpoints.
- `legacy-anchor.csv`: selected no-sharing anchor welfare comparator.
- `previous-rivals.csv`: IV-M16 known-rival welfare-gate diagnostics.

`make source-check REPO=/path/to/market-for-kittens` verifies exact predecessor pins and the embedded IV-M16 copy, not merely a Git revision. The installer performs this check and the full qualification before installation. No pre-existing file is overwritten and no Git staging, commit or push is performed.
