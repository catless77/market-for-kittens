# IV-M15: Endogenous implementation precision

Read [RESEARCH-NOTE.md](RESEARCH-NOTE.md) for the model, results and limits.
The installed IV-M14 directory and all nested predecessor sources are
embedded without modification under inputs/m14-reference.

## Local qualification

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

Python 3 standard library, make, shasum and Bash; no network or new packages.
The independent verifier reconstructs physical margins from the frozen raw
ledger, checks net participation and each new conditional upper proof.
Reproduction runs a deterministic five-worker subprocess roster by case;
it regenerates five CSVs byte-for-byte in an isolated temporary directory.

- m15-results/tier-frontier.csv: 1,200 exact tier-price decisions.
- m15-results/conditional-cover.csv: 3,006 new conditional-cover leaves.
- m15-results/menu-frontier.csv: 240 exact menu envelopes and choice sets.
- m15-results/price-bands.csv: 210 uniform closed price-band constraints.
- m15-results/switches.csv: 30 conservative break-even accounts.

An admitted contract is an actual cooperative lower bound; a larger
productive screen supplies upper bounds. Exact rational arithmetic is
used for all decisions. Costs are hypothetical real resource costs and
the free off switch is a constructed alternative, not empirical policy.
