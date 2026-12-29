# IV-M19 — bounded major-referee response

The Market for Kittens IV, v0.19.0-revision, dated 2026-12-30. Read `paper.pdf`, `REFEREE-RESPONSE.md`, and `RESEARCH-NOTE.md` first. The revised manuscript is a conditional methodological working paper; independent re-review and author declarations are pending.

## Run

Requires Python 3.11+ (standard library), GNU/BSD make, Bash, shasum and TeX Live (pdflatex, lmodern, pgfplots and standard LaTeX packages); the full predecessor chain retains its documented prerequisites. Use:

    make -j3 qualify
    make source-check REPO=/path/to/market-for-kittens

The first command verifies the inventory, replays new exact geometric certificates using a different implementation from their generator, verifies the claim register, tests 18 semantic corruptions, regenerates the new result CSVs and macros in scratch space, builds the PDF, and runs unchanged M18 qualification. The second verifies 20 original manifest pins, all original repository predecessor manifests, and compares embedded M18 byte-for-byte against the installed M18 directory. No source tree writes occur during qualification. PDF byte identity is checked, with exact extracted-text fallback for different TeX versions.

## Archive

- `inputs/m18-reference/`: complete immutable M18 root and its recursive predecessor archive.
- `inputs/additional/`: two original input configurations outside the M18 selected evidence, checked against their original manifest hashes.
- `inputs/referee-report.pdf`: the provided full M18 review; the separate referee ZIP/checker could not be accessed, so this is a fresh author-side reconstruction.
- `geometry19.py`: new exact simultaneous benchmark challenges, and financial-participation-relaxed welfare exclusion covers.
- `analysis19.py`: fixed-contract survival, career factorial, transfer and exclusion decomposition.
- `audit19.py`: independent primary-model geometry and full coverage replay.
- `configure_claims19.py`, `derive19.py`, `audit_register19.py`, `test19.py`: claim correspondence and semantic checks.
- `revise_paper19.py`: deterministic manuscript revision from the sealed M18 source.
- `m19-results/`: 14 CSV evidence files (raw exact rational values or original exported decimal precision).
- `claims.json`, `generated/`: 20 claim families, 322 scalar metrics including 194 unchanged values from M18.
- `SOURCE-PINS.sha256`, `SHA256SUMS`: custody and complete inventory.

The new coverage partitions are independently constructed and need not coincide with the referee's partition. The original upper bounds and predecessor gates remain in force; we do not claim new empirical identification or complete independent reoptimization of all earlier stages.
