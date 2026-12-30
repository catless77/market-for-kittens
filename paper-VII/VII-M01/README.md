# Paper VII — M01 empirical feasibility census

Read `research-note.md` and `source/ANALYSIS-CONTRACT.md`. This is a feasibility decision, not a model or individual career guidance. All actual outputs are aggregate only. The historic archive and private respondent projection are not included.

## Reproduction

Run in the extracted `VII-M01` directory, with Python 3.11+ (stdlib only), base R, POSIX shell and `shasum`. Obtain the exact public-use snapshot already identified in M00 (1979–2020); the SHA-256, byte count and filename in `source/freeze.json` are mandatory. Do not silently substitute the newer release.

```sh
set -eu
archive="$HOME/Downloads/nlscya_all_1979-2020.zip"
LC_ALL=C shasum -a 256 -c SHA256SUMS
LC_ALL=C shasum -a 256 -c PRECOUNT.sha256
umask 077
private=$(mktemp -d "${TMPDIR:-/tmp}/vii-m01-replay.XXXXXX")
trap 'rm -rf "$private"' EXIT
python3 source/build_map.py "$archive" "$private/map.tsv"
cmp source/field-map.tsv "$private/map.tsv"
python3 qualification/test_census.py
python3 source/census.py extract "$archive" "$private/projection.csv"
python3 source/census.py census "$private/projection.csv" "$private/replay"
cmp generated/actual/counts.tsv "$private/replay/counts.tsv"
cmp generated/actual/disposition.json "$private/replay/disposition.json"
TMPDIR="$private" LC_ALL=C Rscript qualification/verify_census_v1_1.R "$private/projection.csv" source/field-map.tsv generated/actual/counts.tsv
```

The full archive is wide and extraction can take a minute or longer. The projection is sensitive public-use respondent data, not for redistribution; use a private local scratch directory and destroy it after execution. No extracted individual records, IDs, private row classifications, predictor/outcome cross-tabs or fitted models are delivered. The sample counts are unweighted and only apply to the historical, prespecified sample. An R replay independently implements the rules on the exact same projected records; it does not independently acquire or re-extract the survey.

`PRECOUNT.sha256` fixes the original local pre-count rules and code. `SHA256SUMS` covers the final bundle. The local timestamp is an execution receipt, not external preregistration. The tests exercise synthetic cases (no real records). See `qualification/` for exact execution receipts.
