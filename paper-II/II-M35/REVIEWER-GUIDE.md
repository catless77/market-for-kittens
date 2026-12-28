# Reviewer guide — II-M35

Use `REVIEW-RESPONSE.md` first. The revised manuscript has four appendices and
22 tables; table numbers are different from M34. The table sources are not
hand-edited numerical results: `synthesize.R` and `review-analysis.R`
regenerate them from exact selected evidence and new CSV receipts.

| Claim | Machine-readable evidence | Reproducibility boundary |
|---|---|---|
| Central 307,188 background trajectories and eight stress regimes | `evidence/II-M11/expected/worlds.csv`, II-M18 `coverage.csv`, generated `world-count.tex`, original manifests | Prior enumeration not rerun; explicit model and recurrence in Appendix A |
| Conditional liquidity/characteristic comparisons | II-M20, M22, M25–M27 CSVs; `generated/structural.tex`, `cap-legacy.tex`, `lambda-legacy.tex` | Historical full-support results retrieved and independently aggregated; no field data |
| Five outcomes including utility and own score | M27 queries; `generated/objectives.tex` | Anchors same as M34; reinterpret weighted tradeoff, not first-action uniqueness |
| New persistent joint vs coordinate guarantee | `new-results/objective-comparison.csv`, `joint-rounds.csv`, witnesses, dual/master rows, extrema; `compare-objectives.R` | Matched H3 cash3 joint balanced λ6; all worlds; new LP, inherited graph/pricer/evaluator |
| Action-rectangular scalar comparator | `rectangular.R`, `new-results/rectangular-*.csv` | Zero distress cap, full projected kernel set; not a positive-cap or regret DP |
| Controlled focal sensitivity | `sensitivity.R`, `new-results/sensitivity*.csv`, per-case extrema, supports, rules | 12 one-factor queries on full matched support; half-token ledger convention stated; no generalized thresholds |
| Deterministic reference | M29 outcomes/anchors/full_evaluation, M27 stop values, `generated/deterministic-reference.csv` | Conservative exact algebra on floating-point endpoint receipts; only 1/72 interval closes |
| Worked example | M17 kernels, `generated/worked-example.csv` | Single frozen nominal world and hand-checkable branch arithmetic |
| Original elicitation and residuals | M30–M33 exact selected results, synthesis checks of 36,000 gains | Full large predecessor optimizations not rerun; retained unresolved intervals |
| Result integrity and repeated execution | `verify-new.R`, `test-new-mutants.R`, both hash manifests, `verification/replay-second.log` | Report correctness and reproducibility; no independent implementation of inherited engine or exact rational proof |

Neither the paper nor the packet contains a new economic data collection, a
representative distribution over model worlds/preferences, or a mechanism
for a focal inaccurate application. New evidence is numeric and synthetic.
