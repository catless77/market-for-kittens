# II-M01: pure static, single-opportunity employment funnel.
# The symbols q and r specify CONDITIONAL transition probabilities.
gate <- function(test, code, message = code) {
  if (!isTRUE(test)) stop(paste0(code, ": ", message), call. = FALSE)
  invisible(TRUE)
}

prob <- function(x) is.numeric(x) && length(x) == 1L &&
  is.finite(x) && x >= 0 && x <= 1

funnel <- function(p, q, r) {
  gate(all(vapply(list(p,q,r), prob, logical(1))), "M01_PROB_DOMAIN")
  c(none = 1-p, rejected = p*q,
    early_exit = p*(1-q)*(1-r), sustained = p*(1-q)*r)
}

utility <- function(mass, payoff, fixed_cost = 0, skill = 0) {
  gate(is.numeric(mass) && identical(names(mass),
    c("none","rejected","early_exit","sustained")) &&
    all(is.finite(mass)) && all(mass >= 0) &&
    abs(sum(mass)-1) <= 1e-12, "M01_MASS_DOMAIN")
  gate(is.numeric(payoff) && identical(names(mass), names(payoff)) &&
       all(is.finite(payoff)) && length(fixed_cost) == 1L &&
       is.numeric(fixed_cost) && is.finite(fixed_cost) && fixed_cost >= 0 &&
       length(skill) == 1L && is.numeric(skill) && is.finite(skill) &&
       skill >= 0, "M01_PAYOFF_DOMAIN")
  gate(length(payoff) == 4L, "M01_PAYOFF_DOMAIN")
  sum(mass*payoff) - fixed_cost + skill
}

# Preserve all ties. Tolerance only addresses floating-point representation;
# no claim that near ties in data are statistically distinguishable.
is_best <- function(x, tol = 1e-12) {
  gate(is.numeric(x) && length(x) > 0L && all(is.finite(x)), "M01_DECISION_DOMAIN")
  abs(x-max(x)) <= tol
}

# Weak-world weight w, strong-world weight 1-w. No probability is estimated.
# Given differences D1 and D2, D(w) = D2 + w*(D1-D2).
affine_frontier <- function(d1, d2, tol = 1e-12) {
  gate(is.numeric(d1) && is.numeric(d2) && length(d1)==1L && length(d2)==1L && all(is.finite(c(d1,d2))),
       "M01_FRONTIER_DOMAIN")
  slope <- d1 - d2
  if (abs(slope) <= tol) {
    return(list(slope=slope, tie_weight=NA_real_,
       status=if (abs(d2)<=tol) "ALL_TIE" else "NO_TIE"))
  }
  w <- -d2/slope
  if (w < -tol || w > 1+tol) return(list(slope=slope, tie_weight=NA_real_, status="NO_TIE"))
  w <- max(0,min(1,w))
  if (abs(w) <= tol) w <- 0
  if (abs(1-w) <= tol) w <- 1
  list(slope=slope, tie_weight=w, status=if(w==0 || w==1) "BOUNDARY_TIE" else "INTERIOR_TIE")
}
