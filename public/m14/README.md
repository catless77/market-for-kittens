# Reproduce the public report (v0.14.0)

This public-source-only computational companion is a disclosure-review candidate, not an authorized publication. No participant-level, commercial contract, individual tariff, survey microdata or employer record is included. No model is calibrated to actual misconduct prevalence. The report describes all assumptions.

Requires base R >= 4.3 (qualified with 4.5.3), no network, no packages. Extract the archive in a clean directory, enter the package root, then:

```sh
Rscript --vanilla verify-package.R
Rscript --vanilla run.R reproduced
Rscript --vanilla verify.R reproduced
Rscript --vanilla verify.R expected
Rscript --vanilla compare.R expected reproduced
```

Use a new empty directory for each run. Expected files and manifest are fixed at export. verify-package.R validates package bytes before running; compare.R compares output bytes (same R implementation/locale). If platform formatting differs, verify.R independently tests numeric, scope and report correspondence using tolerances. The manifest demonstrates byte correspondence, not authorship, external source authentication or proof of conduct. The sources are public locators and paraphrased observations inspected on the stated date, not archived websites; independently confirm them.

The public code reproduces the quantitative tables in the report: selection and frame coverage, equal and unequal exposure counts, hypothetical causal worlds, dimensionless institutional incentive stress, and source-loss sensitivity. It does NOT reproduce earlier private agent-based simulations, interview/transcript evidence or calculations involving individual tariffs; none of those are used as numerical findings in this report. Source deletion enumerates content availability, not probability or truth. Independently authored verification code imports no model code. Human peer review, truthful disclosure, attribution review and release authority remain outstanding.
