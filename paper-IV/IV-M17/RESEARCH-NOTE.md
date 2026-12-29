# The Market for Kittens IV — IV-M17
## Welfare-constrained institutional choice, voluntary adoption and the cost of verification

2026-12-29 · Constructed comparative experiment · Exact rational certificates

### Executive finding

IV-M16 found that a sharing agreement acceptable against a no-sharing outside option could be privately dominated when competing reliability institutions gained access to the same transfer mechanism. IV-M17 distinguishes an endogenous *institutional choice* from a particular tier maximizing reference welfare. It admits the expanded sharing mechanism **across all five tiers**, conditional on a common verifiable net-welfare floor and two actor-specific participation constraints. The employer retains the original no-sharing menu, exempt from the new charge and gate.

A voluntary high-welfare program can be competitively selected throughout the zero-verification-cost roster. It ceases to be attractive as verification consumes real resources. The zero-cost ungated counterfactual also provides cases in which an actual low-welfare rival beats **every** contract satisfying the common welfare floor, not merely the original target tier. The distinction between a negotiated contract, an institution's eligibility rule, and the employer's endogenous selection is essential. The mechanism is an idealized existence and exclusion exercise; it is not an empirically validated regulatory proposal.

### 1. Frozen subject and experimental scope

The installed predecessor IV-M16 is embedded byte for byte, including its recursive source references, seven CSVs, exact continuous proofs, independent audits and research note. Its installation repository HEAD was 05f9c6bbca9bfb0621498d014c53efbad06d2f9a at entry to IV-M17. The source-check verifies the complete frozen II-M27, II-M38, IV-M01 through IV-M16 chain and compares the embedded IV-M16 directory against the installed one.

We preserve the five scenario groups, three fee technologies, schedules, productive-profile safety screen, robust pure-response geometry, physical contract parameters, rate-precision modes (off, coarse, medium, fine and exact), and the common fixed signing transfer h with magnitude cap K=1/5. M16 provides certified no-sharing employer and joint supremum envelopes [F_L,F_U] and [J_L,J_U] per physical context. Both incumbent worker floors come from the deterministic selected no-sharing employer witness, not an unknown exact optimizer or a statewise guarantee.

Use all five groups, all three technologies, two precision prices (0.0005, 0.001), and three off-switch resource costs (0, 0.00075, 0.002). This generates 90 contexts. For each of the reservation and incumbent guarantee variants, test the real verification expense v in {0, 0.0005, 0.001, 0.0015, 0.002, 0.003, 0.005}. The original source envelopes remain unchanged when v varies. All verification prices are normalized resource costs, not dollars, percentages of pay, empirical certification fees, or recommendations about charging employees.

### 2. Mechanism and its scope

The legacy menu remains available to the employer at no new verification cost; its robust private surplus supremum is at most F_U, and the known feasible reference witness reaches F_L. The expanded program uses the same signed transfer regime as M16, with -K <= h <= K, but a contract is eligible only if it robustly meets each worker's chosen utility floor and the common net-welfare floor G = (99/100) J_U. This is an implementable model threshold calculated from the frozen source bound, not an oracle for the unknown exact reference supremum. As J* <= J_U, eligibility implies net welfare at least 99% of the actual reference no-sharing supremum. We do not claim proximity to the unknown expanded-menu social optimum.

Verification is perfectly effective in the model and consumes a fixed real cost v upon taking a program contract, paid by the firm. It is not a subsidy or a mere transfer. If the reliability cost is c, then scenario-level ledger quantities are:

    F_program = F_pre - c - 2h - v
    W_A = W_A,pre + h
    W_B = W_B,pre + h
    J_program = J_pre - c - v

The common transfer cancels in worker unilateral deviations and in scenario-level joint surplus. The two worker minima and the firm minimum need not occur in the same realized scenario. Accordingly the sum of robust minima is at most the robust joint minimum. Verification does not change actions or physical monitoring quality; it only governs program access and subtracts a resource cost.

The program is a model of enforceable conditional eligibility, not a practical audit protocol. It assumes the full contract, uncertainty envelope and welfare quantity can be certified without error, that employers cannot acquire the expanded transfer right outside the program, and that certification is not manipulated or bypassed. It does not impose a new burden on the legacy menu. In the incumbent-floor variant, the new program protects both selected-reference robust worker utilities, whereas the old menu retains its original admissibility. It need not preserve every state-specific utility level in the original contract.

### 3. Exact decisions and counterfactual

Let a,b be the fixed chosen worker floors, and epsilon = 0.000001. A strong program witness must have F_program >= F_U + epsilon, J_program >= G, W_A >= a, W_B >= b. The selected firm-surplus maximizer, if attained, cannot be a legacy contract because any legacy contract yields at most F_U. All admitted program alternatives satisfy the gate, so no search for the exact maximizing tier is necessary for the welfare-guarantee implication. Even sufficiently near-optimal decisions (within strictly less than epsilon of the true expanded-menu supremum) must use the program. This conclusion requires the stipulated access restriction; it is not a proof that unconstrained surplus sharing itself aligns welfare.

For nonadoption we deliberately include ties in the necessary feasibility test: F_program >= F_L, J_program >= G, W_A >= a, W_B >= b. If the weaker set is empty in **all five tiers**, every feasible program contract is strictly below the attained legacy lower bound. Thus no attained private optimum can select the program at that cost. We do not assert a uniform positive separation of suprema, or that every private legacy optimum has poor welfare. If neither condition is proved, record UNRESOLVED.

Both tests strengthen the joint floor with the firm floor plus a+b, a necessary inequality for common-scenario robust minima. In the inherited solver's pre-verification coordinates the weak and strong firm floors are respectively F_L+v and F_U+epsilon+v, and the joint floors respectively max(G,F_L+a+b)+v and max(G,F_U+epsilon+a+b)+v. The M16 geometric solver is reused via an exact coordinate adapter; the separate raw-ledger auditor recomputes these floors directly, not through the adapter.

The positive search reoptimizes the signed transfer over the frozen witness bank for every tier and can search continuous cooperative cells. Positive witnesses enforce unique cooperative pure response over every uncertainty rectangle, the inherited safety limits, both actor guarantees, common h and net accounting. Negative proofs use the inherited larger necessary productive screen, every review schedule and rate piece, complete closed quality-cell covers and independent rational half-plane replay. When a strong witness is found, the remaining tiers need not be searched for existence. When none is found, all five tiers must have valid exclusion proofs for nonadoption. A surviving optimistic cell remains open rather than being asserted infeasible.

A direct exclusion at v implies exclusion at every larger expense, since the identical program loses firm surplus and joint welfare monotonically. Conversely, for a specific admitted witness at v, it continues to establish strict adoption up through

    v + min(F_program - F_U - epsilon, J_program - G).

The bracket lower endpoint is the maximum such value over the actual admitted witnesses; the upper endpoint is the first directly certified all-tier exclusion. These intervals are continuous cost guarantees, not estimates of an exact transition price. The intervening interval is not classified.

**Ungated counterfactual.** At v=0, remove the welfare gate but leave the same signed-transfer cap and both actor guarantee floors on the expanded menu. Across all five reliability tiers, evaluate the frozen M15 firm and joint source witnesses at the context's own price, with the optimal allowed common transfer. Select the highest-firm-surplus admitted witness in this bank whose joint welfare is strictly below G. This low-welfare rival is a known feasible unrestricted competitor, not claimed to be the unrestricted optimum. If the policy witness already beats it by epsilon, record a finite-bank victory. Otherwise test all five tiers continuously for a gate-compliant contract that can at least match it. Weak firm floor equals the low rival exactly, not rival+epsilon, so exclusion includes the possibility of a tie. Strong witnesses exceed rival+epsilon. Complete weak exclusion proves that **every** gate-compatible contract has strictly smaller firm surplus than a known gate-incompatible contract. Hence every attained unrestricted firm optimum violates the welfare gate in that context (legacy contracts cannot rescue it: the gated program witness already beats F_U). A strong counter-witness proves only that the known rival can be beaten, not that every unrestricted low-welfare rival is inferior. No claims of global optimum existence or mixed-equilibrium completeness are made.

<!-- BEGIN COMPUTED RESULTS -->

### 4. Computed results

**1,260** policy decisions: **594** certified voluntary adoption, **666** certified nonadoption, **0** unresolved. 1,506 direct tier attempts and 8,108 exact cover leaves; 180 direct global exclusions and 486 monotonic exclusion consequences.

| Verification cost | Reservation adopt | Reservation no-adopt | Reservation unresolved | Incumbent adopt | Incumbent no-adopt | Incumbent unresolved |
|---:|---:|---:|---:|---:|---:|---:|
| 0.0000 | 90 | 0 | 0 | 90 | 0 | 0 |
| 0.0005 | 90 | 0 | 0 | 87 | 3 | 0 |
| 0.0010 | 54 | 36 | 0 | 54 | 36 | 0 |
| 0.0015 | 54 | 36 | 0 | 51 | 39 | 0 |
| 0.0020 | 12 | 78 | 0 | 12 | 78 | 0 |
| 0.0030 | 0 | 90 | 0 | 0 | 90 | 0 |
| 0.0050 | 0 | 90 | 0 | 0 | 90 | 0 |

Each row contains 90 context cases for each guarantee regime. This is a fixed constructed roster, not 90 empirical observations.

- Reservation guarantee: certified witness cost endpoints range from 0.000698330 to 0.002000000, with maximum gap to the first certified global exclusion of 0.001000000.
- Incumbent guarantee: certified witness cost endpoints range from 0.000157486 to 0.002000000, with maximum gap to the first certified global exclusion of 0.001000000.

At zero cost, the incumbent-floor accepted-context count rises from 75/90 in the IV-M16 target-tier roster to 90/90 under the all-tier program; 28 of the selected new witnesses use a tier outside the frozen exact-welfare-candidate set. This comparison does not imply only those particular tiers could work.

The selected legacy employer anchor passes the new gate in 0/90 contexts. Of the admitted prior IV-M16 rivals, 151/171 already pass the new welfare gate. Thus selection of a tier different from a reference welfare-maximizing tier is not by itself evidence that a 99%-welfare threshold is violated.

**Ungated counterfactual:** 180 context-floor cases, 156 known low-welfare rivals beaten, 24 low-welfare rivals strictly dominate every gate-compliant contract, 0 no low rival in the bank, 0 unresolved. 425 direct tier attempts and 3975 exact cover leaves.

| Worker floor | Known low-welfare rival beaten | Low rival dominates every compliant contract | No low rival in bank | Unresolved |
|---|---:|---:|---:|---:|
| Reservation | 78 | 12 | 0 | 0 |
| Incumbent | 78 | 12 | 0 | 0 |

The 24 decisions occur in 12 distinct physical-price contexts across scenario groups C3_both_cost_uncertain, H3_all_cost_uncertain. The strong result in those cases is not that every unrestricted optimal contract has been found, but that any attained unrestricted optimum must have welfare below the gate. The other cases are finite-bank comparisons only.

<!-- END COMPUTED RESULTS -->

### 5. Interpretation as the closing major experiment

1. **A welfare-compatible contract is different from a welfare-maximizing reliability tier.** The 99% conservative welfare gate applies to all contracts in all reliability tiers. Some contracts in other tiers can meet it and preserve both incumbent guarantees. The new mechanism does not demand selection of an exact reference welfare-maximizing technology.
2. **Eligibility can resolve a real endogenous-choice problem, not only payment allocation.** In the certified unrestricted counterexamples an admitted low-welfare contract is privately preferable to every compliant contract; an enforceable common gate removes this competition. At zero verification expense, the compliant program also beats the unchanged legacy menu. Throughout the remaining roster, the finite-bank rival comparison does not establish whether an eligibility gate is necessary.
3. **Verification cost matters.** A logical eligibility condition is not sufficient if it consumes the welfare gain or private adoption margin. The model's continuous cost bounds show where program uptake is assured and where no program contract can even tie the known legacy alternative.
4. **No universal conclusion about deception follows from these counts.** The frozen game abstracts strategic worker actions and institutional responses; the exact certificates establish conditional constructed-economy statements, not measured frequencies of résumé misrepresentation, overemployment, shadow working, shirking or sabotage. The mechanism's transfer rules and perfect verification premise deliberately omit coercion, legal and ethical constraints, bargaining frictions, heterogeneous enforceability, verifier capture, cost endogeneity, imperfect certificates, entry/exit of employers, and general equilibrium. In real markets, worker-paid transfers and any welfare-certification rule require independent feasibility and ethical/legal assessment. No payment by workers or particular policy is recommended.

The relevant literature treats certification as an information and incentive institution: Lizzeri, A. (1999), “Information Revelation and Certification Intermediaries,” RAND Journal of Economics 30(2), 214–231, doi:10.2307/2556078; Albano, G. L. and Lizzeri, A. (2001), “Strategic Certification and Provision of Quality,” International Economic Review 42, 267–283, doi:10.1111/1468-2354.00110. Those studies motivate the distinction between eligibility and incentives, but do not assume our particular gate or validate its numeric parameters. IV-M17 abstracts from strategic behavior by a certifier itself.

The major modeling track is now ready to freeze, subject to independent review. The next milestone should reconcile claims across IV-M01–M17, present the proofs and constructed experiments in a coherent manuscript, explicitly label the scope of each negative and positive result, and obtain a fresh referee assessment. Any empirical validation or imperfect-certification extension should be a separately scoped future study rather than silently enlarging the current model.

### 6. Reproduction

Nine deterministic CSVs encode the policy decisions, attempted tiers and quality covers, the unrestricted counterfactual decisions, attempted tiers and covers, continuous cost brackets, selected legacy anchors, and previous-rival gate diagnostics. Three separate raw-ledger audits independently reconstruct exact admission, all-tier exclusions, continuous certificate coverage, cost monotonicity and fixed witness brackets. The prior model's signed-transfer geometry is preserved and pinned. Twenty-two compiled semantic mutant controls and fourteen evidence tamper probes test the new logic and raw certificate admission. Full qualification regenerates and compares every CSV exactly from a fresh workspace.

The installer verifies the complete frozen predecessor chain, archive identity and payload roster, and runs full qualification before copying. It never writes to the predecessor directories, modifies pre-existing files, stages, commits or publishes.
