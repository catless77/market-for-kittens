"""Generate M19.1 manuscript from accepted M19; deterministic copyedit."""
import json,sys,os
from pathlib import Path
H=Path(__file__).resolve().parent
M19=Path(os.environ.get('M19_REF',H.parent/'IV-M19')).resolve()
def tex(s):
    mp={'\\':r'\textbackslash{}','&':r'\&','%':r'\%','$':r'\$','#':r'\#','_':r'\_','{':r'\{','}':r'\}','~':r'\textasciitilde{}','^':r'\textasciicircum{}'}
    return ''.join(mp.get(c,c) for c in s)
def render():
    s=(M19/'paper.tex').read_text();d=json.loads((H/'DECLARATIONS.json').read_text())
    assert d['author']=='Kedi Neković' and d['status'] in ('pending','confirmed')
    confirmed=d['status']=='confirmed'
    if confirmed:assert all(isinstance(d[k],str) and d[k].strip() for k in ('affiliation','funding','competing_interests'))
    else:assert all(d[k] is None for k in ('affiliation','funding','competing_interests'))
    def rep(a,b):
        nonlocal s
        assert s.count(a)==1,(a,s.count(a));s=s.replace(a,b)
    rep('market-for-kittens-IV-M19-review','market-for-kittens-IV-M19.1-release')
    rep(r'\newtheorem{proposition}{Proposition}',r'\newtheorem{proposition}{Proposition}'+'\n'+r'\newtheorem{corollary}{Corollary}')
    s=s.replace('Revised methodological working paper','Conditional methodological working paper')
    rep(r"\author{Kedi Nekovi\'c\\\small Project attribution; author disclosures pending}",r"\author{Kedi Nekovi\'c\\\small "+(tex(d['affiliation']) if confirmed else 'Project attribution; declarations pending')+'}')
    rep('v0.19.0-revision','v0.19.1' if confirmed else 'v0.19.1-candidate')
    rep('bounded referee revision; final independent review and author declarations pending; not empirically calibrated.',
        'separate computational re-review recommended circulation as a conditional working paper; '+('author declarations confirmed' if confirmed else 'author declarations pending; circulation not yet authorized')+'; not empirically calibrated.')
    rep('A fixed contract may preserve cooperation without preserving its earlier firm or joint objective floor.',
        'Some fixed contracts preserve cooperation but miss the earlier positive firm floor.')
    rep('The results are conditional on constructed games, equal-weight joint accounting, and idealized verification;',
        r'The welfare gate also excludes all three alternative monitoring schedules in the tested contexts. The results are conditional on constructed games, equal-weight joint accounting, and idealized verification;')
    rep(r'Across \M{n19careerContexts} deterministic M02 settings, the inaccurate-only rule improves entry in \M{n19entryPositive}, increases utility in \M{n19utilityPositive} and lowers it in \M{n19utilityNegative}.',
        r'Across \M{n19careerContexts} deterministic M02 settings, the inaccurate-only rule improves entry in \M{n19entryPositive}, increases utility in \M{n19utilityPositive} (all nine A settings) and lowers it in \M{n19utilityNegative} (all nine B and all nine C settings). These are repeated conditional exercises, not a probability of success.')
    rep('M02 fixed-rule factorial, C/H9/private. Percentages','M02 fixed-rule factorial of one-off departures, C/H9/private. Percentages')
    rep(r'Only \M{n19fineboth}/\M{n19finetotal} pass both, of which \M{n19fineposboth}/\M{n19finepos} carry a positive floor; the surviving positive floors all protect joint welfare. None of the \M{n19finejointtotal} joint-maximizing fixed contracts with positive firm floors retains that floor.',
        r'Of the \M{n19finetotal} contracts, \M{n19fineboth} pass both tests. Among the \M{n19finepos} contracts with a positive secondary floor, \M{n19fineposboth} pass both tests, all with joint floors. None of the \M{n19finejointtotal} joint-maximizing fixed contracts with positive firm floors retains that floor. The re-review identifies an explicit firm-floor violation at a strict mutual-cooperation response for every such contract at each positive radius (\M{pubDirectViolations} violations, including \M{pubScreenedViolations} basic-screen failures); M19.1 independently verifies these at $q=1$ and $r=\min(.05,s+\delta)$.')
    rep('Exact closed partitions over every schedule and tier at the first exclusion cost in each of 90 physical-price contexts yield',
        'For each of 90 physical-price contexts, exact closed partitions test every schedule and all five tiers at the lowest grid cost where the reservation-floor regime excludes adoption; these yield')
    rep('The gate can remove that conflict in the identified cases without forcing a particular technology, provided that verification and transfer access really work as stipulated.',
        'The gate can remove that conflict in the identified cases without forcing a particular delivery tier, provided that verification and transfer access really work as stipulated. The monitoring schedule is subject to a stronger restriction, shown next.')
    cor=r'''
\subsection{A necessary monitoring schedule}

\begin{corollary}[Monitoring schedule necessity in the tested contexts]
Every qualifying program contract in the \M{pubContexts} physical-price contexts uses the low-burden monitoring schedule. No qualifying contract uses reviewed, careful review, or precision review, even with no additional attribution, delivery, or verification costs and with worker incentive and financial participation constraints relaxed. This is a necessary, not sufficient, condition.
\end{corollary}
\begin{proof}
Fix a physical-price context $x$ and monitoring schedule $m$. Let $A_{m\omega}$ contain the productive, nonharmful rule pairs satisfying the scenario's false-finding cap. Keep the original schedule's path law, monitoring and review costs (with the specified multiplier), and scenario reservations. Write $j^0_{m\omega z}$ for the corresponding joint margin before additional attribution quality, delivery precision, and verification charges. If any $A_{m\omega}$ is empty, the schedule cannot qualify under the productive and safety screen. Otherwise relax implementability completely: a planner may choose any allowed pair independently in each scenario, regardless of worker deviations. Because transfers cancel in the equal-weight joint account and the omitted charges are nonnegative, any qualifying contract satisfies
\[
 J_P\le B_m(x)=\min_{\omega}\max_{z\in A_{m\omega}}j^0_{m\omega z}.
\]
This is an upper bound and does not require the planner's choices to be implementable or the schedule to be reoptimized. Hold the original benchmark fixed. Failure at the weaker threshold $.99J_L(x)\le G(x)$ implies failure at the program gate. Exact evaluation of the archived payoff moments yields the following exhaustive roster.
\begin{center}
\small
\begin{tabular}{lrrr}
\toprule
Schedule & Empty set & Below weaker floor & Minimum deficit\\
\midrule
Reviewed & \M{pubReviewedEmpty} & \M{pubReviewedMiss} & \M{pubReviewedDeficit}\\
Careful review & \M{pubCarefulEmpty} & \M{pubCarefulMiss} & \M{pubCarefulDeficit}\\
Precision review & \M{pubPrecisionEmpty} & \M{pubPrecisionMiss} & \M{pubPrecisionDeficit}\\
Low burden & \M{pubLowEmpty} & \M{pubLowMiss} & ---\\
\bottomrule
\end{tabular}
\end{center}
Each schedule has 90 contexts; the minimum deficit is over nonempty failing cases, rounded. Thus all \M{pubScheduleExcluded} alternative schedule--context pairs are excluded. The low-burden schedule is not excluded by this relaxation; individual qualifying contracts still require the full constraints.
\end{proof}
This finite upper-bound corollary was proposed in the separate M19 computational re-review and reproduced directly from the archived payoff moments in M19.1. It does not identify a causal effect of reducing monitoring: sensitivity, false signals, path laws and resource costs change jointly across these constructed schedules. It is not a recommendation to reduce real-world monitoring.\claim{C21}

'''
    rep(r'\section{Discussion, boundaries and conclusion}',cor+r'\section{Discussion, boundaries and conclusion}')
    rep('The IV-M19 bounded referee revision preserves all IV-M01--M18 sources under their original 20 manifest hashes','The accepted IV-M19 bounded referee revision preserves all IV-M01--M18 sources under their original 20 manifest hashes')
    rep('The M19 tests reproduce the full response package and verify all prior M18 qualification requirements; an author-side reproduction is not a new independent referee assessment. No earlier model code or benchmark is changed.',
        'The M19 tests reproduce the full response package and verify all prior M18 qualification requirements. A separate computational re-review recommended acceptance for circulation as a conditional methodological working paper and independently reproduced the five substantive corrections; this is not an external journal decision or human peer review. IV-M19.1 preserves the accepted M19 manifest, makes only bounded copy edits and verifies the schedule corollary and firm-floor violations using exact frozen moments. The new supplementary register contains 21 scalar metrics; the earlier 322 values are unchanged. No earlier model code, benchmark or history is changed.')
    rep(r"The paper retains the project pseudonym Kedi Nekovi\'c; conflict-of-interest, funding, affiliation and other submission-specific declarations are pending author confirmation. The manuscript responds to a major-revision report; it is not peer-reviewed or accepted. No external empirical data are distributed.",
        (r"The author publishes under the project pseudonym Kedi Nekovi\'c. "+('Affiliation: '+tex(d['affiliation'])+'. Funding: '+tex(d['funding'])+'. Competing interests: '+tex(d['competing_interests'])+'. ' if confirmed else 'Affiliation, funding and competing-interest declarations remain pending author confirmation; this candidate is not yet authorized for circulation. ')+tex(d['ai_assistance'])+' No external empirical data are distributed.'))
    rep(r'C20 & IV-M19 & Worker funding necessity, guarantees and slack\\\bottomrule',
        r'C20 & IV-M19 & Worker funding necessity, guarantees and slack\\'+'\n'+r'C21 & IV-M19.1 & Exact schedule necessity under relaxed welfare screen\\\bottomrule')
    return s
if __name__=='__main__':Path(sys.argv[1] if len(sys.argv)>1 else H/'paper.tex').write_text(render())
