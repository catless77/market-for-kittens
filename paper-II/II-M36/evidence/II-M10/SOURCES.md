# M10 source and methodological custody

All numeric economic input is synthetic and documented in config/. The eight inherited M09 CSV primitives are copied verbatim; M09 installed payload and prepared payload SHA256SUMS were checked against one another and verified. R/design-m09.R and R/queue-m09.R are byte copies of the previous production primitives. tests/oracle-m09.R is a byte copy of the previous independent queue verifier. The six baseline files (M09 manifest, model, research note, equilibrium, planner and summary CSVs) have individual SHA-256 digests in baseline/INPUT-SHA256SUMS. No external empirical source, stakeholder transcript, personal account or Paper I estimate is used as a parameter.

Methodological context (bibliographic metadata verified 2026-12-27); these works provide context, **not numerical transport, a claimed replication or theorem premises for this constructed game**:

- Milgrom, P., & Roberts, J. (1994). Comparing Equilibria. American Economic Review 84(3), 441–459. The comparative-statics emphasis on multiple equilibria and distinguishing critical assumptions motivates comparing entire sets rather than selecting one equilibrium. We enumerate finite equilibria directly; no monotone comparative-static theorem is invoked.
- Manski, C. F. (2007). Identification for Prediction and Decision. Harvard University Press. DOI: 10.2307/j.ctv219kxm0. The distinction between assumptions and evidence motivates reporting conditional results and explicit uncertainty sets. M10's grid is constructed, not an empirically identified set.
- Albrecht, J., Gautier, P. A., & Vroman, S. (2006). Equilibrium Directed Search with Multiple Applications. Review of Economic Studies 73(4), 869–891. DOI: 10.1111/j.1467-937X.2006.00400.x. Multiple applications as a strategic search issue motivate distinguishing exposure from resource cost. M10's centralized queue is not that model.

Inherited discussion of Akerlof (1970) and Spence (1973) remains in M09 source context. No claim about present-day résumé inaccuracies or screening frequencies is made.
