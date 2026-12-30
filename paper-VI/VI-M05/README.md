# The Market for Kittens VI — Game of Mentors, M05

**PASS_CONDITIONAL_AUCTION_GAME** (subject to qualification log). 772 synthetic mechanism/market settings, 614,416 ordered exact strategy profiles. Six mechanisms including no paid promotion and free rotation. Counterfactual rules only; not a reconstruction of actual 2R rules. No mixed equilibrium, strategic platform optimization, adaptive bids, endogenous tuition, entry/exit or empirical inference.

- RESEARCH-NOTE.md: findings, negative and positive results, scope and literature. DESIGN.json and FREEZE.sha256: prospective mechanism specification and frozen rosters. EXPLORATORY.json and its separate freeze: post-bank descriptive gross-receipt comparison. SCHEMA.md: exact data fields.
- Ruby 2.6+ standard library, Bash, gzip, shasum. No Python, dependencies or network. Allow 500 MB scratch and several minutes.
- `bash verify.sh`: recursive inventory, exact sealed and decoded hashes, design and exploratory freezes.
- `bash run.sh /absolute/path/to/NEW-output-dir /absolute/path/to/market-for-kittens`: independently recompute all cohort flows for every profile, all pure equilibria and data hashes; prior correspondence, 11 source-level semantic mutants, exact accounting and paired comparisons. Output outside payload and predecessor repo; repository argument defaults to installed milestone root.
- `gzip -dc sealed/profiles.tsv.gz | head`: individual exact payoffs/outcomes for both players in each ordered profile. Eq-ledger covers every equilibrium cohort/player; all other trajectories are replayable by the two evaluators. `sealed/summary.json` contains counts and post-result witnesses; complete paired range comparisons in paired.tsv.gz.
- Installer is a separate additive handoff. No staging, commit, tag, or push.
