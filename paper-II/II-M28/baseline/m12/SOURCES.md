# Sources

**Data:** no new observation or empirical input. M11 and its frozen M10/M08 materials are the sole inputs; source manifest is copied under baseline/m11/SHA256SUMS. The installed M11 and prepared M11 manifests and all payload checksums matched at entry. The installed M11 directory was untracked at entry; predecessor Git HEAD was 1c6cd3e (M10). Nothing in that working tree was changed by this milestone.

**Methodological context:**

- Saltelli, A., & Annoni, P. (2010). How to avoid a perfunctory sensitivity analysis. *Environmental Modelling & Software*, 25(12), 1508–1517. DOI: 10.1016/j.envsoft.2010.04.012. Motivates crossed-factor analysis rather than relying solely on one-factor-at-a-time exercises.
- Lempert, R. J. (2019). Robust Decision Making (RDM). In *Decision Making under Deep Uncertainty*, 23–51. DOI: 10.1007/978-3-030-05252-2_2. Motivates structured scenario stress tests and explicit vulnerability conditions rather than treating scenarios as forecasts.
- Smallwood, R. D., & Sondik, E. J. (1973). The optimal control of partially observable Markov processes over a finite horizon. *Operations Research*, 21(5), 1071–1088. DOI: 10.1287/opre.21.5.1071. Inherited decision-theoretic foundation (see M11 SOURCES).
- Dominitz, J., & Manski, C. F. (2024). Comprehensive OOS Evaluation of Predictive Algorithms with Statistical Decision Theory. NBER Working Paper 32269. https://www.nber.org/papers/w32269 . Inherited context for ambiguity and minimax regret, not a sector-specific dataset.

These sources are methodological references, not calibration or confirmation of any choice in the constructed parameter grid. The design is a finite factorial plus targeted sensitivity exercises, not a full probabilistic global sensitivity analysis or a complete implementation of RDM.
