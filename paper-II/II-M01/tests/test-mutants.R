# Diagnostic-specific probes against actual output verification and input gates.
source("R/model.R"); source("R/scenarios.R")
source("tests/oracle.R")
oracle <- ref_build()
args <- commandArgs(trailingOnly=TRUE)
out <- if(length(args))args[1] else "expected"
n_mut <- 0L
fail_with <- function(expr,code,label) {
  e <- tryCatch({force(expr);NULL},error=identity)
  if(!inherits(e,"error") || !startsWith(conditionMessage(e),paste0(code,":")))
    stop("ESCAPED OR WRONG DIAGNOSTIC: ",label," expected ",code," got ",
      if(is.null(e)) "success" else conditionMessage(e),call.=FALSE)
  cat("REJECTED:",label,"[",code,"]\n")
  n_mut <<- n_mut+1L
}
inputs<-read_inputs("config")
f<-inputs$funnel; p<-inputs$payoffs
validate_inputs(f,p); verify_config("config")
verify_artifacts(out,oracle)
input_mut <- function(label,code,change) {
  z<-change(f,p); fail_with(validate_inputs(z[[1]],z[[2]]),code,label)
}
input_mut("duplicate_world_strategy","M01_FUNNEL_KEYS",function(f,p){f[2,]<-f[1,];list(f,p)})
input_mut("missing_world_strategy","M01_FUNNEL_KEYS",function(f,p)list(f[-1,],p))
input_mut("unknown_strategy_label","M01_FUNNEL_KEYS",function(f,p){f$strategy[1]<-"Z";list(f,p)})
input_mut("invalid_conditional_probability","M01_INPUT_PROB_BP",function(f,p){f$rejection_bp[2]<-10001;list(f,p)})
input_mut("fractional_basis_point","M01_INPUT_PROB_BP",function(f,p){f$retention_bp[2]<-9000.5;list(f,p)})
input_mut("nonfinite_probability","M01_INPUT_PROB_BP",function(f,p){f$rejection_bp[2]<-NA;list(f,p)})
input_mut("duplicate_valuation","M01_PAYOFF_KEYS",function(f,p){p[2,]<-p[1,];list(f,p)})
input_mut("negative_fixed_cost","M01_INPUT_PAYOFF_MILLI",function(f,p){p$cost_milli[6]<- -1;list(f,p)})
input_mut("mislabelled_employment_objective","M01_SUSTAIN_OBJECTIVE",function(f,p){p$skill_milli[1]<-1;list(f,p)})
fail_with({z<-f;z$opportunity_bp[6]<-3100;generate(z,p)},"M01_FACTORIAL_COMMON_P","factorial_opportunity_confound")
fail_with({z<-f;z$retention_bp[z$world=="W2" & z$strategy=="V"]<-8900;generate(z,p)},"M01_FACTORIAL_COMMON_V","factorial_comparator_drift")

# Valid alternative input is allowed by the generator but must not pass the
# frozen witnessed example verifier as if it were the original screenshot.
d<-tempfile("m01-input-");dir.create(d)
z<-f;z$opportunity_bp[z$strategy=="P"]<-1600
write.csv(z,file.path(d,"funnel.csv"),row.names=FALSE)
write.csv(p,file.path(d,"payoffs.csv"),row.names=FALSE)
invisible(generate(read_inputs(d)$funnel,read_inputs(d)$payoffs))
fail_with(verify_config(d),"M01_CONFIG_FUNNEL_opportunity_bp","valid_counterfactual_input_claimed_canonical")
unlink(d,recursive=TRUE)

out_mut <- function(label,file,code,change) {
  d<-tempfile("m01-output-");dir.create(d)
  on.exit(unlink(d,recursive=TRUE))
  stopifnot(all(file.copy(list.files(out,full.names=TRUE),d)))
  x<-read.csv(file.path(d,file),stringsAsFactors=FALSE,check.names=FALSE)
  y<-change(x)
  if(is.null(y)) unlink(file.path(d,file))
  else write.csv(y,file.path(d,file),row.names=FALSE,na="NA")
  fail_with(verify_artifacts(d,oracle),code,label)
}
out_mut("duplicate_output_key","funnel.csv","M01_VERIFY_FUNNEL_KEYS",function(x){x[2,]<-x[1,];x})
out_mut("screen_rejection_used_unconditionally","funnel.csv","M01_VERIFY_FUNNEL_rejected",function(x){x$rejected[1]<-x$rejection_cond[1];x})
out_mut("retention_condition_erased","funnel.csv","M01_VERIFY_FUNNEL_sustained",function(x){x$sustained[1]<-x$opportunity[1]*x$retention_cond[1];x})
out_mut("wrong_mass_but_preserved_total","funnel.csv","M01_VERIFY_FUNNEL_none",function(x){x$none[1]<-x$none[1]-.01;x$early_exit[1]<-x$early_exit[1]+.01;x})
out_mut("collapse_two_worlds","utility.csv","M01_VERIFY_UTILITY_KEYS",function(x){x$world[x$world=="W2"]<-"W1";x})
out_mut("fixed_payoff_ignored","utility.csv","M01_VERIFY_UTILITY_utility",function(x){i<-x$objective=="constructed_net";x$utility[i]<-x$sustained[i];x})
out_mut("regret_sign_inverted","utility.csv","M01_VERIFY_UTILITY_regret",function(x){x$regret<- -x$regret;x})
out_mut("conditional_winner_flipped","utility.csv","M01_VERIFY_UTILITY_best",function(x){x$best[1]<-!x$best[1];x})
out_mut("maximin_conflated_with_minimax_regret","decision_summary.csv","M01_VERIFY_DECISION_minimax_regret",function(x){x$minimax_regret<-x$maximin;x})
out_mut("numeric_tie_weight_drift","world_weight_frontier.csv","M01_VERIFY_FRONTIER_tie_weight_W1",function(x){i<-!is.na(x$tie_weight_W1);x$tie_weight_W1[i]<-.5;x})
out_mut("no_cross_as_false_root","world_weight_frontier.csv","M01_VERIFY_FRONTIER_tie_weight_W1",function(x){x$tie_weight_W1[1]<-0;x})
out_mut("factorial_noncrossed_cells_removed","factorial.csv","M01_VERIFY_FACTORIAL_KEYS",function(x)x[x$q_level==x$r_level,])
out_mut("scale_frontier_erased","scale_frontier.csv","M01_VERIFY_SCALE_FRONTIER_tie_scale",function(x){x$tie_scale[!is.na(x$tie_scale)]<-0;x})
out_mut("fixed_cost_scaled_to_zero","common_scale.csv","M01_VERIFY_SCALE_utility",function(x){i<-x$scale_bp==0 & x$objective=="constructed_net";x$utility[i]<-0;x})
out_mut("zero_opportunity_tie_broken","common_scale.csv","M01_VERIFY_SCALE_best",function(x){i<-which(x$scale_bp==0 & x$objective=="sustain_only");x$best[i[1]]<-FALSE;x})
out_mut("missing_output_table","common_scale.csv","M01_VERIFY_INVENTORY",function(x)NULL)
cat("PASS: ",n_mut," distinct diagnostic-specific mutants rejected; clean controls passed.\n",sep="")
