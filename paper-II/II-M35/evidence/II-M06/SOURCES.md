# II-M06 provenance and methodological orientation

2026-12-27. No new empirical observations enter the model.

- Installed II-M05 at paper-II/II-M05, repository HEAD 6c27030 (manifest verified on inspection). baseline/m05-events.csv and m05-evaluation.csv exactly copy II-M05 expected/events.csv and expected/evaluation.csv; m05-liquidity.csv, m05-world-pairs.csv, m05-mandates.csv copy corresponding II-M05 config files. m04-general.csv and m04-terminal.csv copy the frozen II-M05 baseline snapshots. INPUT-SHA256SUMS binds the seven inputs. The M05 source and Paper I are not edited.
- The eight scenario cells, three intervals, five mandates (four inherited plus unconstrained), mixture control class and robust objective are design choices. All other numerical inputs remain inherited synthetic assumptions. No Paper I survey, platform claim or stakeholder transcript supplies numerical parameters.

## Methodological reference (not calibration)

Eitan Altman (1999), *Constrained Markov Decision Processes*, Chapman & Hall/CRC. ISBN: 9780849303821. The occupation-measure/linear-program approach is the methodological precedent; M06 supplies a specialized finite-horizon fixed-hidden-world conditional-vector derivation and independent pricing checks. Author overview: https://www-sop.inria.fr/members/Eitan.Altman/mdp1.html ; publisher: https://www.routledge.com/Constrained-Markov-Decision-Processes-1st-Edition/Altman-Stidham-Jr-Scarsini-Shaked/p/book/9780849303821 .

See II-M05 SOURCES.md for Smallwood–Sondik and Chetty as motivation for belief-state control and liquidity constraints. These references do not validate or calibrate the scenario inputs.
