# The Market for Kittens II — II-M16
## Endogenous market adjustment and strategic feedback

Executable base-R continuation of II-M15, evaluating truthful career-entry strategies under bounded, shock-triggered employer and rival adjustment. Constructed methodological model, not an empirically estimated labour market, forecast, or individual career recommendation.

Three rules share the same initial world and demand paths: frozen background; worker then employer; employer then worker. Each active period admits at most one strictly profitable same-type rival move and one strictly improving employer regime change, using counterfactual finite-queue payoffs. The focal worker adapts to their public action/outcome histories, but is not included in the background's adjustment rule. The model solves robust focal strategies conditional on each rule and jointly under all three, and tests literal transfer of the frozen optimum.

    make qualify
    make plot

The complete run is reproducible with base R and shell tools:

    Rscript run.R results
    Rscript report.R results
    Rscript verify.R results
    Rscript verify-report.R results
    Rscript plot.R results preview/II-M16-feedback.png

- MODEL.md: stage payoffs, shock activation, information, objective and optimality certificates.
- RESEARCH-NOTE.md: qualified results and interpretation.
- SOURCES.md: predecessor custody, literature context.
- config/: inherited fields plus explicitly generated six-context feedback design.
- baseline/: selected M15 source, manifest, expected tables and immutable earlier provenance.
- R/design16.R: exact queue, best-response stage update, factored global history pricing.
- tests/reference16.R: independent forward-prefix queue, explicit neighbor enumeration, independent normalized tree and certificate replay.
- expected/: 20 canonical CSV tables, including the complete stage trace and tagged-person kernels.
- preview/II-M16-feedback.png: summary plot.
- VERIFICATION-RESULTS.txt and SHA256SUMS: qualification and payload.

No prior probabilities over worlds. No equilibrium convergence, empirical calibration, causal claim, individual fabrication policy, market-wide entrant flow model, or feedback from the focal individual to the background dynamics.
