# II-M28 source and provenance note

All numerical starting information is inherited from the verified M27
snapshot (frozen manifest in baseline/m27/SHA256SUMS). The selected
M27 artifacts include every vertex benchmark interval, every prior
master-world membership, and prior full-policy witness rules and
mixture weights. M28 changes the objective and certificate, not the
market, strategy set or world calibration. Its preference polytopes and
utility scale are constructed analytical restrictions.

Methodological context consulted 2026-12-28:

- Wang, T. and Boutilier, C. (2003). Incremental Utility
  Elicitation with the Minimax Regret Decision Criterion.
  Proceedings of IJCAI 2003. https://ijcai.org/proceedings/2003/46
  Motivates worst-case regret under incomplete preference information.
  This paper's formulation compares robust metric guarantees and uses
  no utility-elicitation data from that work.

- Boutilier, C. (2013). Computational Decision Support: Regret-Based
  Models for Optimization and Preference Elicitation.
  https://oup.silverchair-cdn.com/book-minimal/12089/chapter-minimal/161460324
  Methodological context for regret-based optimization. No parameter,
  empirical distribution or policy is transported from the work.

The vertex reduction follows directly from convexity (see MODEL.md).
M27's cited multistate and duration-dependence context remains in
baseline/m27/SOURCES.md. No observed labour-market or survey data
are added. No human peer-review status is claimed; Paper I's existing
provenance and identification limitations carry forward.
