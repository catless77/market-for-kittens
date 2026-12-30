# The Market for Kittens VI — Game of Mentors, M04

**PASS_CONDITIONAL_DELEGATION_AND_CONTRACT_GAME** (subject to qualification log). Synthetic two-provider four-cohort commitment game; exact Rational arithmetic, 14 actions, 224 physical scenarios and 4,800 economic scenarios. No empirical frequency estimate; no mixed-equilibrium, adaptive-policy, price-setting, auction or financial feasibility equilibrium claim.

- See RESEARCH-NOTE.md for the findings and scope, DESIGN.json for the frozen prospective specification, SCHEMA.md for exact tables and summary semantics.
- Ruby 2.6+ standard library, Bash, shasum, gzip. No downloads or Python. Allow 400 MB scratch and several minutes.
- `bash verify.sh` checks the recursive inventory, sealed and decoded hashes and prospective design freeze.
- `bash run.sh /absolute/path/to/NEW-output-dir /absolute/path/to/market-for-kittens` reproduces the sealed data, independently verifies all physical/economic rows and all strict unilateral deviations, tests the prior limit and certificates and rejects ten planted data mutants. Output must lie outside the repository and this payload. Repository argument defaults to installed milestone's repository root.
- `gzip -dc sealed/ledger.tsv.gz | head`: inspect the own-indexed cohort ledger. `sealed/summary.json` contains exact aggregate counts and seven deterministic illustrative witnesses. Opponent data are obtained by transposing own/rival, not by treating a player's ledger as aggregate market data.
- Archive installer is separate and additive only; no staging, commit, tag, push, or publication.
