# The Market for Kittens II — II-M29

**Policy Implementability and the Cost of Randomization**
(v0.29.0-research, 2026-12-28).

Self-contained base-R continuation of II-M28. Restrict its minimax
preference-sacrifice objective to deterministic public-history
policies. Globally bound the optimum by masked branch-and-price and
independently replay feasible pure witnesses on the complete fixed
support. Compare exact or bounded deterministic results against
M28's mixed optimum and its finite pure constituents.

Read MODEL.md, RESEARCH-NOTE.md, SOURCES.md and VERIFICATION-RESULTS.txt.

Run from this directory (base R, Bash, GNU/BSD make, shasum;
no extra R packages or network access):

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make plot

Or `make qualify` for all gates except plotting. Fresh computation:

    LC_ALL=C LANG=C bash run-panels.sh /tmp/kittens-m29-output
    LC_ALL=C LANG=C Rscript report.R /tmp/kittens-m29-output
    LC_ALL=C LANG=C bash verify-panels.sh /tmp/kittens-m29-output

Sequential solve: `Rscript run.R DEST`. Panel and single-context
filters: `Rscript run.R DEST prefix3 d01`; independent verification
of a complete panel shard uses `Rscript verify.R DEST PANEL shard`.
Parallel solving requires sufficient memory; each selected
deterministic policy replay in a joint context evaluates all
2,457,504 fixed worlds. Allow substantial compute time.

Outputs:

- design, preference_design, anchors, budget, coverage, regimes,
  master, tree: inherited experiment, exact fixed world subset
  and predeclared 15-node/60-price and replay budgets.
- prior_constituents, policy_catalog, policy_rules: exact pure
  M28 witnesses and all priced reachable deterministic policies.
- nodes, node_support, node_dual: complete branch tree, including
  explicit open leaves; independent global pricing and leaf-cover
  lower-bound certificates.
- full_evaluation, separation: selected single-rule replays and
  exact full fixed-world metric extrema per regime.
- candidate_screen, queries: finite comparator and global
  deterministic intervals, randomization costs, and witness rules.
- outcomes, summary, preference_expansion, complexity,
  cross_preference: independently checked reports.
- preview: diagnostic chart of certified cost intervals.

Any BOUNDED result is explicitly unresolved numerically, not a
global optimum point estimate. The question is conditional on the
same modeled preference scale, worlds and admissible truthful
strategies, not empirical career advice. SHA256SUMS seals the package.
