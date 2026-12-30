# VII-M02 — British Cohort Study feasibility

Start with research-note.md, source/ANALYSIS-CONTRACT.md and source/DATA-REQUEST.md. Disposition: documentation qualified; empirical admission blocked pending permission and verified linkage.

Replay from this directory (Python 3 standard library + base R):
```sh
export LC_ALL=C PYTHONDONTWRITEBYTECODE=1
python3 source/audit.py > /tmp/VII-M02-public-audit.json
cmp generated/public-audit.json /tmp/VII-M02-public-audit.json
python3 qualification/test_audit.py
Rscript qualification/replay.R .
python3 qualification/compare_replays.py
shasum -a 256 -c SHA256SUMS
```
The last Python comparison reads the saved R log; to reproduce it against a fresh replay, run in a disposable copy and replace qualification/r-replay.log there. No raw-data reader or empirical study is included. The Python gate accepts synthetic aggregate fixtures only; it is not an authorization mechanism. The sources are manually transcribed public metadata and their URLs. M02 is not an independent peer review or external preregistration.
