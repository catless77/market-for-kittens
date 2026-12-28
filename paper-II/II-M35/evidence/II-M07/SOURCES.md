# II-M07 provenance and methodological orientation

2026-12-27. No new empirical observations enter the model.

- Installed II-M06 at paper-II/II-M06, repository HEAD 41673b4 (manifest verified on inspection, no modification). Five baseline CSV files are exact copies from II-M06 baseline/ (m04-general, m04-terminal, m05-events, m05-liquidity, m05-world-pairs). m06-core.R copies II-M06 R/core.R verbatim; M07 uses only its general input helpers and small-row LP solver. m06-cases.csv and m06-solutions.csv copy the matching M06 config/ and expected/ files. The eight snapshots are bound by INPUT-SHA256SUMS.
- The base structural world exactly retains M05 joint event probabilities. All adverse multipliers, known search expense, recovery availability/likelihood/grant/loss, four prior polytopes and runway grid are new constructed design choices. The M04/M05 synthetic transition, reward and resource assumptions remain inherited. No Paper I survey, platform claim or stakeholder transcript supplies numerical parameters.

## Methodological orientation (not calibration)

1. Jean-François Raskin and Ocan Sankur (2014), “Multiple-Environment Markov Decision Processes.” https://arxiv.org/abs/1405.4733 — finite family of unknown but persistent environments; motivates treating both market world and structural bundle as hidden fixed state. M07 derives its finite-horizon four-world conditional-vector LP explicitly; no transfer of the paper's theorem claims beyond that motivation.
2. Eitan Altman (1999), *Constrained Markov Decision Processes*. Chapman & Hall/CRC. ISBN 9780849303821. https://www-sop.inria.fr/members/Eitan.Altman/mdp1.html — occupation measures and constrained decision control methodological precedent, inherited from M06.
3. Raj Chetty (2008), “Moral Hazard vs. Liquidity and Optimal Unemployment Insurance.” NBER working paper 13967. DOI 10.3386/w13967. https://www.nber.org/papers/w13967 — motivates modeling liquidity separately from incentive effects. No empirical magnitudes, tax/benefit recommendations, or causal claims from that paper enter the model.

Source index checks 2026-12-27. References motivate the extension only; this is not a new empirical literature review or calibration.
