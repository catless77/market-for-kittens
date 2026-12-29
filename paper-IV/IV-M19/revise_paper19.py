from pathlib import Path
p=Path('inputs/m18-reference/paper.tex')
s=p.read_text()
def replace(old,new):
    global s
    assert old in s,old[:150]
    s=s.replace(old,new,1)
def between(a,b,repl):
    global s
    l=s.index(a);r=s.index(b,l+len(a));s=s[:l]+repl+s[r:]
s=s.replace('market-for-kittens-IV-M18-review','market-for-kittens-IV-M19-review')
s=s.replace('Dynamic Labour Market Competition under Information Asymmetry, Moral Hazard and Strategic Misrepresentation','Strategic Work Rules and Robust Contract Choice')
s=s.replace(r'Kedi Nekovi\v{c}',r"Kedi Nekovi\'c")
s=s.replace('Methodological review candidate','Revised methodological working paper')
s=s.replace('2026-12-29','2026-12-30').replace('v0.18.0-review','v0.19.0-revision')
s=s.replace('10.1086/209813','10.1086/209815')
between(r'\begin{abstract}',r'\end{abstract}',r'''\begin{abstract}
When do entry advantages outweigh their downstream costs, and when do privately selected institutions protect joint welfare? In fixed career-rule experiments, an inaccurate application can increase hiring while reducing discounted worker utility. In one constructed setting it increases actual skill acquisition; combining it with a hidden effort shortfall reverses that skill contrast. Legitimate multiple work is distinct from contractual noncompliance. Relative compensation permits privately favorable destructive externalities in some fixed-rule comparisons.

A separate two-worker game resets to truthful entry and single primary employment and evaluates four fixed work rules through conditional weak pure-response correspondences. Continuous team-rate choice sharply reduces the magnitude of an apparent contract-menu cliff, but in \M{n19simzero}/\M{n19simzeroTotal} exact-delivery group--fee cases and all 45 tested positive-radius cases, no productive contract preserves 99\% of both objective suprema. A fixed contract may preserve cooperation without preserving its earlier firm or joint objective floor.

A welfare-conditioned program changes employer choice by permitting a bounded signed common transfer. All strictly superior program witnesses require worker contributions; both modeled worker participation floors bind in all \M{n19binding} saved witnesses. Across \M{m17total} program decisions, \M{n19adopt} strictly dominate the legacy menu, \M{n19physical} cannot meet the net welfare gate even without financial participation requirements, and \M{n19inferior} involve an eligible but privately inferior program. In \M{m17domcontexts}/90 physical-price cases an unrestricted below-gate rival beats every compliant contract. The results are conditional on constructed games, equal-weight joint accounting, and idealized verification; they are neither empirical estimates nor prescriptions for worker-paid employment.
''')
replace(r'\textbf{Status:} constructed-model research draft for independent critique; not peer-reviewed or empirically calibrated.',r'\textbf{Status:} bounded referee revision; final independent review and author declarations pending; not empirically calibrated.')
# Organize the introductory contribution around mechanisms, preserving the provenance tags.
replace('The research program asks five related questions:', 'The central contribution is to separate physical feasibility, distribution and private institutional selection. The research program asks five related questions:')
replace('These sources motivate the model',r'''The later game is related to pessimistic leader--follower problems with multiple pure followers and potentially unattained leader suprema \cite{coniglio}. Here uncertainty also affects continuous delivery and costs, every conditional pure response must meet safety and participation constraints, and one constant transfer must serve all realizations. Unlike Carroll's robustness over unknown actions \cite{carroll}, our four-rule library is fixed. An omitted deviation could invalidate cooperative uniqueness. Laboratory evidence on tournament incentives and destructive rivalry \cite{harbring} provides a comparator, not calibration of our constructed harm or detection hazards. Employment fees and contingent forfeiture are distinct incentive institutions \cite{akerlof}; the unconditional signed transfer here changes distribution and eligibility, not worker deviation payoffs.

These sources motivate the model''')
replace('In the initial factorial module a truthful/basic claim or inaccurate higher claim is submitted, followed by compliant work or an abstract hidden effort departure when employed. Let the conditional application kernel have hire probability $h$, flag probability $f$, and reject probability $1-h-f$.',r'''In the M01 factorial module a truthful/basic claim or inaccurate higher claim is submitted, followed by compliant work or an abstract hidden effort departure when employed. Its application kernel has hire probability $h$, flag probability $f$, and reject probability $1-h-f$. M02 separately models verified rejection mass $v_a$, leaving ordinary rejection mass $1-h-f-v_a$; verified rejection may generate a private or shared record. In the initially low-skill M02 application kernel, truthful hiring probability is stipulated at .25, versus .50 for an inaccurate claim in A and B and .40 in C, before subsequent duration and record effects. These are assumptions, not estimated causal effects.''')
replace('The modeled joint account sums the cardinal flows',r'The modeled joint account uses common cardinal units and equal weight for each included actor; it sums the cardinal flows')
replace('The signs prove existence, not an optimal deception strategy or its general return.',r'''The signs prove existence, not an optimal deception strategy or its general return. In C the reversal also depends on the terminal employment base. Holding the fixed path law, skill proxy and other terms unchanged while replacing the original 1.15 by $\lambda$ gives
\[
 \Delta U_H(\lambda)=\Delta U_H(1.15)+.85^H(\lambda-1.15)\Delta E_H .
\]
At $H=9$ the zero crossing is $\lambda\simeq \M{n19lambda}$. At $\lambda=0$ the combined-rule utility contrasts at $H=3,6,9$ are all positive (\M{n19zero3}, \M{n19zero6}, \M{n19zero9}). This is a fixed-policy accounting sensitivity at exported precision, not a new optimal dynamic rule or a universal horizon reversal.''')
between('The difference persists when repeated search is enabled.',r'\subsection{Multiple commitments and delegation}',r'''Repeated search separates inaccurate claims from hidden effort. Table~\ref{tab:reentry} presents the complete two-by-two comparison for C/H9/private verification. Inaccuracy alone improves entry and actual high-skill acquisition while lowering discounted utility; adding the hidden shortfall reverses the skill contrast. The utility interaction $U_{11}-U_{10}-U_{01}+U_{00}$ is \M{n19interaction}, so these two effects are not additive. Across \M{n19careerContexts} deterministic M02 settings, the inaccurate-only rule improves entry in \M{n19entryPositive}, increases utility in \M{n19utilityPositive} and lowers it in \M{n19utilityNegative}. Given the stipulated hiring kernel, the economic question is whether downstream effects offset this entry advantage. These comparisons do not infer an optimal deceptive choice. Re-entry and genuine recovery remain possible; mistaken findings are introduced separately in the later interaction model.\claim{C02}

\begin{table}[htbp]\centering\small
\caption{M02 fixed-rule factorial, C/H9/private. Percentages use the full starting cohort; other columns are normalized discounted accounts.}
\label{tab:reentry}
\begin{tabular}{lrrrrr}\toprule
Fixed departure & Entry (\%) & Deadline (\%) & Skill (\%) & Worker & Joint\\\midrule
None & \M{m2truthJ} & \M{m2truthE} & \M{m2truthhigh_skill} & \M{m2truthU} & \M{m2truthjoint}\\
Inaccurate only & \M{n19fabricationJ} & \M{n19fabricationE} & \M{n19fabricationhigh_skill} & \M{n19fabricationU} & \M{n19fabricationjoint}\\
Hidden only & \M{n19hiddenJ} & \M{n19hiddenE} & \M{n19hiddenhigh_skill} & \M{n19hiddenU} & \M{n19hiddenjoint}\\
Both & \M{m2combinedJ} & \M{m2combinedE} & \M{m2combinedhigh_skill} & \M{m2combinedU} & \M{m2combinedjoint}\\\bottomrule
\end{tabular}
\end{table}

''')
replace('The unauthorized combined bundle can outperform a single job',r'''Relative to a single job, compatible authorized work raises worker utility in \M{n19dualU}/\M{n19dualTotal} contexts and four-party joint payoff in \M{n19dualJ}/\M{n19dualTotal}. The unauthorized combined bundle can outperform a single job''')
replace(r'This is a weak pure mutual best-response correspondence in the finite \emph{ex ante} fixed-rule library.',r'''This is a weak pure mutual best-response correspondence over the finite fixed-rule library. The timing convention is as follows:
\begin{center}\small
\begin{tabularx}{\linewidth}{@{}X@{\quad$\to$\quad}X@{\quad$\to$\quad}X@{\quad$\to$\quad}X@{}}
Firm announces terms and one transfer & Conditional game indexed by $(\omega,q,r)$ & Workers' weak pure rules evaluated & Stochastic career paths and ledgers
\end{tabularx}
\end{center}
We evaluate each conditional game as if workers can condition their choice of rule on its parameters; the correspondence is a robustness/evaluation convention, not a solution of a game where the parameters are hidden or one rule must be chosen before they are revealed. The firm fixes its terms before uncertainty is resolved. For every $(\omega,q,r)$ the response set must be nonempty and every member must pass the screen; the cooperative screen requires its sole member to be mutual cooperation. Missing pure responses fail this screen, but do not exclude mixed or richer responses.''')
replace('Transfers cancel once; real expense is not cancelled.',r'''Transfers cancel once in the equally weighted joint ledger; real expense is not cancelled. For example, weighting each worker by $\eta$ and the firm by one would instead put $2(\eta-1)h$ into the scenario-level weighted sum when the common signing transfer is $h$.''')
replace(r'\M{m13conf}/15 combinations (\M{m13leaves} exact cover leaves)',r'\M{n19simzero}/\M{n19simzeroTotal} combinations (M19 full exact-delivery replay, \M{n19simzeroLeaves} closed cover leaves)')
between('There are three tested symmetric widths', 'IV-M15 introduces a menu',r'''There are three tested symmetric widths \(\delta=.001,.0025,.005\); the width is not a statistical confidence interval. All realizations must satisfy the required constraints. At \emph{each} positive radius, \M{n19finebasic}/\M{n19finetotal} old fixed contracts retain universal cooperation, safety and participation. Retaining those basic conditions is not retaining the original secondary objective floor. Only \M{n19fineboth}/\M{n19finetotal} pass both, of which \M{n19fineposboth}/\M{n19finepos} carry a positive floor; the surviving positive floors all protect joint welfare. None of the \M{n19finejointtotal} joint-maximizing fixed contracts with positive firm floors retains that floor. Table~\ref{tab:survival} shows the disaggregation, identical at the three tested positive radii.

\begin{table}[htbp]\centering\small
\caption{M19 recheck of all 165 frozen M13 contracts at each positive M14 radius. Floor missed is counted only among basic-screen passes; it concerns the original absolute secondary floor, not the old optimized value.}
\label{tab:survival}
\begin{tabular}{lrrrr}\toprule
Original problem & Rows & Basic fail & Floor missed & Both pass\\\midrule
Zero-floor benchmark & \M{n19finebenchtotal} & \M{n19finebenchfail} & \M{n19finebenchmiss} & \M{n19finebenchboth}\\
Firm objective, joint floor & \M{n19finefirmtotal} & \M{n19finefirmfail} & \M{n19finefirmmiss} & \M{n19finefirmboth}\\
Joint objective, firm floor & \M{n19finejointtotal} & \M{n19finejointfail} & \M{n19finejointmiss} & \M{n19finejointboth}\\\bottomrule
\end{tabular}
\end{table}

With unchanged mutual cooperation, variable team pay is an internal transfer and cancels in joint surplus, while worst-case firm payroll can rise. This explains the directionality of the observed fixed-contract floor failures. Reoptimizing is different: at all three radii the robust upper bound is strictly below the corresponding exact-delivery lower bound in each of \M{m14strict}/\M{m14strictTotal} matched objective comparisons. The original M14 simultaneous-99\%-of-both exclusion covers only .0025. M19 independently generates and replays the complete group--fee, schedule and rate-piece covers at all three positive radii using each radius's own attained lower benchmarks. Results: \M{n19simfine}/\M{n19simfineTotal}, \M{n19simmedium}/\M{n19simmediumTotal}, and \M{n19simcoarse}/\M{n19simcoarseTotal} excluded, respectively. Together with the exact-delivery controls this is \M{n19simTotal} challenges and \M{n19simLeaves} exact closed leaves, no open leaves. Contraction of levels alone would not prove simultaneous relative exclusion, since both references move.\claim{C14}

''')
replace('It tests a strictly improved employer payoff', 'These are candidate tiers under certified envelopes, not exact maximizers. It tests a strictly improved employer payoff')
replace("The reservation and incumbent floors are the same as in IV-M16. In particular the incumbent variant protects two robust utility numbers from one selected reference witness, not every realized state or the utilities at an unknown exact optimizer.",r'''The reservation and incumbent floors are the same as in IV-M16. More precisely $W_i=\min_{\omega,q,r,z}(U_i-R_{i,\omega})$ is the minimum scenario-specific expected utility \emph{margin relative to the reservation in that scenario}, not the minimum absolute utility if reservations vary. The incumbent variant protects two such numbers from one selected reference witness, not every realized state or the utilities at an unknown exact optimizer.''')
# Insert funding corollary followed by quantitative diagnostics.
replace(r'\subsection{Voluntary adoption and verification expense}',r'''\subsection{Distribution and the necessity of worker contributions}
\begin{proposition}[Necessary worker funding for strong adoption]
\label{prop:funding}
For the program and legacy menus as defined above, every strong witness satisfies $h<0$ and
\[
                    -2h\ \ge\ v+\varepsilon .
\]
Consequently a program restricted to nonnegative signing transfers cannot strictly improve on the certified legacy upper bound in this design.
\end{proposition}
\begin{proof}
If $h\ge0$, the same physical terms and signing transfer are available to the legacy menu without verification. The worker margins and response correspondence are unchanged; firm and joint margins can only rise. Its firm value would exceed $F_U$, a contradiction. Let $f_0=F_{\rm pre}-c$ denote robust firm margin with zero transfer and verification. For $h<0$, setting $h=0$ raises both worker margins and leaves response incentives and the equal-weight joint ledger unchanged apart from saved verification cost. If $f_0\ge0$, this zero-transfer contract is admissible in the legacy menu, hence $f_0\le F_U$. If $f_0<0$, the inequality follows from the positive legacy benchmark. A strong program satisfies $f_0-2h-v\ge F_U+\varepsilon$, implying the claimed bound.
\end{proof}

All \M{n19funded} adopted saved witnesses have negative signing transfers, with contributions per worker ranging from approximately \M{n19paymentMin} to \M{n19paymentMax} normalized units; each uses the low-burden schedule. Both worker margin floors bind in \M{n19binding} witnesses; in \M{n19prefirmneg} the pre-firm margin is negative even before reliability and verification expense, and in \M{n19gatebind} the joint gate binds. These are properties of the reported witnesses, not of all possible strong contracts. For fixed physical terms, the firm favors the smallest feasible common transfer. In fact the minimum saved strong firm slack above $F_U+\varepsilon$ exceeds $5.6\times10^{-6}$ (\M{n19minSlack} rounded), so increasing $h$ by $2.8\times10^{-6}$ per worker preserves each strong witness while strictly increasing both worker margins. Nothing requires a firm optimizer to distribute that slack.

In a separate calculation on the \M{n19incumbents} selected incumbent offers, the minimum absolute scenario-conditional expected utility (with delivered parameters minimized within scenario) never falls relative to the selected legacy witness, and rises for both workers in \M{n19incStrict}. This is not a general guarantee of the margin-floor rule or realized-path protection. The strictly superior institution here relies on conditional access to worker contributions; the welfare gate alone is not the source of the firm's strict gain. This is a model of distribution, not endorsement of worker-financed employment, which entails unmodeled liquidity, consent, bargaining and legal questions.\claim{C20}

\subsection{Voluntary adoption, physical feasibility and verification expense}''')
between(r'\begin{table}[htbp]\centering'+'\n'+r'\caption{IV-M17: certified adoption',r'\subsection{Does the gate make a substantive difference?}',r'''\begin{table}[htbp]\centering\small
\caption{M17 adoption and M19 exclusion mechanisms. Each expense has 90 contexts per regime (R: reservation; I: incumbent). Physical and inferior columns combine both regimes.}
\label{tab:adop}
\begin{tabular}{rrrrr}\toprule
Expense \(v\)& Adopt R & Adopt I & Welfare infeasible & Eligible, inferior\\\midrule
.0000 & \M{m17v0reservationADOPT} & \M{m17v0incumbentADOPT} & \M{n19v0physical} & \M{n19v0inferior}\\
.0005 & \M{m17v05reservationADOPT} & \M{m17v05incumbentADOPT} & \M{n19v05physical} & \M{n19v05inferior}\\
.0010 & \M{m17v10reservationADOPT} & \M{m17v10incumbentADOPT} & \M{n19v10physical} & \M{n19v10inferior}\\
.0015 & \M{m17v15reservationADOPT} & \M{m17v15incumbentADOPT} & \M{n19v15physical} & \M{n19v15inferior}\\
.0020 & \M{m17v20reservationADOPT} & \M{m17v20incumbentADOPT} & \M{n19v20physical} & \M{n19v20inferior}\\
.0030 & \M{m17v30reservationADOPT} & \M{m17v30incumbentADOPT} & \M{n19v30physical} & \M{n19v30inferior}\\
.0050 & \M{m17v50reservationADOPT} & \M{m17v50incumbentADOPT} & \M{n19v50physical} & \M{n19v50inferior}\\\bottomrule
\end{tabular}
\end{table}

At zero verification price an eligible program contract strictly beats the unchanged legacy menu in all 90 contexts under each floor regime. The selected strong-witness cost endpoints range from \M{m17bracketreservationmin} to \M{m17bracketreservationmax} for reservation guarantees and from \M{m17bracketincumbentmin} to \M{m17bracketincumbentmax} for incumbent guarantees (rounded). At .003 and .005 no program contract can even tie an available legacy option. These are counts of constructed decisions, not rates from a random sample.\claim{C17}

The original nonadoption label alone does not distinguish an empty program menu from a privately dominated eligible contract. M19 therefore tests a larger welfare-only set with all worker and firm financial participation constraints relaxed. The contract still must meet productive, nonharmful and safe weak pure-response requirements and the same net welfare gate. In a quality cell $[\ell,u]$, the delivered qualities $u$ and 1 and both rate endpoints are mandatory. Undercharged quality fee at $\ell$ is optimistic; at each scenario and mandatory corner at least one acceptable weak pure profile must remain. Retaining a single pool and nominal rate across all corners, we branch over these disjunctions without requiring any interior coverage or excluding additional adverse ties. Empty necessary sets exclude the full program; surviving sets would be unresolved. Exact closed partitions over every schedule and tier at the first exclusion cost in each of 90 physical-price contexts yield \M{n19physCases} tier cases and \M{n19physLeaves} leaves, all excluded. The same welfare-only impossibility propagates to all higher verification costs.

Of the \M{m17noadopt} original exclusions, \M{n19physical} are thus welfare-infeasible, even if distribution constraints are removed. Only \M{n19inferior} are genuine privately dominated eligible offers. These arise under incumbent protection and steep attribution fees. Re-evaluating the corresponding reservation offer with the common transfer increased to meet both incumbent margin floors gives a feasible program with positive net firm margin and net joint margin at least $G$; M17 already excludes every tie with the available legacy witness. For example, H3 all, steep fee, precision price .0005, free off switch and verification cost .0005, has an eligible firm margin \M{n19examplefirm_net} versus legacy lower \M{n19examplelegacy_lower}; joint margin \M{n19examplejoint_net} exceeds the gate \M{n19examplegate}. At .003 and .005 all program menus fail even the relaxed welfare-only test. This is loss of physical welfare feasibility, not employer reluctance or a disagreement over surplus division.\claim{C19}

''')
replace('The sequential experiments distinguish four mechanisms often conflated', 'The revised experiments separate physical feasibility, surplus distribution and private selection. They also distinguish four mechanisms often conflated')
replace('Accurate attribution, continuous contract instruments, and welfare-conditioned eligibility can change these comparisons, but are neither universally sufficient nor free.', 'Accurate attribution, continuous instruments and welfare-conditioned access to transfers can change these comparisons. In this specific program worker contributions are necessary for strict employer improvement and expensive verification may make the gate infeasible even with participation relaxed.')
between(r'\section*{Reproducibility and disclosures}',r'\begin{thebibliography}',r'''\section*{Reproducibility and disclosures}
The IV-M19 bounded referee revision preserves all IV-M01--M18 sources under their original 20 manifest hashes (including II-M27 and II-M38). It embeds byte-identical M18 including the full recursive M17 evidence, two additional original configuration files checked against their manifests, the supplied ten-page referee report, newly generated exact response tables and closed cover certificates, and a 20-family claim register. The five superseded M18 scalars are replaced by complete radius and floor selectors. The revised register has 322 traceable numerical fields across 44 result files; early decimal exports retain their original precision. Independent primary-geometry replay validates all new closed partitions generated using the frozen raw-ledger auditor. The M19 tests reproduce the full response package and verify all prior M18 qualification requirements; an author-side reproduction is not a new independent referee assessment. No earlier model code or benchmark is changed.

The paper retains the project pseudonym Kedi Nekovi\'c; conflict-of-interest, funding, affiliation and other submission-specific declarations are pending author confirmation. The manuscript responds to a major-revision report; it is not peer-reviewed or accepted. No external empirical data are distributed.
''')
replace(r'\end{thebibliography}',r'''\bibitem{coniglio} Coniglio, S., Gatti, N., and Marchesi, A. (2017). Pessimistic Leader-Follower Equilibria with Multiple Followers. \emph{Proceedings of IJCAI}, 171--177. \href{https://doi.org/10.24963/ijcai.2017/25}{doi:10.24963/ijcai.2017/25}.
\bibitem{carroll} Carroll, G. (2015). Robustness and Linear Contracts. \emph{American Economic Review}, 105(2), 536--563. \href{https://doi.org/10.1257/aer.20131159}{doi:10.1257/aer.20131159}.
\bibitem{harbring} Harbring, C., and Irlenbusch, B. (2011). Sabotage in Tournaments: Evidence from a Laboratory Experiment. \emph{Management Science}, 57(4), 611--627. \href{https://doi.org/10.1287/mnsc.1100.1296}{doi:10.1287/mnsc.1100.1296}.
\bibitem{akerlof} Akerlof, G. A., and Katz, L. F. (1988). Workers' Trust Funds and the Logic of Wage Profiles. NBER Working Paper 2548. \href{https://doi.org/10.3386/w2548}{doi:10.3386/w2548}.
\end{thebibliography}''')
replace(r'C14 & IV-M14 & Delivery-error robustness\\',r'C14 & IV-M14, M19 & Delivery error: basic and floor survival, all radii\\')
replace(r'C18 & IV-M17 & Ungated counterfactual and scope of dominance\\\bottomrule',r'''C18 & IV-M17 & Ungated counterfactual and scope of dominance\\
C19 & IV-M19 & Welfare-only infeasibility versus dominated eligibility\\
C20 & IV-M19 & Worker funding necessity, guarantees and slack\\\bottomrule''')
# Metadata spelling in ASCII avoids pdf string glyph ambiguity, visible name
# and note use the same canonical project attribution.
s=s.replace('pdfauthor={Kedi Nekovic (project attribution)}',r"pdfauthor={Kedi Nekovi\'c (project attribution)}")
Path('paper.tex').write_text(s)
