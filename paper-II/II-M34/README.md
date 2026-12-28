# The Market for Kittens II — II-M34

**Manuscript synthesis and methodological review candidate (v0.34.0-review)**  
Date: 2026-12-28 · Project attribution: Kedi Nekovič (author declarations pending)

This milestone freezes the model-development programme through II-M33 and presents
its main research question, assumptions, proofs, numerical results, limitations and
empirical research agenda in one manuscript. No new economic model, estimated
parameters, respondent-level data, private transcripts or full-world solve is added.

## Read and review

- paper.pdf — the complete manuscript.
- paper.tex — editable LaTeX source.
- REVIEWER-GUIDE.md — claim-to-evidence map, reproducibility boundaries, review questions.
- SOURCES.md — literature and experimental provenance.
- RESEARCH-NOTE.md — milestone disposition and recommended stopping rule.
- VERIFICATION-RESULTS.txt and verification/ — executed checks and logs.

## Reproduce the report

Run from this directory. Requires base R, Python 3, Ghostscript, make, and (for
rebuilding the PDF) a working pdfLaTeX installation with standard packages.

    make qualify
    make pdf

The first command checks the exact selected evidence inventory (220 files plus
33 original manifests), regenerates and byte-compares the 11 TeX results tables
and 2 vector figures, exercises 9 report-layer semantic mutation checks, and
extracts the sealed PDF to check the table/figure numbering and key scope text.
R PDF output disables timestamps; vector figure serialization can depend on R
version, PDF device and platform, so a byte difference on another environment
requires inspection, rather than automatically meaning a different result.
The second command compiles paper.tex twice to build/paper.pdf (not to the sealed
paper.pdf). A regenerated PDF need not be byte-identical owing to tool versions
and timestamps. Use PDFLATEX=/path/to/pdflatex if the default is unsuitable.

The directory evidence/ intentionally contains selected exact source CSVs and
the model/provenance notes, not complete executable copies of 33 milestones.
Full replay of a prior solve requires the original repository and its
milestone-specific prerequisites and command documented in that milestone's
README and Makefile. All 33 original manifests are included; not every entry
in them is included in this selection. The selected-input manifest and
verification/repository-head.txt bind this synthesis to the original evidence.
collect.py documents the read-only selection procedure; it is not needed to
reproduce the already frozen packet.

Do not run collect.py to update a sealed packet in place. Do not silently
regenerate or modify the predecessor files. If reviewing a changed source,
create a successor candidate and record the changed evidence identity.
Keep any locally generated build/ directory out of commits.

## Installation

The ZIP's install-II-M34.sh is an explicit operator-run, additive installer.
It verifies the complete payload, refuses ignored paths and conflicting
destinations, and makes no Git index, commit, branch or remote changes.
The project repository remains the authority for all previous milestones.

This is a research draft, not peer-reviewed, not a labour-market forecast,
and not guidance to misrepresent credentials. Authorship, interests, affiliation
and funding declarations and any external submission require author confirmation.
