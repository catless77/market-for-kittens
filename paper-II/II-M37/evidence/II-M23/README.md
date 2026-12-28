# The Market for Kittens II — II-M23

Executable R research milestone: **Joint transition uncertainty and
strategy dominance** (0.23.0-research, 2026-12-28).

Read MODEL.md (assumptions, certificate and definitions),
RESEARCH-NOTE.md (results), and SOURCES.md (provenance). This package
uses base R, the manifest-bound M22 baseline subset, and no new packages
or network during execution.

    make baseline
    make test
    make verify
    make mutants
    make reproduce
    make qualify
    make plot

The independent reference expands every permitted closure trajectory,
verifies the sparse master dual by normalized-history global pricing,
and independently forward-replays each candidate and transferred
witness under each fixed transition regime. The clean reproduction
compares 19 expected CSVs byte-for-byte; the PNG is descriptive, not
a numerical oracle. Qualification may take several minutes.

Output tables:

- design, regimes, coverage: prespecified scope and exact world counts.
- rounds, queries, master, support, rules, dual, first_actions,
  separation: full support-query witnesses, restricted-master duals,
  exact full-world extrema and actual admitted adverse worlds.
- nominal_correspondence: identical-support M22 anchor cross-check.
- transfer, union_transfer, witness_first_actions: fixed nominated
  policies' performance and first action probabilities.
- paired, dominance: paired worldwise ranges over each shock and union;
  comparisons of witnesses only.
- information: conditional-vs-joint support optimum intervals
  and normalized exit score; not expected value of information.
- thresholds: continuous material-preference threshold brackets
  (delta=.001) from the three anchors per case.

M23 is conditional on a constructed four-period J3 market; only the
tagged newcomer transitions are perturbed, not background equilibria.
No new empirical data, regret ceilings or claims outside the 8 finite
stress regimes. Focal applications stay truthful. Earlier M22
results and sharper nominal threshold brackets are preserved.
