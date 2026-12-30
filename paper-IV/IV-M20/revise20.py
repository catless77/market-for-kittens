"""Deterministic revision of the confirmed M19.1 manuscript."""
from pathlib import Path
import re,sys
H=Path(__file__).resolve().parent
s=(H/'inputs/m19.1/paper.tex').read_text()
def replace(a,b):
    global s
    if s.count(a)!=1:raise ValueError(('revision anchor',a[:100],s.count(a)))
    s=s.replace(a,b)
replace('market-for-kittens-IV-M19.1-release','market-for-kittens-IV-M20-candidate')
replace(r'\input{generated/metrics.tex}',r'\input{generated/metrics.tex}'+'\n'+r'\input{generated/metrics20.tex}')
replace(r'v0.19.1 \quad Conditional methodological working paper',r'v0.20.0-candidate \quad Conditional methodological working paper')
replace(r'\textbf{Status:} separate computational re-review recommended circulation as a conditional working paper; author declarations confirmed; not empirically calibrated.',r'\textbf{Status:} revised methodological working paper; previous author declarations retained; new sensitivity results internally qualified, not externally refereed; not empirically calibrated.')
abstract=r"""
We study two related but distinct constructed models: fixed career rules under asymmetric information, and a two-worker contracting game with conditional weak pure responses. In the first, inaccurate claims increase entry in the stipulated application kernels, but their effects on discounted utility and skill depend on subsequent paths. In the second, employers choose contracts under robust cooperation, safety and participation constraints. We distinguish physical feasibility, distribution of surplus and private institutional selection.

Continuous team-rate choice reduces a coarse-menu trade-off substantially, but simultaneous 99 percent retention of both benchmark suprema remains impossible in the certified cases. Delivery uncertainty separates basic cooperation from retention of contractual financial floors. Admission to a welfare-conditioned signed-transfer program changes private selection: at the 99 percent welfare gate, 594 of 1,260 constructed decisions certify strict adoption, 660 are welfare-infeasible even with participation relaxed, and six have eligible but privately dominated alternatives. Strict improvement over the legacy optimum requires worker contributions in this particular idealized menu.

Sensitivity to profitability margins, the welfare gate and delivery error establishes substantial, but not universal, robustness of these findings. Continuous verification-cost brackets distinguish demonstrated feasibility from exclusion; unqualified cases remain open. The key contribution is a bounded method for separating feasibility, distribution and selection under rational response uncertainty, not a population estimate, a prescription for employment fees, or a unified dynamic equilibrium of the full career market.
""".strip()
s=re.sub(r'(?s)(\\begin\{abstract\}\n).*?(\n\\end\{abstract\})',lambda m:m[1]+abstract+m[2],s,count=1)
start=r'There are two distinct levels of analysis.'
end=r'We use competition for relative rewards and endogenous institutional comparison in the specified two-worker environment.'
a=s.index(start);b=s.index(end,a)+len(end)
s=s[:a]+r"""There are two distinct levels of analysis. The career experiments are controlled fixed-policy comparisons, not equilibrium results. The contracting game then resets to truthful entry and single primary employment, introducing endogenous choice among four fixed interaction rules. The two parts share state and payoff accounting but are not one joint strategic game: fabrication, multiple commitment and delegation are not choice variables in the contract optimization. There is no market-clearing or economy-wide equilibrium. We arrange the results around the three economic restrictions on institutional selection: physical feasibility, distributional participation and employer choice, with exact response geometry providing the bridge from feasible contracts to exclusions. The technical appendix identifies all numerical designs and reference-selection rules; the evidence map links the experiments to archived selectors."""+s[b:]
replace('The economics distinction', 'The economics distinction') if False else None
replace(r'These sources motivate the model\'s distinctions' if False else "These sources motivate the model's distinctions",r"""The contribution also differs from the calibrated dynamic-contract approach of Chassang \cite{chassang}, which uses benchmarks to establish robust incentives under a richer uncertain return process. Our conditional pure-rule problem has a fixed state-law bank and certifies exact admissibility or exclusion for an announced menu, rather than contracting dynamically against an unknown return law. Dranove and Jin \cite{dranovejin} review incentives to disclose and the reliability of certifiers; this is precisely where our perfect, exogenously priced gate is an idealization. Akerlof and Katz \cite{akerlof} analyze contingent forfeiture and employment fees. Our common transfer is not forfeited after misconduct and cannot change worker deviations. It relaxes a distribution constraint rather than serving as a disciplinary bond.

These sources motivate the model's distinctions""")
replace(r'Table~\ref{tab:entry} compares fixed policies in the initial constructed worlds.',r'Table~\ref{tab:entry} compares fixed policies in the initial, single-application constructed worlds. There is no reapplication after rejection or separation: the worker stops and enters absorbing fallback. Table~\ref{tab:reentry}, in contrast, is a different state machine with repeated search, entry, bridge work and possible re-entry; its C/H9 values must not be compared numerically with the single-application C/H9 differences as if the path laws were identical.')
replace('Repeated search separates inaccurate claims from hidden effort.', 'Repeated search separates inaccurate claims from hidden effort. In this experiment a one-off inaccurate rule permits a single initial inaccurate application; a one-off hidden-action rule permits a single hidden work slot; subsequent actions follow the specified ordinary rule. The same starting cohort is used throughout.')
replace('IV-M01 reconstructs one selected Paper II-M38 truthful reference policy and its five archived branches from an independently specified queue and event calculation;', 'The single-application model reconstructs the named nominal w001 low/basic hiring and flag kernel and its five archived truthful Paper II-M38 branches from an independently specified queue and event calculation. This is a deliberately selected verification anchor, not an asserted optimum or a representative policy sample;')
replace(r'At \emph{each} positive radius,',r'At each of these three original positive radii,')
replace(r'at each positive radius (\M{pubDirectViolations}',r'at each of the three original positive radii (\M{pubDirectViolations}')
replace(r'\claim{C14}'+'\n\nIV-M15 introduces a menu',r"""\claim{C14}

To distinguish sensitivity near precise delivery from the three larger error radii, hold all 165 nominal contracts fixed and re-evaluate the exact bilateral weak-response and financial predicates at $\delta=10^{-5}$ and $10^{-4}$. Table~\ref{tab:delivery20} uses the original denominators, including the 120 contracts with a positive secondary floor. Even these two very small positive radii show substantial deterioration. The additional tests retain every tied weak pure profile, and distinguish failure of universal cooperation and financial participation from failure of an earlier secondary floor. They do not establish a mathematical discontinuity at zero: the tests are finite positive radii, and exactly \M{nominalFirmBinding} of the 60 exact-delivery joint-objective contracts with a positive firm floor bind that floor at zero in the exported rational witnesses. The new results are fixed-contract stress, not smaller-radius reoptimized frontiers.\claim{C22}
\input{generated/delivery-table.tex}

The reliability-choice experiment introduces a menu""")
# Exact theorem for continuously priced verification and threshold sensitivities.
replace(r'\section{Discussion, boundaries and conclusion}',r"""
\section{Sensitivity and continuous verification-cost boundaries}
\label{sec:sensitivity}
The 99 percent requirement is a normative screening choice, not a confidence level or an empirically estimated social objective. We therefore vary the gate $G_\alpha=\alpha J_U$ over $\alpha\in\{.95,.975,.99,.995,1\}$, holding the original reference suprema and the two worker guarantees fixed. At $\alpha=1$ the requirement is the conservative upper benchmark itself, not proof that the unknown exact optimum has been attained. The six required firm separation margins range from $10^{-6}$ to $.01$. Keep all physical terms, payoff moments, reference envelopes, verification costs and response tests unchanged. These are ex post referee-response sensitivities on a specified finite design, not model selection by the observed outcomes.

\begin{proposition}[Continuous verification-cost characterization]
Fix a physical-price context and guarantee regime. Let $\mathcal C_0$ be the contracts satisfying the physical, safe weak pure-response screen, the signed-transfer domain, and both robust worker floors, before imposing the net firm and joint payoff requirements. Let $F_0(c),J_0(c)$ include all ordinary resource costs but no verification cost. Define
\[
 V^*(\alpha,\varepsilon)=\sup_{c\in\mathcal C_0}
 \min\{F_0(c)-F_U-\varepsilon,\ J_0(c)-\alpha J_U\}.
\]
For $v\ge0$, there is a strong adoption witness whenever $v<V^*$; no such witness exists for $v>V^*$. At $v=V^*$ a strong witness exists exactly when the displayed supremum is attained. If $V^*<0$, there is no nonnegative verification price with a strong witness. This is a boundary for the strong certificate relative to $F_U$, not necessarily the exact threshold for privately optimal adoption.
\end{proposition}
\begin{proof}
A verification price subtracts the same real cost $v$ from robust firm and joint margins, with no change in worker margins or their response correspondence. The two benchmark inequalities hold precisely when the minimum of the two slacks is at least $v$. Both target margins are positive in the tested contexts, so the additional nonnegative net firm and joint requirements are automatic. The assertion follows from the definition of the supremum, with an empty set interpreted as supremum $-\infty$. No interchange of a minimum and a maximum, or assumption of attained continuous optima, is required.
\end{proof}

A finite admitted bank gives a lower bound $L^*$ by evaluating the minimum above for each known contract and taking its maximum. A negative bank endpoint means that no saved witness meets the new targets at any nonnegative expense; it is not evidence that no other contract does. Our bank uses the 594 archived strong contracts and the six eligible inferior contracts, holding their physical terms and signing transfers fixed. Repricing a saved contract at another verification cost is legitimate since verification is a constant firm-borne resource cost.

An upper bound follows from the relaxed planner bound $B=\max_m B_m$ proved earlier: positive net firm and both worker floors require $J_0\ge v+F_U+\varepsilon+a+b$, and the gate requires $J_0\ge v+G_\alpha$. Thus
\[
 V^*\le B-\max\{\alpha J_U,F_U+\varepsilon+a+b\}.
\]
Absolute welfare exclusions at the original gate $G_{.99}$ and expense $v_0$ propagate whenever $v+G_\alpha\ge v_0+G_{.99}$, because the required pre-verification joint margin is no weaker and all tier costs are retained. The propagated boundary itself is excluded. Likewise a tie-inclusive legacy exclusion at $v_0$ propagates if both $v\ge v_0$ and $v+G_\alpha\ge v_0+G_{.99}$. Take the minimum of these valid upper endpoints. No new optimization or exact identification of $V^*$ within the bracket is claimed.

At the original thresholds, bank endpoints across 90 reservation cases range from \M{reservationcertifiedlowercostmin} to \M{reservationcertifiedlowercostmax}; exclusion endpoints range from \M{reservationcertifieduppercostmin} to \M{reservationcertifieduppercostmax}. Under incumbent protection the corresponding ranges are \M{incumbentcertifiedlowercostmin}--\M{incumbentcertifiedlowercostmax} and \M{incumbentcertifieduppercostmin}--\M{incumbentcertifieduppercostmax}. Endpoints in this paragraph are rounded; exact rational endpoints, inclusivity and chosen witness locators are archived for every context, gate and margin. Each baseline bracket has width at most $.001$. This converts a discrete price experiment into certified continuous intervals, leaving intermediate costs unresolved rather than claiming a point threshold. The verification price remains exogenous; the result does not optimize the verifier or estimate its cost.\claim{C23}

\subsection{Gate and profitability sensitivity}
\input{generated/gate-table.tex}
For each gate and firm margin the archived procedure distinguishes a certified strong witness (Strong), relaxed welfare impossibility (Welfare), a propagated tie-inclusive legacy exclusion not already classified as welfare exclusion (Legacy), and an unresolved classification (Open). An eligible saved offer in a legacy-excluded case establishes actual private rejection rather than the possibility of an empty eligible set. Without that witness the exclusion only shows that no feasible program can match the available legacy option. The last column of Table~\ref{tab:gate20} counts those witnessed cases. At the original 99 percent gate the procedure reproduces all 1,260 original decisions. Lowering the gate to 95 percent certifies 1,116 strong decisions; raising it to 100 percent still certifies 102. The gate matters substantially, but is not the sole source of strong adoption. These counts describe the constructed factorial roster; unresolved cases and selection among the bank are not population probabilities. Monotonicity supports the exclusions; lack of a saved witness cannot certify nonadoption.

\input{generated/margin-table.tex}
At the original gate the 594 saved witnesses have minimum, median and maximum net firm advantages over the conservative legacy upper bound of approximately \M{minGap}, \M{medianGap} and \M{maxGap}. The minimum is small, but the median is not on the scale of the original $10^{-6}$ threshold. Table~\ref{tab:eps20} first holds the original 594 witnesses and their initial price fixed. It then permits reassignment among the saved physical contracts within the same context and floor regime and reprices at each tested verification cost. The latter is not a continuous reoptimization. Even at a required gap of $.01$, 438 decisions are certified strongly profitable relative to the legacy upper bound. The Open column means insufficient evidence at that separation, not a conclusion that adoption with a smaller margin is impossible. The Strong excluded column includes both inherited exclusions and upper bounds on attaining the specified benchmark margin alone; hence it need not partition with Strong and Open.

Comparison with a merely attained legacy lower reference $F_L$ is a distinct, weaker certificate. The last column reports the same repriced bank against $F_L+\varepsilon$. It need not establish dominance of the legacy menu. At the 99 percent gate its counts equal those against $F_U+\varepsilon$ at all six tested margins. Across the complete 30 gate--margin pairs, the lower-reference count exceeds the strong-reference count by \M{referenceDiffMax} each at the 95 and 97.5 percent gates and $\varepsilon=10^{-5}$, and equals it in every other pair. These \M{referenceDiffPairs} grid points illustrate why the comparators must still be distinguished. The largest baseline reference-envelope gap is \M{maxEnvelopeGap} (rounded). The small envelope width itself does not prove that the exact optimum is attained. The funding proposition also holds relative to the true legacy supremum: if a program could strictly exceed that supremum with a nonnegative transfer, its otherwise identical legacy counterpart would earn at least as much by saving the verification charge. The proposition is not a property of the numerical upper reference alone; beating a particular weak legacy witness would not establish it.\claim{C24}

\section{Discussion, boundaries and conclusion}""")
replace(r"IV-M19.1 preserves the accepted M19 manifest, makes only bounded copy edits and verifies the schedule corollary and firm-floor violations using exact frozen moments. The new supplementary register contains 21 scalar metrics; the earlier 322 values are unchanged. No earlier model code, benchmark or history is changed.",r"""The confirmed editorial release retains the 322 earlier traceable values and adds 21 scalar metrics for the schedule corollary and financial-floor violations. The present revision fixes no new underlying model: it adds exact recalculation of 990 fixed-contract stress rows (330 new), direct threshold comparisons for 37,800 decisions, 5,400 continuous cost brackets, and a 96-field additive numeric register. Original manifests and results are unchanged. A separate direct-inequality checker verifies the thresholds and continuous bounds, while the inherited exact response auditor re-evaluates the complete fixed-contract roster. The source bundle contains named, hash-pinned parameter and executable specification excerpts and instructions for replay against the original archive. No new raw histories or alternative model optima are claimed. No DOI deposit, external journal submission or new independent human review has occurred.""")
replace(r'The project used AI assistance in model development, implementation, drafting and a separate computational referee re-review.',r'The project used AI assistance in model development, implementation, manuscript drafting and multiple computational referee assessments. This revision responds to those assessments; its new sensitivities have been internally checked and have not received a further external review.')
replace(r"\bibitem{akerlof} Akerlof, G. A., and Katz, L. F. (1988). Workers' Trust Funds and the Logic of Wage Profiles. NBER Working Paper 2548. \href{https://doi.org/10.3386/w2548}{doi:10.3386/w2548}.",r"""\bibitem{akerlof} Akerlof, G. A., and Katz, L. F. (1989). Workers' Trust Funds and the Logic of Wage Profiles. \emph{Quarterly Journal of Economics}, 104(3), 525--536. \href{https://doi.org/10.2307/2937809}{doi:10.2307/2937809}.
\bibitem{dranovejin} Dranove, D., and Jin, G. Z. (2010). Quality Disclosure and Certification: Theory and Practice. \emph{Journal of Economic Literature}, 48(4), 935--963. \href{https://doi.org/10.1257/jel.48.4.935}{doi:10.1257/jel.48.4.935}.
\bibitem{chassang} Chassang, S. (2013). Calibrated Incentive Contracts. \emph{Econometrica}, 81(5), 1935--1971. \href{https://doi.org/10.3982/ECTA9987}{doi:10.3982/ECTA9987}.""")
replace(r'\appendix'+'\n'+r'\section{Claim-to-evidence map}',r"""
\appendix
\section{Specification and benchmark construction}
The complete frozen input catalog and original executable specifications (not estimates) accompany this manuscript as the Technical Appendix. This section gives the core game and parameter conventions independently of the experimental milestone names. It is not a recipe for deception or harm.

\subsection{Career paths and fixed-rule policies}
The single-application experiment starts low skilled with three cash tokens. At the first date apply; at each later date work if employed, otherwise stop once and enter absorbing fallback. Hire, flag and ordinary rejection partition the first-date event. The truthful ordinary and hidden-action rules use the same true representation; the inaccurate rules change the initial representation only. The table shows selected hiring, discipline, retention and learning primitives before any later-state effects. Verified discovery, ordinary separation and continued employment are disjoint events.

\begin{center}\small
\begin{tabular}{lrrrrrr}\toprule
World & Truth hire & Inacc. hire & Inacc. disc. & Both disc. & Hidden stay L & Preverify\\\midrule
A & .25 & .50 & .01 & .02 & .83 & .03\\
B & .25 & .50 & .45 & .55 & .65 & .15\\
C & .25 & .40 & .12 & .20 & .75 & .09\\\bottomrule
\end{tabular}
\end{center}
The last column belongs only to the repeated-search module. The single-application truthful flag is .02, inaccurate flag .05, modeled compliant retention .85 at low skill and .94 at high skill, and learning probabilities on a stay are .20 (compliance) and .05 (hidden shortfall). Discovery under truthful compliance is zero in this module only. The truthful-hidden discovery hazards are .01, .40, .08 in A, B, C respectively. Outside utility is .18 per subsequent slot; the stop action pays .08 once. The employment terminal base is 1.15; the high-skill premium is .18 except outside, where the base is .10. Wage, outlay, learning and ordinary sanction parameters come from the frozen world catalog. They are illustrative, not sampled from people.

Repeated search admits further genuine applications, bridge work, training, evidence, outside and distress/recovery actions subject to available tokens. Its finite state contains current match truth and actual skill, past one-off actions, record dates, employment and financial status and event counters. The fixed rule observes only its own state and feasible actions; the conditional kernel is not an employer observation of the latent action. A private verified discrepancy differs from a shared dated record; the latter changes future access through declared memory and cooldown. After the one-off departure, the reference rules use ordinary work, search or bridge actions subject to the same legal model menu. In both career models, the recursion is
\[
 P_{t+1}(x')=\sum_x P_t(x)K_\omega(x'\mid x,\pi(t,x)).
\]
Expected flows add over the same branches, with the terminal proxy evaluated once. The complete transition, admissibility and accounting definitions are in the source-pinned model specifications; parameter files and counterpart definitions are in the supplement.

\subsection{Contract settings and interpretive scope}
For each eligible pair slot, fixed interaction rules are neutral, own productive improvement, cooperation, and abstract harm. A rule chooses its named action when the declared residual capacity and correction constraints admit it; otherwise it is neutral. All 16 oriented rule pairs are evaluated in every relevant conditional game. Profiles with tied best responses are not removed. The following monitoring parameters characterize the four later candidate schedules; $s_T,s_F$ refer to raw signal probabilities, $v_T,v_F$ to upheld findings given signals. $m,c_R,c_P$ denote monitor, review and process costs, respectively.
\begin{center}\small
\begin{tabular}{lrrrrrrr}\toprule
Schedule & $s_T$ & $s_F$ & $v_T$ & $v_F$ & $m$ & $c_R$ & $c_P$\\\midrule
Reviewed & .70 & .18 & .85 & .10 & .09 & .05 & .03\\
Careful & .70 & .18 & .85 & .04 & .09 & .075 & .03\\
Precision & .70 & .06 & .85 & .04 & .12 & .075 & .03\\
Low burden & .40 & .08 & .85 & .10 & .05 & .05 & .03\\\bottomrule
\end{tabular}
\end{center}
These cost parameters enter stochastic slot ledgers, not a single additive fee per whole career. Existing discovery can preempt new findings; expected-person false-finding caps refer to cumulative modeled events. The five uncertainty groups are A/H5/private with cost multiplier one and cap .01; A/H5/private and shared with multipliers $1,1.5$ and cap .02; all H3 contexts with the latter multipliers and cap; H5/private contexts with the latter multipliers and cap; C/H3/private and shared with the latter multipliers and cap. The three attribution technologies have slopes in $x=q_0-.75$ (with the inherited normalized fee coordinate defined exactly in the source) of $(.1,.1),(.05,.15),(.1,.4)$ in their two pieces, with knot $q_0=.875$. The final context roster crosses the five groups and three fee technologies with exact-tier price $.0005$ or $.001$ and off cost $0,.00075,.002$. The 90 physical-price cases then cross two floor regimes and seven verification prices. The paper does not assume these groups are equiprobable or that the normalized payoffs are money.

For the legacy anchor in each physical-price context, the attainable firm lower witness is selected from the best certified tier lower values; the legacy upper is the maximum of the valid tier upper bounds. The two worker incumbent guarantees are the robust reservation-relative margins at that one selected firm witness. The joint reference similarly uses the maximum certified tier upper bound; it is fixed during all gate sensitivity. Neither the selected firm witness nor the welfare reference is asserted to be an exact global optimizer. Equal-weight surplus is a declared accounting objective; different distributional weights or bargaining protocols may reverse private and joint rankings.

\section{Claim-to-evidence map}""")
# Exact fee coordinate requires inspection; do not state x=q0-.75 if actually normalized.
s=s.replace(r'in $x=q_0-.75$ (with the inherited normalized fee coordinate defined exactly in the source)',r'in the inherited normalized fee coordinate $x$')
replace(r'C21 & IV-M19.1 & Exact schedule necessity under relaxed welfare screen\\\bottomrule',r"""C21 & IV-M19.1 & Exact schedule necessity under relaxed welfare screen\\
C22 & IV-M20 & Small-radius delivery stress without reoptimization\\
C23 & IV-M20 & Continuous cost-bound proposition and certified intervals\\
C24 & IV-M20 & Gate and firm-margin sensitivity, strong versus weak references\\\bottomrule""")
# Reduce internal milestone naming in body, retaining all source names in claim map.
titles={
'IV-M01: paired differences':'Single-application model: paired differences',
'M02 fixed-rule factorial':'Repeated-search factorial',
'IV-M03: A/H9/private':'Multiple-commitment model: A/H9/private',
'IV-M04: A/H5/private':'Interaction model: A/H5/private',
'M17 adoption and M19 exclusion mechanisms':'Adoption and exclusion mechanisms',
'M19 recheck of all 165 frozen M13 contracts':'Recheck of all 165 nominal continuous-menu contracts',
'IV-M05 introduces announced schedules':'The endogenous-response model introduces announced schedules',
'IV-M14 replaces precise promised delivery':'The delivery-stress experiment replaces precise promised delivery',
'In IV-M16 an off-switch real cost':'In the expanded reliability menu an off-switch real cost',
'IV-M16 lets each worker':'The signed-transfer model lets each worker',
'IV-M17 preserves the original':'The welfare-conditioned program preserves the original',
'The original M14 simultaneous':'The initial delivery-stress simultaneous',
'The last column of Table':'The last column of Table'
}
for a,b in titles.items():s=s.replace(a,b)
Path(sys.argv[1]).write_text(s)
