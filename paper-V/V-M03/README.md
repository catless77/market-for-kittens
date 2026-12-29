# Paper V / V-M03

Status: source and blinded feasibility audit qualified; empirical aptitude inference not admitted (fixed holdout has 20 core-positive anchors, guard 25).
Read PRE-COUNT-CONTRACT.md and RESEARCH-NOTE.md; disposition.json is the machine-readable result. V-M00–V-M02 remain unchanged.

## Reproduction on a private local machine

Requires Python 3.11+ (validated with 3.14), R 4.5.3, unzip, enough RAM for the selected table, and the pinned public NLSY97 full-cohort archive. The original source is about 475 MB compressed and contains an 8.15 GB CSV, streamed without extracting the full table. Use a private path outside Git and never add the private outputs. Execute from this directory:

    export LC_ALL=C LANG=C
    umask 077
    DATA_ROOT="$(mktemp -d "$HOME/Downloads/mfk-v-m03-private.XXXXXX")"
    ARCHIVE="$HOME/Downloads/nlsy97_all_1997-2023.zip"
    unzip -tq "$ARCHIVE"
    python3 extract_nlsy97.py "$ARCHIVE" "$DATA_ROOT/extended"
    python3 audit_nlsy97.py "$DATA_ROOT/extended" census2002_codes.tsv "$DATA_ROOT/audit"
    Rscript --vanilla verify_nlsy97.R "$DATA_ROOT/extended" census2002_codes.tsv "$DATA_ROOT/audit" "$DATA_ROOT/verification"
    Rscript --vanilla secondary_precision.R "$DATA_ROOT/audit" "$DATA_ROOT/secondary"
    python3 test_roster.py

Compare produced aggregate outputs with the sealed TSVs and gate.txt; no score–outcome fit. Variable map is public questionnaire metadata; selected.csv, private-person.tsv and private-wave.tsv contain private respondent records and must not be uploaded or committed. No raw dataset redistribution. Synthetic rejection frequencies may depend on R version/platform; the fixed split is explicitly pinned. Check SHA256SUMS before execution.

Next: qualify separate early learning datasets for H4, and develop H5 decision policy under explicitly uncertain returns.
