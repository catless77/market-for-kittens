# The Market for Kittens II — II-M12
## Sensitivity, interactions and decision frontiers

Executable base-R continuation of II-M11. **Constructed methodological study, not empirical calibration, a prediction or a recommendation about an actual person/company.** The model compares truthful entry decisions under unknown fixed-rival strategic environments while stressing the decision parameters themselves.

Run from this directory:

    make qualify
    make plot

The qualification checks predecessor manifest correspondence and the frozen declared design, performs core assertions and corruption tests, independently reconstructs all queue/history/policy/dual/derived tables, and reproduces all 21 CSV files byte-for-byte in an isolated directory. No R packages or network required. Rscript and standard shell/sha256 utilities required.

    Rscript run.R results
    Rscript report.R results
    Rscript verify.R results
    Rscript verify-report.R results

For a single-case debugging witness, `Rscript run.R scratch c0088`; the report/full-grid verifier deliberately rejects partial grids. `config/design.csv` is the canonical finite design, fixed before outcome solving and bound by `config/DESIGN-SHA256`. Its deterministic builder uses the factor levels in the model. Reproducing it does not fetch any sources. A modified design is exploration, not qualified by the canonical grid checker.

- [MODEL.md](MODEL.md): mathematical model, counterfactual screen shock, crossed design, value and slack certificates, analytic fallback frontier.
- [RESEARCH-NOTE.md](RESEARCH-NOTE.md): tested phase transitions, conditional strategy rankings, limitations and next research step.
- [SOURCES.md](SOURCES.md): methodological references and frozen source custody.
- `baseline/`: verbatim M11 sources and selected output tables plus its self-contained M08/M10 inputs, matched against M11's manifest.
- `R/`: new parameter/screen/report code, reusing unchanged M11 solver and history core. `tests/`: independent reference design, queue reconstruction, history pricing, report reconstruction, and core/mutation tests.
- `expected/`: 21 canonical CSV files; schemas in MODEL.
- `preview/II-M12-sensitivity.png`: four decision-contrast panels.

Important reading rule: counts refer to fixed design cells, not population samples or parameter probabilities. The factorial analysis covers combinations of declared extremes, not a continuous global uncertainty distribution. Each policy is reoptimized conditional on the scenario parameters; we do **not** solve for a common policy under uncertainty about those parameters. Only the M11 strategic world remains unknown within each case. No focal action allows résumé fabrication.
