# Pure base-R functions. Values are scenario quantities, not empirical estimates.
MARK <- "CONDITIONAL_SCENARIO_NOT_ESTIMATE"

numeric_finite <- function(x, label) {
  if (!is.numeric(x) || length(x) == 0L || any(!is.finite(x)))
    stop(label, ": finite numeric values required", call. = FALSE)
  invisible(x)
}
prob <- function(x, label) {
  numeric_finite(x, label)
  if (any(x < 0 | x > 1)) stop(label, ": must be in [0,1]", call. = FALSE)
  invisible(x)
}
nonneg <- function(x, label) {
  numeric_finite(x, label)
  if (any(x < 0)) stop(label, ": must be nonnegative", call. = FALSE)
  invisible(x)
}
positive <- function(x, label) {
  numeric_finite(x, label)
  if (any(x <= 0)) stop(label, ": must be positive", call. = FALSE)
  invisible(x)
}
scalar <- function(x, label) {
  numeric_finite(x, label)
  if (length(x) != 1L) stop(label, ": must be scalar", call. = FALSE)
  invisible(x)
}
compatible <- function(...) {
  sizes <- lengths(list(...))
  if (length(unique(sizes[sizes != 1L])) > 1L)
    stop("inputs must have compatible lengths (scalar or equal length)", call. = FALSE)
}
# Reported cases treated as a count constructed under the stated assumptions:
# authentic cases = students enrolled * placement * review coverage * multiplicity.
implied_enrollment <- function(reported, placement, coverage, authentic_fraction = 1,
                               multiplicity = 1) {
  compatible(reported, placement, coverage, authentic_fraction, multiplicity)
  nonneg(reported, "reported")
  prob(placement, "placement"); positive(placement, "placement")
  prob(coverage, "coverage"); positive(coverage, "coverage")
  prob(authentic_fraction, "authentic_fraction")
  positive(multiplicity, "multiplicity")
  if (any(multiplicity < 1)) stop("multiplicity must be >= 1", call. = FALSE)
  placements <- reported * authentic_fraction / (coverage * multiplicity)
  data.frame(implied_placements = placements, implied_enrollment = placements / placement)
}
# Two-class simplification: only dissatisfied students produce negative published
# reviews and only non-dissatisfied students produce positive published reviews.
negative_q <- function(complaint, settlement, verification = 1) {
  compatible(complaint, settlement, verification)
  prob(complaint, "complaint"); prob(settlement, "settlement")
  prob(verification, "verification")
  complaint * (1 - settlement) * verification
}
published_negative_share <- function(dissatisfied, q_negative, q_positive) {
  compatible(dissatisfied, q_negative, q_positive)
  prob(dissatisfied, "dissatisfied"); prob(q_negative, "q_negative")
  prob(q_positive, "q_positive")
  n <- dissatisfied * q_negative
  den <- n + (1 - dissatisfied) * q_positive
  if (any(den == 0)) stop("no expected published reviews: fraction undefined", call. = FALSE)
  n / den
}
implied_dissatisfaction <- function(observed_share, q_negative, q_positive) {
  compatible(observed_share, q_negative, q_positive)
  prob(observed_share, "observed_share")
  prob(q_negative, "q_negative"); positive(q_negative, "q_negative")
  prob(q_positive, "q_positive"); positive(q_positive, "q_positive")
  observed_share * q_positive /
    ((1 - observed_share) * q_negative + observed_share * q_positive)
}
tariff_break_even <- function(upfront, contingent, collection, discount) {
  compatible(upfront, contingent, collection, discount)
  nonneg(upfront, "upfront"); positive(contingent, "contingent")
  prob(collection, "collection"); positive(collection, "collection")
  prob(discount, "discount"); positive(discount, "discount")
  upfront / (contingent * collection * discount)
}
acquisition_cost <- function(spend, leads, admission, conversion) {
  compatible(spend, leads, admission, conversion)
  nonneg(spend, "spend"); positive(leads, "leads")
  prob(admission, "admission"); positive(admission, "admission")
  prob(conversion, "conversion"); positive(conversion, "conversion")
  customers <- leads * admission * conversion
  data.frame(expected_customers = customers, acquisition_cost_rub = spend / customers)
}
incremental_quality_margin <- function(success_fee, delta_p, collection, discount,
                                       cost_premium, reputation = 0, royalty_success = 0) {
  compatible(success_fee, delta_p, collection, discount, cost_premium, reputation,
             royalty_success)
  nonneg(success_fee, "success_fee"); prob(delta_p, "delta_p")
  prob(collection, "collection"); prob(discount, "discount")
  nonneg(cost_premium, "cost_premium"); nonneg(reputation, "reputation")
  prob(royalty_success, "royalty_success")
  success_fee * delta_p * collection * discount * (1 - royalty_success) +
    reputation - cost_premium
}
unit_economics <- function(upfront, fee, p, collection, discount, refund_p, refund_frac,
                           delivery, other = 0, royalty_upfront = 0, royalty_success = 0) {
  compatible(upfront, fee, p, collection, discount, refund_p, refund_frac,
             delivery, other, royalty_upfront, royalty_success)
  nonneg(upfront, "upfront"); nonneg(fee, "fee")
  prob(p, "p"); prob(collection, "collection"); prob(discount, "discount")
  prob(refund_p, "refund_p"); prob(refund_frac, "refund_frac")
  nonneg(delivery, "delivery"); nonneg(other, "other")
  prob(royalty_upfront, "royalty_upfront"); prob(royalty_success, "royalty_success")
  retained_upfront <- upfront * (1 - refund_p * refund_frac)
  collected_success_pv <- fee * p * collection * discount
  transaction_fee_pv <- retained_upfront * royalty_upfront +
    collected_success_pv * royalty_success
  margin <- retained_upfront + collected_success_pv - transaction_fee_pv - delivery - other
  data.frame(retained_upfront_rub = retained_upfront,
             collected_success_pv_rub = collected_success_pv,
             transaction_fee_pv_rub = transaction_fee_pv,
             unit_contribution_rub = margin)
}
# Static, exogenous two-or-more provider visibility allocation. Not an auction
# pricing rule, strategic bid optimizer, or market equilibrium.
market_policy <- function(providers, policy) {
  if (!is.data.frame(providers) || nrow(providers) < 2L ||
      anyDuplicated(providers$provider_id) || any(is.na(providers$provider_id)))
    stop("at least two uniquely identified providers required", call. = FALSE)
  if (!is.data.frame(policy) || nrow(policy) != 1L)
    stop("one policy row required", call. = FALSE)
  weight <- policy$paid_weight
  scalar(weight, "paid_weight"); prob(weight, "paid_weight")
  scalar(policy$bid_scale, "bid_scale"); nonneg(policy$bid_scale, "bid_scale")
  scalar(policy$lead_pool, "lead_pool"); nonneg(policy$lead_pool, "lead_pool")
  nonneg(providers$organic_score, "organic_score")
  nonneg(providers$bid_rub, "bid_rub")
  nonneg(providers$subscription_rub, "subscription_rub")
  nonneg(providers$capacity, "capacity")
  prob(providers$admission, "admission"); prob(providers$purchase, "purchase")
  organic <- providers$organic_score
  if (sum(organic) <= 0) stop("positive total organic score required", call. = FALSE)
  bids <- providers$bid_rub * policy$bid_scale
  if (weight > 0 && sum(bids) <= 0)
    stop("positive bids required for paid visibility", call. = FALSE)
  paid_share <- if (weight == 0) rep(0, nrow(providers)) else bids / sum(bids)
  visibility <- (1 - weight) * organic / sum(organic) + weight * paid_share
  leads <- policy$lead_pool * visibility
  prospective <- leads * providers$admission * providers$purchase
  customers <- pmin(prospective, providers$capacity)
  ue <- unit_economics(providers$upfront_rub, providers$success_fee_rub,
                       providers$placement, providers$collection, providers$discount,
                       providers$refund_probability, providers$refund_fraction,
                       providers$delivery_cost_rub, providers$other_variable_rub,
                       policy$royalty_upfront, policy$royalty_success)
  transaction <- customers * ue$transaction_fee_pv_rub
  contribution <- customers * ue$unit_contribution_rub
  fixed <- providers$subscription_rub + bids
  data.frame(policy_id = policy$policy_id, provider_id = providers$provider_id,
             visibility_share = visibility, expected_leads = leads,
             potential_customers = prospective, expected_customers = customers,
             capacity_unserved = prospective - customers,
             expected_eventual_placements = customers * providers$placement,
             unit_contribution_rub = ue$unit_contribution_rub,
             fixed_marketing_and_subscription_rub = fixed,
             cohort_net_contribution_pv_rub = contribution - fixed,
             platform_receipts_pv_rub = fixed + transaction)
}
