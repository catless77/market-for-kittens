# IV-M14: Robust delivery of team rewards

This is an additive milestone for Paper IV, using the installed IV-M13
raw ledger, fee schedule and certified pointwise frontier unchanged.

Read [RESEARCH-NOTE.md](RESEARCH-NOTE.md). All model quantities in the
CSV evidence are exact fractions. The stress radii (.001, .0025, .005)
are constructed absolute deviations, not empirical estimates.

## Reproduce

From this directory (Python 3 with standard library, make, shasum, Bash):

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

The source check inspects the installed chain without writing to it.
The qualification target verifies the sealed inventory, semantic fixtures and compiled
mutants, independent raw-ledger proof replay, certificate-tamper rejection,
and exact six-CSV regeneration in a temporary directory. Reproduction
uses up to five subprocesses independently by group/technology and merges
in frozen order. No network or third-party Python packages needed.

## Evidence

- m14-results/frontier.csv: 195 decisions, each with a rational
  feasible cooperative witness, matching gap or explicit nonqualification.
- m14-results/quality-cover.csv: exact upper certificates for each
  schedule and each closed nominal-rate piece; no omitted quality gaps.
- m14-results/survival.csv: zero-radius revalidation of all 165 frozen
  selected contracts and 495 stress checks with the original signing payment.
- m14-results/matched-loss.csv: 135 like-for-like benchmark/fixed-floor
  loss intervals.
- m14-results/survival-summary.csv: fixed-contract counts by radius.
- m14-results/simultaneous99.csv: true-99%-of-both exclusion covers
  at the main radius, with unresolved branches explicitly marked if any.

model14.py is the primary geometric enclosure and exact lower witness
evaluator. audit14.py independently reconstructs coefficients from the
raw predecessor payoff ledger, eliminates both uncertainty coordinates by
positive cross-multiplication, and checks every closed cover and witness.
audit_derived.py and report.py --check verify the derived summaries.
The frozen IV-M13 source and its nested reference materials are embedded
byte-for-byte in inputs/m13-reference.

No changes to the earlier papers or publication website are made.
