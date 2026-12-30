# Paper VII — M00

Metadata reconnaissance milestone, not a qualified empirical result. Read research-note.md first.

## Replay

Requires Python 3.11+ (stdlib), R (base), and access to the exact historical NLSCYA public-use snapshot identified in source/metadata_contract.json. Newer releases need a separate contract and qualification. Do not transmit person data. From this directory:

```sh
archive="$HOME/Downloads/nlscya_all_1979-2020.zip"
python3 source/audit_metadata.py "$archive" replay-audit
LC_ALL=C Rscript qualification/verify_metadata.R "$archive" replay-audit
python3 qualification/test_metadata.py
for f in generated/audit/*; do cmp "$f" "replay-audit/${f##*/}" || exit 1; done
shasum -a 256 -c SHA256SUMS
```

The output path must not already exist. Use the same snapshot hash and filename; no outcome frequencies, record rows, or cross-tabs are used in replay. The codebook contains marginal predictor statistics; the parser discards frequency fields and does not export them. Unit-test archive and receipt are synthetic. Hash manifest verifies bundle files, not provenance or source-data access rights. Research claims remain gated on a future feasibility census and separate validation.
