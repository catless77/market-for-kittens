# II-M09 research note: why private and collective optima diverge

## Main result

Contraction creates a competition for *processing attention* as well as vacancies. In this constructed market, extra claims/submissions can improve individual access but reduce the number of applicants the employer can afford to assess. An applicant chooses against competitors; an employer chooses a costly screen against the aggregate composition; a planner additionally internalizes effects on other applicants. These are different problems.

The exact finite grid covers 53,760 outcome rows and 63,840 joint strategy records across both scopes. The independent oracle verified 805,248 applicant category edges (including truth-only comparisons). Counts include all ties, not probabilities.

| Scope | Market cells with a pure equilibrium | Pure equilibrium records | Distinct scenario / applicant-profile pairs |
|---|---:|---:|---:|
| Unrestricted | 12 / 12 | 28 | 16 |
| Truthful-only | 10 / 12 | 20 | 16 |

In unrestricted equilibrium, 27 of 28 regime/profile records include I, of which 22 include all eight candidates choosing I, three have six and two have five. Only one record has zero. Eleven of twelve market cells have no fully truthful unrestricted pure equilibrium; high-heavy J=2 K=26 has coexistence. These counts are not an estimated share or likelihood: regime ties and synthetic scenario construction are material. At all-enhanced profiles neutral/focus priority can be observationally identical; both remain distinct employer choices, with potentially different deviation incentives.

Every planner maximum across all 12 market cells has zero I; planner welfare is the same under both scopes. That finding is **specific to the canonical primitives**, which include low I effort cost, light-screen pass rates and retention costs. The unrestricted equilibrium-to-planner gap ranges from 2.0897 to 8.4328 normalized welfare units. This does not imply eliminating I by decree increases equilibrium welfare in every market, since enforcement and equilibrium selection are outside the model. Indeed restricting the strategy set changes the equilibria and leaves two cells without pure equilibria (low-heavy, J=1, K=20 or 26; minimum pure max regret 0.00551 and 0.01150). This is not a claim that mixed equilibria are absent.

## Contrasting regimes in one fixed market

High-heavy composition, 2 vacancies, processing budget 26. The zero-I equilibrium has one low-type withdrawal, two low-type evidence actions and all five high-type evidence actions. The all-I equilibrium has every candidate choosing I.

| Unrestricted pure equilibrium | Employer regime | Expected hires | Expected retained | Applicants' aggregate payoff | Employer payoff | Welfare |
|---|---|---:|---:|---:|---:|---:|
| All I (two tied regime records) | Light neutral/focus | 1.9946 | 1.2641 | 2.0865 | 2.7104 | 4.7970 |
| Seven E, one O | Strict focus | 1.9773 | 1.7314 | 1.8475 | 3.7781 | 5.6256 |

The all-I equilibrium is slightly higher on first-period hires (+.0173) and aggregate applicant payoff (+.2391) but loses .4673 retained hires and .8286 welfare units. No inference about a particular applicant's preference across equilibria follows from aggregates. Strict screening has a real resource cost, and the equilibrium also differs in participation and volume; these are equilibrium comparisons, not single-variable treatment effects. Neither equilibrium reaches planner welfare 8.0397. This is an existence witness of coordination and tradeoff problems, not a prediction about actual hiring.

## Externalities and controlled path

Across the unrestricted grid, 725,760 directed category/profile applicant edges are tested: 362,880 profitable, 164,924 both profitable and welfare-harming, 156,914 both profitable and employer-harming, 283,417 both profitable and harming other applicants in aggregate. Of the 99,661 profitable edges into I, 66,963 reduce model welfare. These overlapping counts describe enumeration, not frequencies or rates in any market. Even truthful extra effort/submissions can create congestion and negative spillovers; the largest constructed welfare loss among profitable edges is a low-type O→E deviation (high-heavy J=3 K=20, strict neutral): private gain +.0241, other applicants −2.1231, employer −3.0079, welfare −5.1069. This is an illustrative off-equilibrium witness, not a claim about a real person.

In the credibility path for high-heavy J=2 K=26, all eight enhanced claimants have the same weight and 16 tickets throughout. As k low-type candidates change E→I, enhanced accuracy declines from 100% to 62.5% and the high-skill share stays 62.5%. At k=0 and 1, light remains the conditional employer best response; at k=2 and 3, strict becomes the conditional best response. Neutral/focus tie for this all-enhanced path. At k=0 light/strict firm payoff 3.2638/3.1451; at k=2 3.1934/3.2667. The switch is a real calculated best-response change conditional on fixed profile counts, not a built-in prevalence penalty. Other cells show no switch along the path. This includes some cells where strict is already the conditional best at k=0. The path is not a solved transition between equilibria.

## What should the research say to a newcomer?

The model answers the analytic rather than normative question. A privately profitable inaccurate claim can exist, but only relative to the stipulated screen, skill, effort, payoff, other applicants' choices and budget. A claim's first-period placement gain is not equivalent to sustained employment or long-run value. Screening costs, verification, retention, individual liquidity, future opportunities, reputational risk, skill investment and uncertainty matter. M09 does not justify choosing false claims: it is not empirically calibrated and does not distinguish admissible real-world misrepresentation risks or practices.

An important next step (II-M10) is **structural robustness of strategic outcomes**: vary relative truthful evidence cost, queue weights, screening response, separation and retention disadvantages and employer capacity in matched cells. Map where truthful and inaccurate pure equilibria exist, allow ties/no-pure cells and compare private versus welfare frontiers. Include controls with no extra priority or intake burden, equal action costs and equal retention to isolate mechanisms. Treat mixed or dynamic equilibria as a separate task; do not pretend pure equilibrium coverage answers them. Later link to jobseeker runway, learning and adaptive stopping from M08 and ask what truthful actions are robustly beneficial under unknown market conditions.
