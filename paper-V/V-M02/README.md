# The Market for Kittens V — V-M02

**Disposition: OBSERVATION_AUDIT_AND_CONDITIONAL_PROTOCOL_FROZEN; H1/H2/H3 EMPIRICAL INFERENCE NOT ADMITTED.**

The pinned source and exact original positive count are reproduced. Stronger linkage reconnaissance establishes limits of observation, not an exhaustive lifetime job history. Read RESEARCH-NOTE.md and ANALYSIS-CONTRACT.md. Do not fit empirical cognition/outcome models on the assumption unknown equals non-entry. Preserve M00 and M01.

Predecessor M01 manifest SHA-256: c39dd52c484e1b051f7d7d1dd9b1b53ec91934f14be3b3a717aa78ae54cc9bd1.

## Local reproduction only
Run from the installed milestone with the separately downloaded exact NLSCYA archive. Python 3.11+ (stdlib), R 4.5.3 (base). Private directories must not be committed, uploaded, or shared: they contain respondent records, and are not part of this archive.

    export LC_ALL=C LANG=C
    umask 077
    DATA_ROOT="$(mktemp -d "$HOME/Downloads/mfk-v-m02-private.XXXXXX")"
    ARCHIVE="$HOME/Downloads/nlscya_all_1979-2020.zip"
    python3 ../V-M01/extract_selected.py "$ARCHIVE" "$DATA_ROOT/m01"
    python3 extract_extended.py "$ARCHIVE" "$DATA_ROOT/extended"
    python3 audit_observation.py "$DATA_ROOT/extended" "$DATA_ROOT/m01" census2002_codes.tsv "$DATA_ROOT/audit"
    mkdir "$DATA_ROOT/precision"
    Rscript --vanilla family_precision.R "$DATA_ROOT/audit" "$DATA_ROOT/precision"
    python3 test_observation.py

Compare aggregate outputs to the included summaries. The independent R aggregation uses private person/wave states from the candidate mapping; it is not independent source-linkage certification. Precision simulation uses development family size histogram and a nominal synthetic event count only; no empirical predictors were read by the simulation. No respondent rows or score/outcome cross-tabulations included. No model was fitted to real outcomes.
