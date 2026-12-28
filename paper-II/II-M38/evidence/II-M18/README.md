# The Market for Kittens II — II-M18
Full-closure robust policy row generation and bound tightening.
Executable base R model with inherited dependency-free LP/pricing and
an independent reference verifier. No network or R packages required.

This is a constructed four-period model, not an empirical prediction.
M18 reopens five J3 cells of M17; the other 25 cells and stage games are
inherited and manifest-bound. It evaluates all 306,108 J3 closure worlds
plus 1,080 finite worlds for each candidate and certifies all five
intervals at the declared numerical tolerance. Six regret intervals
remain bounded but unresolved.

## Run

    cd paper-II/II-M18
    shasum -a 256 -c SHA256SUMS
    make qualify
    make plot

Or regenerate to a separate directory without overwriting the shipped
results:

    Rscript run.R results
    Rscript report.R results
    Rscript verify.R results
    Rscript verify-report.R results

Use `LC_ALL=C LANG=C` for byte-identical CSV reproduction. The supplied
`make reproduce` uses temporary output. Read MODEL.md, RESEARCH-NOTE.md
and VERIFICATION-RESULTS.txt for assumptions, results and executed gates.

## Evidence tables

- `coverage.csv`: exact closure trajectory counts by base/path.
- `rounds.csv`: restricted primal/dual, exact full replay, witness and bound progress.
- `support.csv`, `rules.csv`, `first_actions.csv`: ex-ante lottery and complete restricted public-history rules.
- `dual.csv`: per-round certificate, including every master world inequality.
- `group_extrema.csv`: all 360 exact group extrema per candidate, including mass error.
- `separation.csv`: worst-world witness, sequence, violation and admission, by candidate and metric.
- `refined.csv`: five new intervals, incumbent sources and iteration count.
- `full_frontiers.csv`: combined 30-cell report with explicit M17/M18 attribution.

The `baseline/m17` directory contains the sealed predecessor manifest,
source, necessary exact support tables and independent-reference path.
The remaining inherited baselines and configuration reproduce directly
against that manifest. The original full stage edge and state tables
and other unneeded M17 outputs are not duplicated here; M18 does not
rerun or claim to newly qualify the stage graph. All M18 outputs can
be regenerated and verified from the shipped inputs alone.
