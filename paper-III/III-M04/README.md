# The Market for Kittens III — III-M04

**CONDITIONAL_CONTRACT_MODEL_QUALIFIED / EMPIRICAL_IDENTIFICATION_BLOCKED**

A bounded M38 ledger extension, not a calibrated model of 2R. Exact named
M38 input slice and H3/H5 fixed witness correspondence; constructed deposit,
fee, refund, effort, reserve risk and reputation incentives. No full-support
reoptimization, legal conclusion, cohort estimate, or empirical validation.

- ECONOMIC-MODEL.md: model, mathematical incentive identities, results and limitations.
- PAPER-I-ADDENDUM-M04.md: proposed controlled revision (not merged).
- data/: parameter provenance and methodological/source register.
- evidence/: small exact source files, selected kernel rows, file pins.
- extract.py: reproducible pinned source slicing; no write to predecessor repo.
- model.py/run.py: integer cash path and contract model, deterministic CSV grid.
- verify.py: independent path interpreter, exact named M38 witness checks, grid
  payoff/choice and accounting correspondence.
- test-mutants.py: deliberate semantic error rejection.
- generated/: constructed result CSVs and explicit empirical blocker.
- VERIFICATION.txt and SHA256SUMS: bounded verification and sealed file set.

Use Python 3 standard library, make and shell:
    make qualify
    make mutants
    make source-check REPO=/path/to/market-for-kittens

The last command needs the exact original M27/M38 files and reconstructs
evidence in temporary scratch. The first two are standalone and network-free.
The limited search rules do not constitute a solved full-support robust dynamic
game; uniform provider weights and numerical effort/visibility assumptions
are illustrative. M03 H1/H2 empirical gates retain their previous status.
No outreach or release performed. NEXT: M05 adversarial review / sensitivity
and assess scope of eventual public release; independently certified aggregate
evidence remains a separate external prerequisite for real-market inference.
