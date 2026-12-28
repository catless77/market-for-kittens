# II-M29 sources and provenance

M28 is the numerical baseline. Its complete manifest was checked
against the installed and local copies. The M29 package includes
the manifest-bound selected M28 inputs: exact anchors, mixed
queries, master membership and pure constituent rules and weights;
older inherited inputs and reference kernels remain unchanged.
No empirical data or new market parameters enter M29.

Methodological context consulted 2026-12-28:

- Barnhart, C., Johnson, E. L., Nemhauser, G. L., Savelsbergh,
  M. W. P., and Vance, P. H. (1998). Branch-and-Price:
  Column Generation for Solving Huge Integer Programs.
  Operations Research 46(3), 316–329.
  https://econpapers.repec.org/article/inmoropre/v_3a46_3ay_3a1998_3ai_3a3_3ap_3a316-329.htm
  General method context for branch-and-bound with implicit
  pricing. M29's history masks, dual certificates and finite-world
  relaxation are specified here; no problem data or solver code
  are imported.

- Regan, K., and Boutilier, C. (2010). Robust Policy Computation
  in Reward-uncertain MDPs using Nondominated Policies.
  https://www.cs.toronto.edu/~cebly/Papers/Regan_Boutilier_aaai10.pdf
  Context for policies under reward uncertainty and minimax
  regret. Their formulation is not the M29 separate-guarantee,
  fixed-hidden-world model and no estimate is transported.

The mathematical cost identity and branch-cover proof are derived
in MODEL.md. All parameter values, benchmark weights, distress cap,
and support are inherited constructed restrictions. Nothing here
establishes real-world deceptive or truthful strategy payoffs. No
human peer-review claim is made.
