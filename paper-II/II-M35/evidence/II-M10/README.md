# The Market for Kittens II
## Optimal Career Entry Strategies under Labour Market Contraction and Information Asymmetry

**II-M10 — Structural Robustness and Strategic Equilibrium Frontiers; v0.10.0, 2026-12-27.**

A sensitivity and comparative-statics extension of the **constructed, finite** M09 market game. The analytic question is when truthful representation becomes privately stable, how alternative screening designs change pure equilibria, and whether M09's central findings survive changes to assumed retention consequences. No empirical calibration or real-world deception recommendation is implied.

    make qualify   # frozen baseline, core, independent exhaustive audit, mutants, byte reproduction
    make run       # all nine CSV tables in results/
    make plot      # optional reproducible PNG from expected outputs

Base R and Make only. Run from this directory. The full qualification uses an independent forward-prefix screening oracle, evaluates 2,234,400 profile/regime candidates and 28,183,680 applicant affine edges across both scopes, and directly checks all four sampled costs. Allow a few minutes. The continuous cost frontiers are finite affine interval intersections in floating arithmetic, with explicit boundary precision and no interpolation over the other structural axes.

| Path | Purpose |
|---|---|
| MODEL.md | Parameters, affine inequalities, planner, event partitions, robustness and comparisons |
| RESEARCH-NOTE.md | Main conditional findings, reversals, contraction pattern, interpretation and limitations |
| SOURCES.md | Source custody and methodological context |
| baseline/ | Frozen M09 manifest, model, research note and three canonical result tables; separate input digests |
| config/ | Frozen M09 primitives and additional 7 structural designs, 5 retention severities, continuous cost domain, 4 reporting samples |
| R/design-m09.R, R/queue-m09.R | Unmodified frozen M09 numerical primitives |
| R/design.R, R/frontier.R | Structural interventions, queue reutilization, affine interval solver, partitions, matched comparisons |
| expected/profiles.csv | 2,240 count vectors |
| expected/scenarios.csv | 12 original market scenarios |
| expected/equilibria.csv | 11,245 joint pure-equilibrium intervals across 840 scope-blocks |
| expected/planner.csv | 5,064 centralized welfare-maximizing intervals, including ties |
| expected/segments.csv | 31,778 alternating point/open cells: equilibrium and planner classifications |
| expected/samples.csv | 3,360 pointwise summaries (4 report costs in each scope-block) |
| expected/robust.csv | 3,218 unrestricted per-market point/open cells; number of the 35 tested structural conditions having each equilibrium property |
| expected/frontiers.csv | 12 per-market initial connected truthful-only regions and total open-cell lengths |
| expected/contrasts.csv | 240 matched summaries of changes versus baseline across the 12 markets |
| verify.R, tests/reference.R, tests/oracle-m09.R | Independent forward-prefix screening, direct common-unit resource accounting, separate count/edge enumeration, two-point affine slope checks, independent root intersection/event sweep and M09 baseline correspondence |
| tests/test-core.R, tests/test-mutants.R | 1,613 core checks, 39 diagnostic-specific output corruptions |
| plot.R, preview/ | Reproducible figure |
| VERIFICATION-RESULTS.txt, SHA256SUMS | Execution receipt and delivered content digests |

At the original M09 point (baseline world, retention scale 1, truthful evidence cost .22), equilibrium, planner, and summary identities and common numerical fields reproduce the frozen M09 outputs.

**Reading intervals:** lo and hi include endpoints (subject to 1e-9 payoff tolerance; reported coordinates snapped at 1e-10). Segment records alternate closed points (lo=hi) and open intervals (lo<hi); do not interpolate or assign frequencies to them. Point classifications matter, including ties. Frontier prefix_end_included is explicit. No pure equilibrium is distinct from a truthful-only equilibrium. A mixed equilibrium is not computed. A planner interval admits joint choices that may violate private incentives.

Try another parameterization by copying config/; use valid M09 domains, retain the all-zero baseline world, unique common light screening time/cost, a nonnegative ordered retention-scale grid with valid conditional retention probabilities, increasing sample costs inside the domain, and cost-domain endpoints on the 1e-10 reporting grid. Keep the four action categories and two types. The canonical independent verify and frozen-M09 comparison are for the unmodified benchmark. A third CLI arg selects one scenario for development smoke; its outputs do not qualify the full benchmark.

    cp -R config config-experiment
    Rscript --vanilla run.R results-experiment config-experiment
    Rscript --vanilla run.R results-smoke config high_heavy_J2_B26

Installation destination: paper-II/II-M10/. M09 and prior milestones are unchanged.
