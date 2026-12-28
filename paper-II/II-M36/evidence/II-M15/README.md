# The Market for Kittens II — II-M15
## Time-varying labour demand and optimal career-entry timing

Executable base-R continuation of M14. **Constructed methodological study, not empirical calibration, a prediction or personal career advice.** Introduces uncertain persistent demand paths with actual period-specific vacancy capacity and an optional reversible outside-work (bridge) action. Retains the exact initial strategic queue and persistent training/screen ambiguity. One adaptive policy is optimized over the joint ambiguity set; public history, current demand observation or pre-revealed path determine what the policy may know.

    make qualify
    make plot

The qualification checks predecessor custody and frozen design; analytic sparse-vs-dense LP, timing and mask correspondence; independent forward-prefix demand queue, normalized-reference history tree and global deterministic pricing; all replayed support policies, primal/dual certificates, timing/transfer metrics, six derived reports, and fresh byte-for-byte reproduction of all 21 CSV tables. It also executes semantic corruption tests. Base R and standard shell tools only.

    Rscript run.R results
    Rscript report.R results
    Rscript verify.R results
    Rscript verify-report.R results

For pilot debugging: `Rscript run.R scratch k009` and `Rscript verify.R scratch k009`. Full-grid reports require complete design.

- MODEL.md: model, information structure, exact queue, timing strategies, solver and certificates, transfer and CSV schemas.
- RESEARCH-NOTE.md: findings and limits.
- SOURCES.md: mathematical context and custody.
- R/: time-varying queue/history/pricing and sparse master, reports.
- tests/: independent queue/tree/policy verifier, analytic and semantic checks.
- config/: inherited model parameters and declared new context/path design.
- baseline/: selected M14 and previous manifest-bound inputs/reference code.
- expected/: twenty-one canonical CSV tables.
- preview/II-M15-timing.png: summary.
- VERIFICATION-RESULTS.txt and SHA256SUMS: qualification and payload.

No prior on demand, training, screening or strategic environments. Vacancy trajectories are finite fixed paths, not adaptive adversaries or estimates. Bridge work is deterministically available at positive cash with assumed net income and reward; no concurrent search in the bridge period. All focal actions are truthful. The model separately measures terminal target-sector employment and ever-distress over four periods.
