# The Market for Kittens VI — Game of Mentors, M02

**PASS_CONDITIONAL_HYBRID_GAME**. Exact continuous best-response brackets at targeted rivals and complete finite-grid pure equilibrium correspondence; no empirical claims. Read RESEARCH-NOTE.md for model, negative findings, scope, literature and next gate. DESIGN.json and FREEZE.sha256 are the pre-execution support; prior milestones are unchanged.

Requirements: Ruby 2.6+ standard library (Rational, JSON, Zlib, Digest), Bash and shasum. Qualified on Ruby 2.6.10. No packages downloaded, no unbounded solvers or Python; allow several hundred MB scratch space. 

- `bash verify.sh`: exact recursive sealed inventory, all compressed/uncompressed hashes, roster freeze.
- `bash run.sh /absolute/path/to/NEW-output-dir /absolute/path/to/market-for-kittens`: exact full replay, including independent arithmetic, pure deviation and continuous-cover checks, six implementation mutants, M01 kernel limit, all paired analytics and byte correspondence. The repository argument may be omitted when run directly from its installed milestone directory. Output must lie outside the payload and predecessor Git repo. Required M01 predecessor must pass its sealed verification and pinned hashes; no Git writes occur.
- `gzip -dc sealed/raw/primitives.tsv.gz | head`: inspect data. Plain summary and descriptive witnesses are in `sealed/analysis/`. See SCHEMA.md.
- Installer is a separate artifact; performs additive admission only. Does not stage, commit, tag, push or publish.
