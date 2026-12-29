# The Market for Kittens V — V-M01

**Disposition: source bytes and candidate event-count feasibility qualified; primary inference not admitted.** V-M00's provisional 100 overall / 25 holdout distinct-entry planning guard is not met (96 / 26). Do not fit a score-outcome model.

Read `RESEARCH-NOTE.md` before using the counts. Primary protocol: `../V-M00/RESEARCH-PROTOCOL.md`, SHA-256 `955f1a68f0e5422ab2942390fbc634f7b3f14d9664b840cbed75a32f1a5b6341`.

## Reproduce locally, not in Git

Requires Python 3.11+ (stdlib), R (base), and the exact official archive downloaded separately. The following commands create a fresh **private** directory; never commit/share its contents, including selected rows and canonical tables. The archive is not included. From this milestone directory:

```bash
export LC_ALL=C LANG=C
umask 077
DATA_ROOT="$(mktemp -d "$HOME/Downloads/mfk-v-m01-private.XXXXXX")"
ARCHIVE="$HOME/Downloads/nlscya_all_1979-2020.zip"
python3 inspect_nls_archive.py "$ARCHIVE" "$DATA_ROOT/inspect" --crc
python3 extract_selected.py "$ARCHIVE" "$DATA_ROOT/selected"
python3 normalize_selected.py "$DATA_ROOT/selected" "$DATA_ROOT/canonical"
Rscript --vanilla blind_audit.R "$DATA_ROOT/canonical" "$DATA_ROOT/audit" --candidate-data
python3 verify_counts.py "$DATA_ROOT/canonical" "$DATA_ROOT/selected" "$DATA_ROOT/audit" "$DATA_ROOT/coverage.tsv"
python3 precision_planning.py
python3 test_intake.py
```

Actual historical run used matching local source bytes. The sample-flow metrics in `aggregate-counts.tsv` are an allowlisted aggregate subset of private diagnostics; the pooled span marginal intentionally does not expose tiny cells. `variable-map.tsv` is documentation only, not respondent records. `precision-planning.tsv` is a hypothetical simulation with idealized information, not inference. The archive hash, source identification, and syntactic crosswalk do not prove representativeness, linkage of position to UID, or a denominator for career risk.

No row-level data, estimated cognition-outcome association, or changes to Papers I–IV are included.
