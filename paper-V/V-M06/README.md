# V-M06 — replay and custody

This milestone adds an independent offer-versus-no-offer aggregate decision benchmark and sharp partial-identification analysis. No private respondent data. M05 is unchanged. Read RESEARCH-NOTE.md, CALIBRATION-CONTRACT.md and PARAMETER-ADMISSION.md first.

Source aggregate CSV files evidence.csv/context-evidence.csv contain transcribed published numbers, not raw records. Python 3 standard library computes rational results; CSV serialization displays up to 12 significant digits. R base independently enumerates LP vertices with numerical tolerance 1e-8. All computations conditional on assumed transport-free input pairs, not sampling confidence regions. Source reports are linked, not redistributed.

Replay in this directory (no output overwrite needed):
    
    tmp="$(mktemp -d)"
    python3 -m unittest -v test_bounds.py
    python3 run.py "$tmp"
    Rscript verify.R "$tmp"
    for f in cases.csv policy-grid.csv signal-witnesses.csv response-witnesses.csv reference.csv grid-summary.csv; do cmp "$f" "$tmp/$f"; done
    Rscript make_figure.R "$tmp"

The optional source-mutation audit writes mutation-audit.json adjacent to the source; to avoid changing the immutable milestone, run it on a temporary copy:

    cp bounds.py test_bounds.py evidence.csv mutation_audit.py "$tmp/"
    (cd "$tmp" && python3 mutation_audit.py)

Figure generation depends on the local R graphics/font environment. Numerical CSV replay is deterministic; PNG byte equality is not asserted. Check delivered immutable bytes with shasum -a 256 -c SHA256SUMS before replay. Do not stage cache or temporary output directories.

Disposition: aggregate evidence/partial-ID closed, empirical individual and dynamic calibration not admitted. No participant-level causal gains, IQ or WM thresholds. H1–H4 admission blocks remain. See proposed M07 data contract.
