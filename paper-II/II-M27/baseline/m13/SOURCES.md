# Sources

**Inputs:** no new empirical observations. M12 and its included M11/M10/M08 materials are the sole inputs; source manifest copied under baseline/m12/SHA256SUMS. M12 prepared and installed manifests and all payload checksums matched at entry. Installed M12 was untracked at entry; Git HEAD b09c6ad (M11). No change to that repository by II-M13.

**Methodological context:**

- Rasouli, M., & Saghafian, S. (2018). Robust Partially Observable Markov Decision Processes. Harvard Kennedy School Faculty Research Working Paper RWP18-027, September 2018. https://www.hks.harvard.edu/publications/robust-partially-observable-markov-decision-processes . Motivation for decision-making under uncertain transition probabilities with imperfect observations. M13 uses a particular finite persistent-hidden-parameter ambiguity set, not a claim to implement that paper's general robust dynamic programming formulation.
- Rigter, M., Lacerda, B., & Hawes, N. (2021). Minimax Regret Optimisation for Robust Planning in Uncertain Markov Decision Processes. *Proceedings of the AAAI Conference on Artificial Intelligence*, 35(13), 11930–11938. DOI: 10.1609/AAAI.V35I13.17417. Context for minimax regret and distinctions in uncertainty structure; M13 instead solves finite full-observation-history policy column generation with persistent coupled parameters.
- Smallwood, R. D., & Sondik, E. J. (1973). The optimal control of partially observable Markov processes over a finite horizon. *Operations Research*, 21(5), 1071–1088. DOI: 10.1287/opre.21.5.1071. Inherited finite-horizon partial-observation foundation.
- Dominitz, J., & Manski, C. F. (2024). Comprehensive OOS Evaluation of Predictive Algorithms with Statistical Decision Theory. NBER Working Paper 32269. https://www.nber.org/papers/w32269 . Inherited ambiguity/minimax regret context.

These publications motivate the methodology. None provides parameter calibration or evidence about Russian IT recruiting, a specific platform, or actual individual career outcomes.
