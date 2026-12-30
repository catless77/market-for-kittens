# The Market for Kittens VI — Game of Mentors, M03

**PASS_CONDITIONAL_DYNAMIC_REFERRAL_GAME**. Exact finite-horizon, five-action commitment game and separate cost-only exploratory sensitivity. No empirical claims, no exact continuum or adaptive-policy equilibrium claim. Read RESEARCH-NOTE.md for design, catch-up examples, negative findings, qualification and limitations. DESIGN.json and FREEZE.sha256 pin the prospective design; EXPLORATORY.json and its separate freeze transparently record the post-main cost intervention. Prior milestones unchanged.

Requirements: Ruby 2.6+ standard library (Rational, JSON, Digest, Zlib), Bash, shasum. Qualified on Ruby 2.6.10. No packages downloaded, no Python. Allow at least 500 MB scratch space and several minutes depending on machine.

- `bash verify.sh`: exact recursive sealed inventory, compressed and decoded hashes and both freeze checks.
- `bash run.sh /absolute/path/to/NEW-output-dir /absolute/path/to/market-for-kittens`: exact full replay, independent state/channel/deviation checker, eleven challenges, nine mutants, M01 and M02 limits, separately audited cost0 sensitivity and aggregate checks. The repository argument may be omitted when run from the installed milestone. Output must lie outside payload and predecessor repository. No Git writes.
- `gzip -dc sealed/raw/catchup.tsv.gz | head`: inspect canonical and reverse orientation catch-up records. Plain summary and four exact trajectory witnesses are in `sealed/analysis/`. SCHEMA.md defines fields.
- Installer is a separate artifact and performs additive admission only. Does not stage, commit, tag, push or publish.
