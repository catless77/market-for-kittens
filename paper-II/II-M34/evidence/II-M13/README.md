# The Market for Kittens II — II-M13
## Joint ambiguity and robust adaptive career-entry policies

Executable base-R continuation of II-M12. **Constructed methodological study, not empirical calibration, a prediction or a recommendation about an actual person/company.** A newcomer knows their cash, horizon, action costs and fallback payoff, but does not know the strategic environment, training success probability or screening severity. These hidden quantities are fixed at entry. The model optimizes one contingent randomized policy per observable context and objective across all admitted joint hidden worlds, rather than reoptimizing as if parameters were observed.

Run from this directory:

    make qualify
    make plot

The qualification checks predecessor manifest correspondence and declared design, performs core and corruption tests, independently reconstructs all queue/history/policy/dual/transfer/report tables, and reproduces all 24 CSV files byte-for-byte in an isolated directory. No additional R packages or network required.

    Rscript run.R results
    Rscript report.R results
    Rscript verify.R results
    Rscript verify-report.R results

For single-context debugging: `Rscript run.R scratch j017`. Full-grid report/verifier deliberately rejects partial grids. `config/contexts.csv` and `config/parameters.csv` form the pre-solve declared design, bound by `config/DESIGN-SHA256`. Modified settings are exploration, not qualified by the canonical grid checker.

- [MODEL.md](MODEL.md): joint hidden-state construction, disclosure partitions, oracle, master-row generation, transfer and certificate analysis.
- [RESEARCH-NOTE.md](RESEARCH-NOTE.md): decision-relevant findings, examples, limitations, next research step.
- [SOURCES.md](SOURCES.md): methodological context and frozen input custody.
- `baseline/`: verbatim M12 sources and selected CSV tables, complete included M11/M10/M08 dependencies, matched against M12's original manifest.
- `R/`: new design, augmented bank, shared-history policy optimization wrappers and derived reports; unchanged M12 queue and M11 dynamic solver.
- `tests/`: independent queue and normalized-likelihood tree reconstruction, full primal/dual/global pricing proof checks, distinct transfer and report replay, baseline/core/mutation checks.
- `expected/`: 24 canonical CSV files; schemas in MODEL.
- `preview/II-M13-joint-ambiguity.png`: summary panels.

Counts refer to fixed design contexts or explicitly identified policy witnesses, not population samples or parameter probabilities. This is a finite ambiguity set with persistent hidden parameters, not a continuous uncertainty domain or a model of adaptive adversarial changes. Public context parameters are treated as observed; each policy is optimized separately for those observable settings. Focal résumé fabrication is not an allowed action.
