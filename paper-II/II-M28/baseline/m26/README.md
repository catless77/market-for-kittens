# The Market for Kittens II — II-M26

**Horizon and Recovery Sensitivity** (0.26.0-research,
2026-12-28).

Self-contained base-R research snapshot extending II-M25;
3, 4 and 5 model periods, same fixed-world support, two
explicit deterministic market tails, personal-recovery
action removal at matched cash, and predeclared pure-root
comparisons. No new empirical observations or calibration.

Read RESEARCH-NOTE.md first, then MODEL.md, SOURCES.md and
VERIFICATION-RESULTS.txt.

Run from this directory (base R, Bash, GNU/BSD make, shasum;
no extra R packages or network access):

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for all qualification gates except plot.
To generate and independently verify fresh output:

    LC_ALL=C LANG=C Rscript run.R /tmp/kittens-m26-output
    LC_ALL=C LANG=C Rscript report.R /tmp/kittens-m26-output
    LC_ALL=C LANG=C Rscript verify.R /tmp/kittens-m26-output
    LC_ALL=C LANG=C Rscript verify-report.R /tmp/kittens-m26-output

The full reference verifier reconstructs normalized public
histories, validates saved restricted master primal/dual and
global pricing, and replays every fixed trajectory for every
new round. Allow several minutes. Reference code does not
invoke the production optimizer, graph or grouped polynomial
evaluator. The separate report verifier independently checks
derived thresholds, contrasts, cutoffs, class comparisons,
adaptive schedule and original-trajectory tail audit.

Outputs:
- design/focus_design/regimes/coverage/tree: design scope
  and new public history counts.
- feasibility/risk_rules/warm_seed: risk floor and exact
  prior master seed membership for new contexts.
- queries/rounds/master/support/rules/dual/first_actions/
  separation: all numerical support certificates; separation
  includes E,D,U and witness X (terminal distress), R (ever
  recovery use), each extremized over full fixed worlds.
- anchors/frontiers/adaptive/refinement: flex support,
  preserved M25 lineage, nonuniform refinement/threshold.
- pure_focus/focus_summary: two designated decisions,
  entire pure first-action classes versus flex.
- outcomes/horizon_summary/liquidity_cutoffs/contrasts/
  recovery_comparison/tail_audit: independently checked
  research tables. Inherited H4 X,R and witness-root fields
  are explicitly missing, not reconstructed.
- preview: descriptive plot of modeled sensitivity.

All results are conditional finite-model comparisons.
The fifth period is a constructed continuation, not a
forecast. No continuous cash cutoff, universal optimal
entry rule, or empirical recommendation to fabricate
credentials is identified. SHA256SUMS seals the payload.
