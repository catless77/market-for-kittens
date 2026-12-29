# IV-M08 — The Economics of Contribution Attribution

Exact rational two-dimensional extension of IV-M07. All parameters are constructed; harm is represented solely as an abstract output externality. Attribution q is a payout-mixture weight, not a measured real-world accuracy probability.

Read RESEARCH-NOTE.md for mechanisms, results, proof construction and limitations.

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

Python 3 standard library, make, shasum and POSIX utilities. Full qualification can take several minutes; uses substantial scratch and CPU. Separate audit, regression, and generation gates can be run concurrently; generation occurs only in a temporary directory, and exact byte comparison binds the independently audited sealed CSVs to reproduced results. The installer qualifies before copying. No commits, pushes, staging or overwrite.

All ledger values and polygon vertices are exact fractions. Use fractions.Fraction; displayed rounded numbers are not exact boundary conditions. Distinguish productivity admission from all-mutual-cooperation admission, and feasible attribution projections from a fixed contract's continuous robustness band.
