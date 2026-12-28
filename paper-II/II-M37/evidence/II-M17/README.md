# The Market for Kittens II — II-M17
## Equilibrium correspondence and adaptive best-response closure

Executable base-R continuation of M16 (2026-12-28). A constructed methodological model, not an empirical estimate or forecast.

M17 exhaustively generates the finite background static games, every occupied category's strictly profitable best-response transitions, all pure equilibria at the declared tolerance, strongly connected components (SCCs), and reachable closed components. It retains markets with no pure equilibrium. Exact layered propagation represents every reachable sink-state trajectory and counts them without materializing their combinatorial product. The career policy layer separately distinguishes:

1. M16 frozen and finite-speed adjustment, exactly reproduced;
2. a deterministic, explicitly declared three-selector closure panel;
3. a full-closure upper bound from panel optimality, and feasible-policy lower bounds from total variation coupling, marginal-product replay, and cross-objective witness reuse.

The exact optimum over every full-closure trajectory is NOT claimed where bounds do not close.

    make qualify
    make plot

The canonical run uses base R and shell tools:

    Rscript run.R results
    Rscript report.R results
    Rscript bounds.R results
    Rscript verify.R results
    Rscript verify-report.R results
    Rscript verify-bounds.R results
    Rscript plot.R results preview/II-M17-equilibrium.png

- MODEL.md: precise stage game, reachability, selector design and proof of robust bounds.
- RESEARCH-NOTE.md: findings and limitations.
- SOURCES.md: predecessor custody, literature.
- config/: inherited and new declarative designs; base M16 six contexts retained.
- R/: exact state graph, SCC and layered closure, panel solver, probability-envelope replay.
- tests/: independent prefix queue, graph and SCC certificate audit, normalized history replay, analytic and semantic checks.
- expected/: 34 canonical CSV tables. Stage/edge and reachability evidence is complete, not only a selected sample.
- preview/II-M17-equilibrium.png: summary.
- VERIFICATION-RESULTS.txt and SHA256SUMS: qualification and payload.

All focal strategies are truthful. Abstract inaccurate categories are inherited background actions, without advice to fabricate credentials. This remains a one-way model: background revision excludes the focal and does not model actual entrant flows, beliefs, or equilibrium with the focal.
