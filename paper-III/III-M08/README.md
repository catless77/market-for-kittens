# The Market for Kittens III — III-M08

Bounded corrective successor to M07 after the second AI-assisted Astra review. The original model engine and prior milestones remain immutable. The corrected exit threshold includes the no-effort first-paid-work fee; a stronger H2 matched-law existence proof, strict audit interface and token-aware PDF checks address remaining findings. No learner-level empirical data. Privacy-minimized derivative, not a guarantee of anonymity or a public release decision.

## Reproduce

Requirements: Python 3.10+ and pypdf, base R, GNU make, pdfLaTeX with packages in paper.tex. Install pypdf in a suitable Python environment; override PDFPYTHON and PDFLATEX if necessary.

    make qualify
    make source-check REPO=/path/to/trusted/market-for-kittens

The second command is optional for the standalone derivative, mandatory when integrating with the original archive. It requires the exact pinned predecessor subject. The release manifest seals all files except SHA256SUMS itself and generated local build/ output; do not treat build/ as a release artifact. Standalone verify.py authenticates internal consistency, not publisher identity; obtain the expected SHA256SUMS digest via trusted distribution. The installer separately pins it and rejects installation collisions. Never use optimized Python to run checks.

Qualification enforces exact identity, evidence lineage, R count/clock input guards and population decision outputs, deterministic generation of result CSVs and TeX fragments, 2,400 exact ties with side checks, native engine correspondence, 800 H2 matched population laws, all ten captions, 37 numeric rows with ordered token boundaries, Table 7 total mass and seven PDF/verification negative controls. Rebuilt PDF bytes are not asserted identical because metadata can differ. The exact sealed paper.pdf is the release candidate. Do not copy build/ into distribution.

Original M01–M07 are retained unchanged, including known legacy defects. M08 output schema does not overwrite historical CSV schemas. Source checks compare the historical generated M07 results except the isolated exit tie entries and two new macros. The public derivative and installation archive both contain the same sealed payload, with fixed ZIP timestamps and no entry owner/group extras. No installation, message or publication is automatic.

## Read next
- paper.pdf: conditional results and identification bounds
- REVIEW-RESPONSE.md: finding-by-finding response and correction note
- PAPER-I-ADDENDUM.md: proposed revision, not overwrite
- PROTOCOL.md: empirical admission and symmetric tests
- SOURCE-OBSERVATION.md: dated dashboard and policy observations
- RESPONSE-INVITATION-RU.md: Russian invitation draft, not sent
- REVIEW-GATE.md: outstanding human and empirical gates
