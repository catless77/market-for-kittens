# Provenance

Date: 2026-12-27. No new empirical observations enter the model.

- Local installed II-M02 module at paper-II/II-M02 in market-for-kittens: module SHA256SUMS verified before copying. baseline/m02-core.R, m02-expected-strata.csv and m02-expected-market.csv are exact copies from installed R/core.R, expected/strata.csv and expected/market.csv respectively. The M01 model, funnel and payoffs are exact copies of M02's frozen inputs. baseline/INPUT-SHA256SUMS independently binds these six files. The M02 bridge replays the prior allocations; M03 is not calibrated to the M02 numerical results.
- All new config/ parameters, including conditional competence, signal likelihoods, test properties, payoff losses, retention, priority map, fixed and adaptive composition regimes, and market capacities are author-constructed numerical witnesses. The M01 opportunity and candidate-payoff fixtures remain constructed as well.
- No Paper I data, employer survey or stakeholder transcript supplies numerical parameters.

## Methodological orientation (not quantitative inputs)

1. Michael Spence (1973), “Job Market Signaling,” QJE 87(3), 355–374, DOI 10.2307/1882010. https://ideas.repec.org/a/oup/qjecon/v87y1973i3p355-374..html — motivates the separation of observable signals from latent characteristics. M03 neither solves Spence's signaling equilibrium nor estimates signaling returns.
2. Joseph G. Altonji and Charles R. Pierret (2001), “Employer Learning and Statistical Discrimination,” QJE 116(1), 313–350. Working paper: https://www.nber.org/papers/w6279 (1997), DOI 10.3386/w6279. Motivation for employer reliance on observable information when underlying productivity is uncertain. M03 does not estimate learning rates or model learning trajectories.
3. The Bayes decision and expected value of sample information formulas in MODEL.md are directly derived by comparing the 16 deterministic contingent actions with the two no-test actions. No numerical values are transported from these references.

The theoretical and empirical literature motivates the questions, not the numerical assumptions. Live source-index checks 2026-12-27 for 1–2; this is a methodological work-in-progress, not a full literature review or empirical survey.
