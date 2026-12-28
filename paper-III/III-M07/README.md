# The Market for Kittens III — III-M07

Versioned major revision following AI-assisted Astra review of III-M06. The previous milestones remain immutable. This directory is a privacy-minimized derivative, not a guarantee of anonymity or a public release decision. It contains selected exact predecessor synthetic data, new independent H5 results and corrected R interfaces, manuscript, prospective audit clarifications, review response and unsent invitation. No learner-level empirical data.

## Reproduce

Requirements: Python 3.10+ and pypdf, base R, GNU make, pdfLaTeX with the packages listed in paper.tex. Install pypdf in a suitable Python environment; override PDFPYTHON and PDFLATEX if necessary.

    make qualify
    make source-check REPO=/path/to/trusted/market-for-kittens

The second command is optional for the standalone derivative, mandatory when integrating with the original research archive. It requires the exact pinned predecessor subject. The release manifest seals all files except SHA256SUMS itself and generated local build/ output; do not treat build/ as a release artifact. Standalone verify.py authenticates internal consistency, not publisher identity; obtain the expected SHA256SUMS digest from a trusted distribution. The installer separately pins it and rejects installation collisions. Never use optimized Python to run checks.

Qualification enforces byte identity of the complete sealed payload, exact evidence lineage, integer/double count regressions, deterministic regeneration of all result CSVs and TeX fragments, actual extraction of all ten captions and ordered numeric table rows, two-pass rebuild content equivalence and six adversarial negative controls. Rebuilt PDF bytes are not asserted identical because metadata can differ. The exact sealed paper.pdf is the release candidate. Do not copy build/ into distribution.

Original M06 PDF and its previous manifests are retained unchanged in the historical archive, including legacy defects. M07's source pins support same-subject checks but do not redistribute historical raw source registers or identifying post/profile URLs. The public derivative and installation archive both contain the same sealed payload. No installation or publication is automatic.

## Read next
- paper.pdf: conditional results and identification bounds
- REVIEW-RESPONSE.md: finding-by-finding response
- PAPER-I-ADDENDUM.md: proposed revision, not overwrite
- PROTOCOL.md: empirical admission and symmetric tests
- SOURCE-OBSERVATION.md: dated dashboard and policy observations
- RESPONSE-INVITATION-RU.md: Russian invitation draft, not sent
- REVIEW-GATE.md: outstanding human and empirical gates
