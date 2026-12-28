# The Market for Kittens II — II-M25
## Liquidity thresholds and adaptive strategy-frontier refinement

Version 0.25.0-research · 2026-12-28 · Kedi Nekovič (project attribution)

### 1. Design and estimand

M25 expands M24's endpoint liquidity design from {2,6} to
{2,3,4,5,6} initial cash tokens. Tokens are model units, not months
of runway or a currency amount. All other focal parameters are
held fixed: constructed J3 low-heavy contraction scenario
(low_heavy_J3_B26), four periods, five vacancy trajectories,
outside reward .18, train cost 2 tokens, bridge net +1 token,
bridge reward .12, and probability of ever experiencing distress
at most .10. Initial skill is low, portfolio is not ready.
The background market and competition are inherited, not
re-equilibrated in this focal-person exercise.

The nominal support contains r000; the hidden joint support
contains all eight Cartesian stress regimes (hire multipliers
{1,.65}, retention {1,.8}, training success {1,.6}). Each contains
307,188 fixed worlds (1,080 finite protocol and 306,108 closure
trajectories). The joint union thus contains 2,457,504 worlds.
There is no distribution on worlds. A latent world and its
persistent stress label remain fixed throughout a policy;
neither is observed by the applicant. No new empirical values,
feedback coefficients, or known-world regret oracle enter M25.

First-action classes are basic (truthful application), train
(skill training), build (genuine portfolio), bridge (alternative
work), wait, stop (absorbing exit). Each pure root class admits
any subsequent adaptive truthful history rule and any lottery
over such rules with the same root. Flex permits root mixing
also. Evidence applications are later options when genuine
portfolio readiness permits. The 70 designated cases are
5 liquidity levels × 2 supports × 7 classes including flex.

For pi a lottery drawn before observations with public-history
recourse, define E(pi)=min_v E_v(pi), U(pi)=min_v U_v(pi),
D(pi)=max_v D_v(pi). E_v is terminal career employment, U_v
is discounted flow and terminal utility, D_v is the binary
ever-distressed expectation. These extrema may occur in
different worlds. For normalized employment weight w in [0,1],
maximize

    V_k(w) = sup_{pi in k, D(pi)<=.10} [w E(pi)+(1-w) U(pi)].

For finite lambda >= 0, w=lambda/(1+lambda); w=1 is employment
only. Equivalently optimize U+lambda E when lambda is finite.
The pure-family optimum is max over feasible pure class V_k;
the flexible family allows all truthful policies. This is
a worst-world counterpart, not average expected welfare.

### 2. Feasibility and inherited custody

The risk proof precedes optimization in all 70 cases. From
the universal public tree, the minimum binary terminal distress
indicator over the class subtree bounds the minimax distress
below. A replayed history rule with maximal reachable leaf
indicator equal to that lower bound certifies exact feasibility.
The full tree is compared for each included regime, using the
inherited positive-branch property. For flex the subtree is the
whole tree. Training first at cash 2 exhausts two tokens;
the next compulsory default enters distress on every path.
It has minimax distress 1 in both supports and is excluded;
every other case, including train first at cash 3–6, has an
explicit zero-distress witness. This is not a claim that the
employment-maximizing policy in each case has zero distress.

Prespecified base weights are 0, .75, 6/7, 1
(lambda 0, 3, 6, infinity). There are 272 feasible base
support rows: 104 inherited exactly from manifest-bound M24
cash 2 and 6 certificates; 24 analytical stop supports at
the new liquidity levels; 144 newly optimized numerical
supports. Infeasible cases have no support row.
Stop has E=D=0, U=S=.525793125 throughout this design.

Every new numerical query begins with the shared ordered master
of actual worlds: union of worlds in the recorded M24 restricted
masters for the same support at cash 2 and 6, re-materialized
at each cash state. Admissions continue across classes and
queries within the same cash/support pair, never across different
pairs. The restricted-world LP has upper certificate from the
exact deterministic full-history pricing problem; the candidate's
replay over every fixed world supplies a lower certificate if
the distress cap is met. Worst violating E, D and U worlds
are admitted, with cap 30 rounds. Numeric closure width 2e-7;
the reported gap is actual, not assumed. No deletion/sampling
of worlds is used for separation.

### 3. Continuous preference bounds

Each feasible witness i supplies the affine lower line

    l_i(w) = U_i + (E_i-U_i) w.

The maximum over all its class witness lines is a lower bound.
V_k is convex as the supremum of affine functions. Adjacent
support upper bounds at nonuniform weights give an upper chord.
For the pure-family lower use the max over all feasible pure
witnesses, for its upper use the maximum of the individual
class chords. For flex use flex lines and chords. The largest
continuous width of either family is computed by evaluating
each upper segment at its endpoints and at all pairwise
lower-line crossings inside it. Between crossings the width
against each chord is affine; the maximum is attained in
this finite candidate set. This establishes a continuous
preference certificate, not a sampled-grid assertion. It
does not bound the width of every inferior individual class
by the family target.

### 4. Material participation and adaptive query schedule

The decision target is material advantage over absorbing exit:
U+lambda E > S+delta, delta=.001. Not a monetary or statistically
significant difference. E is nonnegative, so the optimum unscaled
objective is nondecreasing in lambda. Let tau be the infimum
finite lambda with material advantage, or infinity if none.
Each finite upper support and the employment-only upper e
give a lower bound on tau via Lipschitz slope e; upper-chord
crossings in lambda give additional lower bounds. Witness
lines give upper bounds via (S+delta-U_i)/E_i for E_i>0,
or zero if a witness already exceeds S+delta at lambda zero.
Use the maximum lower and minimum upper bounds. For nominal
flex at cash 2,4,6, intersect the matching M22 base full-path
threshold bounds (identical model and personal coordinates).
No M22 threshold information is imported to other cases.
Bounds are infimum bounds, not a claim that strict advantage
holds at an endpoint.

The per-context adaptive design is deterministic and bounded:

1. While the flexible tau bracket is finite and wider than .05,
   query its midpoint in lambda, at most three times.
2. While the larger pure/flex family envelope width exceeds
   .003 in normalized objective, query the selected root class
   or flex at the maximum-gap weight, at most four times.
3. Recompute the final bracket and envelopes with all supports.
   Preserve both the threshold-phase stopping status and
   final threshold (frontier queries can further narrow it).
   Never imply a target is met when its certified width exceeds it.

All chosen weights, selected segments, phase order and before/
after bounds are recorded. The independent report verifies
that an envelope query achieves the global max gap (equivalent
ties acceptable), checks exact midpoint queries, and tests
phase cap and stopping conditions. It re-derives gap bounds
using affine slopes/intercepts rather than importing production.

### 5. Conditional strategy conclusions

For every ordered pair A,B (B a pure root class, A pure or flex),
partition the full normalized weight domain by segments of B.
Certify A superior where one of A's witness lines exceeds the
upper chord of B by >1e-6 in normalized objective. Report
open intervals only; endpoint equality is not claimed. A
pure class is uniquely certified best of pure roots when it
beats all other feasible pure roots. A flex strict region
requires superiority to every feasible pure root. Unresolved
does not mean equal. Width is Lebesgue length on normalized
weight w, NOT fraction of people, probability, or uniform
length in lambda. Very small numerical cells <=1e-13 are
omitted; independent CSV correspondence is checked at 1e-10
for endpoints, with explicit checks of substantive open cells.

At lambda 0,3,6, report material/within tolerance/unresolved/
infeasible by class and liquidity. The smallest tested
feasible/possibly material/certified material cash is a
finite-grid summary, not a continuous-liquidity threshold or
a proof of monotonicity. At w=1 report guaranteed E of both
pure and flex and eligible pure roots. "Eligible" uses the
1e-6 margin: not excluded by certified intervals, not a
claim of exact equal optima. These outputs concern truthful
strategies in the constructed support only. No causal effect
of training, deception, liquidity interventions, or real-world
runway requirement is identified. No guidance on what to
fabricate is supplied.

### 6. Verification and limitations

Independent normalized history replay/pricing and full-world
union enumeration are separate from optimization. Independent
report verifies inherited supports, risk/feasibility scope,
new supports, adaptive schedule, all ordered pair intervals,
ranking partitions, finite-grid cutoffs and thresholds. Semantic
mutants and fresh byte-for-byte regeneration accompany the
bundle. See VERIFICATION-RESULTS.txt for actual gates.
Floating-point LP/affine arithmetic and a finite model are
not a mathematically exact proof about unmodeled states or
statistical intervals. M25 neither solves endogenous
market entry nor validates transition multipliers empirically.
