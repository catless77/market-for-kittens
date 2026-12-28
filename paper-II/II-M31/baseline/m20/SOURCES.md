# M20 sources and scope

Primary project source: frozen M17, M18 and M19 model specifications,
stage-game support, code and independent reference implementations.
See baseline/m19/SOURCES.md and its inherited source records.
No new empirical evidence, labour market estimate or preference
calibration is used in M20.

Methodological context (metadata/abstract consulted 2026-12-28):

- Y. P. Aneja and K. P. K. Nair (1979), “Bicriteria Transportation
  Problem,” Management Science 25(1), 73–78.
  https://doi.org/10.1287/mnsc.25.1.73

This work provides context for parametric bicriteria optimization.
M20 independently constructs its convex-support chord bound,
fixed-world policy separation, cap-constrained robust LP and
floor certificates for the inherited career-entry process. We
do not assert an implementation of that paper's algorithm or
extract any labour-market parameters from it.
