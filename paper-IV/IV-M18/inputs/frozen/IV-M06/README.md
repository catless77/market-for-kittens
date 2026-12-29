# IV-M06 — Budget design and robust institutional feasibility

Exact rational continuation of the frozen IV-M05 credited-reviewed institution.

Read RESEARCH-NOTE.md for definitions, results, limitations and the proposed IV-M07. All parameters are constructed; no empirical calibration. Python 3 standard library only, make, shasum and POSIX shell utilities.

    make source-check REPO=/path/to/market-for-kittens
    make qualify

The first command verifies the installed predecessor chain, including the complete embedded M05 reference authority. The second verifies integrity, semantic mutants, regenerates all six CSVs in a temporary copy, independently audits all cells and compares the regenerated results exactly. The supplied installer does both before copying and refuses conflicts. No staging, commits, pushes or other repository edits.

The outputs in m06-results are rational CSVs. A rational string may have long numerators and denominators; parse with fractions.Fraction rather than binary floating point. The result is a fixed-rule pure-response analysis, not a real-world behavioral or equilibrium prediction.
