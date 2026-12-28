# The Market for Kittens II — II-M30

**Preference Elicitation and the Value of Information**
(v0.30.0-research, 2026-12-28).

Self-contained base-R continuation of M28–M29. Test three binary
preference questions (two for P1, three for P2) using minimax regret
over exactly sliced continuous preference sets. Separate mixed-policy
global bounds from the finite M29 deterministic comparator.

Read MODEL.md, RESEARCH-NOTE.md, SOURCES.md, VERIFICATION-RESULTS.txt.

Run from this directory (base R, Bash, make, shasum; no extra R packages):

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for all computational gates. Parallel execution of
six panels needs adequate memory and CPU time; each new joint replay
evaluates all 2,457,504 declared fixed worlds. Sequential solve:
`Rscript run.R DEST`. Panel and single-context solve:
`Rscript run.R DEST prefix3 d01`. Independent shard check:
`Rscript verify.R DEST d01 shard`.

Outputs:
- design, preference_design, vertex_design, question_design, cell_design,
  budget, coverage, regimes, master, tree: declared designs and membership.
- prior_bindings, policy_catalog, policy_rules, candidate_catalog,
  candidate_support: exact source reuse, rules, mixture and full metrics.
- solves, solve_support, dual: globally priced LP certificates.
- separation: new full replays and per-regime extremal worlds.
- anchors: inherited and newly bounded preference-specific scores.
- posteriors, first_actions: conditional regret intervals and full witnesses.
- questions, best_question, summary, best_summary: worst-answer value,
  menu selection, finite comparator and aggregation.
- preview: diagnostic plot.

All score intervals are numerical, not statistical confidence intervals.
This is constructed policy analysis: no empirical prevalence, current
market estimate, answer probabilities or individual career advice.

For a faster diagnostic (does not independently replay new full worlds):
`Rscript verify.R DEST PANEL certificates`.
It verifies geometry, source bindings, master rule payoffs, global dual
pricing, interval arithmetic, and aggregation of reported extrema;
it is **not** a substitute for `make verify`.
