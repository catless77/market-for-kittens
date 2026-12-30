# The Market for Kittens VI — Game of Mentors (VI-M01)

Disposition: **PASS_CONDITIONAL_STARTER_GAME**. Non-empirical game-theoretic milestone; see RESEARCH-NOTE.md for the model, analytical boundaries, results, limitations, and next gate. M00's design and predecessor pins are unchanged. Only the preregistered support plus separate pre-execution challenge and isolated-referral banks are evaluated. None of the numerical cell counts are real-market frequencies.

## Reproducibility

Requirements: a 64-bit machine, Nim 2.2.x (qualified on 2.2.4), C compiler, Ruby 2.6+ with standard-library JSON, Digest and Zlib, Bash, shasum. No packages downloaded, network calls, or observed provider data. Allow at least 300 MB of scratch space; full replay takes roughly a minute or more depending on hardware.

- `bash verify.sh`: recursive payload inventory, manifest hashes, decoded-data hashes and roster-freeze consistency.
- `bash run.sh /absolute/path/to/new-output`: independent full replay. Parent must exist; output must be new and outside the payload. Generates exact frozen rosters, compiles checked native Nim engine, compares every raw field to Ruby arbitrary-precision oracle, runs challenges and nine engine mutants, computes and independently audits matched contrasts, and checks all 17 regenerated uncompressed files against their sealed hashes.
- In the repository root, `shasum -a 256 -c paper-VI/VI-M01/PREDECESSOR.sha256` checks the frozen M00 input bytes.
- For direct reading decompress the relevant `sealed/**/*.tsv.gz`, e.g. `gzip -dc sealed/raw/central/matrix.tsv | head`. Plain JSON summary and witnesses are in `sealed/analysis/`. Field semantics: SCHEMA.md.

All scripts run locally. Replay never changes sealed results or any predecessor. Installer is delivered separately and admits this milestone only into the identified repository after checking M00 integrity; it does not stage, commit, push or publish.
