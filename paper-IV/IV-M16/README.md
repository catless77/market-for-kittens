# IV-M16: Institutional incentive alignment and cost sharing

Read [RESEARCH-NOTE.md](RESEARCH-NOTE.md) for precise scope and results.
The installed IV-M15 directory and nested predecessor sources are embedded
unchanged under inputs/m15-reference.

## Local qualification

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

Python 3 standard library, make, shasum and Bash; no new dependencies.
The independent verifier reconstructs physical margins from the frozen
raw ledger and checks signed transfers and continuous weak exclusion.

- m16-results/reference.csv: 600 exact no-sharing sensitivity envelopes.
- m16-results/alignment.csv: 372 conditional acceptance tests.
- m16-results/quality-cover.csv: 259 conditional weak-cover leaves.
- m16-results/transfer-intervals.csv: 171 least-charge intervals.
- m16-results/rival-witnesses.csv: 171 admitted finite-bank rival tests.
- m16-results/global-challenge.csv: 171 target-tier known-rival challenges.
- m16-results/global-cover.csv: 2,392 exact known-rival weak-cover leaves.

All computations use exact rational values. The conditional acceptance
result is NOT a blanket tier-choice alignment theorem. The known-rival
exclusions apply to the stated near-reference welfare and worker floors.
This is constructed economic research, not an empirical wage policy.
