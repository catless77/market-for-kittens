# The Market for Kittens IV — IV-M13
## Generalized continuous institutional frontier

All five frozen uncertainty groups × three fee curves; continuous team rate
[0,1/20]; all other primitives preserved. Read RESEARCH-NOTE.md.

Requirements: Python 3 (standard library), Bash, make, shasum. No external
Python packages or network required.

    make source-check REPO=/path/to/market-for-kittens
    make -j3 qualify

- inputs/m12-reference/: complete frozen M12, earlier embedded source and evidence.
- inputs/design.json: continuous-team domain, high-retention roster, proof limits.
- model13.py: exact pure-region projection, mixed-open 2D necessary set,
  actual rational contract witness checks.
- experiment.py: all 165 optimization problems. Optional case argument is
  diagnostic only; default full roster is mandatory for qualification.
- derive.py: summary, matched comparisons and monotone continuum bands.
- conflicts.py: separate 15 simultaneous-true-99% exclusions.
- audit13.py, audit_derived.py, audit_conflicts.py: independent raw and geometric
  proof verification, derived-field checks, exact dual-floor exclusion.
- verify13.py, test_mutants.py, test_certificates.py: targeted, executable
  mutated semantics and tampered-proof checks, not just checksum checks.
- claims.py: exact assertions for scientific results.
- m13-results/frontier.csv: 165 decisions, actual cooperative lower bounds,
  globally checked productive upper bounds. benchmark = unconstrained on
  continuous menu; zero_benchmark = fixed zero team; old99 = matched old
  absolute welfare floor; rational labels = new benchmark retention fractions.
- m13-results/quality-cover.csv: complete schedule/closed quality interval
  coverage, leaf thresholds.
- m13-results/summary.csv: expanded benchmark gain, relative compromise
  witnesses and zero-rate feasibility conclusions for all 15 combinations.
- m13-results/frontier-bands.csv: adjacent monotonic enclosures (not a uniform
  1e-5 gap between knots).
- m13-results/matched-old99.csv: exact comparisons at common M11 floors.
- m13-results/simultaneous99.csv: complete covers excluding simultaneous
  99%-of-lower-benchmark requirements, hence simultaneous 99% of true maxima.

Qualification operates read-only or regenerates into temporary scratch.
Intentional regeneration in a writable copy: experiment.py, derive.py,
conflicts.py. No predecessor directory is modified during installation.
