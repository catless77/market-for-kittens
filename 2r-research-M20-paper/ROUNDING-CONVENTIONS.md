# Display conventions and historical CSVs

Current M19: P05 first-item labels are a binary pair, not two independent single-share estimates. `p05_display19.csv` lists all compatible denominators under independent half-up nearest, truncation of yes with no computed as its complement, and independent truncation of both (NA = no compatible denominator). The original M16/M17 calculators' historical P05 row called truncation means truncating the affirmative share alone; its use in the current envelope is conditional on the complement display procedure. Their numerical outputs are unchanged.

For P06's four distinct categories, `category_rounding17.csv` is historical: nearest = half-up and truncation = independent category truncation. M19's `p06_ties19.csv` explicitly includes half-up, half-even, half-down and independent truncation at both item sizes. A count of solutions refers to feasible integer allocations, not evidence concerning the actual base or tie rule.

The M19 finite-frame CSV gives exact realized-count bounds for each feasible frame under two display premises. Do not mix the continuous-moment endpoint with the realized-count minimum. The new claim values are conditional, not estimated populations.

M20 retains the two-procedure main envelope unchanged. A separately labeled optional third compatible procedure truncates no to 33.8% and derives yes as its complement; it expands the union to 4257–4269. The supplementary reverse-order finite-frame and continuous checks do not replace M19 outputs. C10's 54% is only an additional restriction if separately displayed for the same non-never count, same base, same rule, and exhaustive unweighted categories.
