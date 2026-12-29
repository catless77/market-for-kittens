# Paper V / V-M04
Status: source and blind temporal feasibility qualified; H4 empirical fit not admitted. Read RESEARCH-NOTE.md, the immutable PRE-ACQUISITION-CONTRACT.md and SOURCE-FORMAT-AMENDMENT.md.

Reproduction (Python 3.14.7, R 4.5.3, both source archives in ~/Downloads). From the installed milestone:

    export LC_ALL=C LANG=C
    umask 077
    DATA_ROOT="$(mktemp -d "$HOME/Downloads/mfk-v-m04-private.XXXXXX")"
    DEV="$HOME/Downloads/cb_dataset_2018_1_v1.81.tar.gz"
    HOLD="$HOME/Downloads/cb_dataset_2019_1_v1.81.tar.gz"
    python3 audit_codebench.py "$DEV" "$HOLD" "$DATA_ROOT/audit"
    python3 verify_codebench.py "$DEV" "$HOLD" "$DATA_ROOT/audit"
    python3 diagnose_target_resolution.py "$DEV" "$HOLD" "$DATA_ROOT/audit/target-resolution.json"
    python3 test_codebench_rules.py
    python3 test_archive_audit.py
    Rscript --vanilla test_model_codebench.R

Compare blind-support.json, independent-verification.json and target-resolution.json with sealed copies. The blind audit always sets empirical_fit_admitted=false; no fit entry point. The verification reports a passed correspondence check but failed outcome-level numeric guard. The original source probe scripts are retained for private diagnostic reproduction; aggregate schema diagnostics only, never raw logs/rows. initial-blind-support.json records the earlier, unamended parser audit and is not the final result.

The original archives contain participant records and submitted code: do not upload, publish or commit them or PRIVATE-rows.csv files. The archive scripts stream tar members without writing full archives. No actual association model was fitted. The next design requires new independent source data and/or H5 decision modeling.
