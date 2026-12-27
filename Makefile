.PHONY: check model
check:
	Rscript --vanilla tests/test.R
model:
	Rscript --vanilla run.R

.PHONY: check-m2 model-m2 check-all
check-m2:
	Rscript --vanilla tests/test-m2.R
model-m2:
	Rscript --vanilla run-m2.R
check-all: check check-m2

.PHONY: check-m3 model-m3 check-complete
check-m3:
	Rscript --vanilla tests/test-m3.R
model-m3:
	Rscript --vanilla run-m3.R
check-complete: check-all check-m3

.PHONY: check-m4 model-m4 model-m4-comparators
check-m4:
	Rscript --vanilla tests/test-m4.R
model-m4:
	Rscript --vanilla run-m4.R
model-m4-comparators:
	Rscript --vanilla run-m4-comparators.R
check-complete: check-m4

.PHONY: check-m4-wave2 model-m4-wave2
check-m4-wave2:
	Rscript --vanilla tests/test-m4-wave2.R
model-m4-wave2:
	Rscript --vanilla run-m4-wave2.R
check-complete: check-m4-wave2

.PHONY: check-m5 model-m5 mutate-m5 verify-m5
check-m5:
	Rscript --vanilla tests/test-m5.R
model-m5:
	Rscript --vanilla run-m5.R
mutate-m5:
	Rscript --vanilla tests/mutate-m5.R
verify-m5:
	ruby tests/verify-m5-output.rb results-m5
check-complete: check-m5

.PHONY: check-m6 check-m6-admission model-m6 mutate-m6 verify-m6
check-m6:
	Rscript --vanilla tests/test-m6.R
check-m6-admission:
	Rscript --vanilla tests/test-m6-admission.R results-m5
model-m6:
	Rscript --vanilla run-m6.R results-m5 results-m6
mutate-m6:
	Rscript --vanilla tests/mutate-m6.R
verify-m6:
	ruby tests/verify-m6-output.rb results-m6 results-m5
check-complete: check-m6

.PHONY: check-m7 check-m7-admission model-m7 mutate-m7 verify-m7
check-m7:
	Rscript --vanilla tests/test-m7.R
check-m7-admission:
	Rscript --vanilla tests/test-m7-admission.R results-m5 results-m6
model-m7:
	Rscript --vanilla run-m7.R results-m5 results-m6 results-m7
mutate-m7:
	Rscript --vanilla tests/mutate-m7.R
verify-m7:
	ruby tests/verify-m7-traces.rb results-m7 results-m6 results-m5
	Rscript --vanilla tests/verify-m7-output.R results-m7 results-m6
check-complete: check-m7

.PHONY: check-m8 check-m8-admission model-m8 mutate-m8 verify-m8
check-m8:
	Rscript --vanilla tests/test-m8.R
check-m8-admission:
	Rscript --vanilla tests/test-m8-admission.R results-m5 results-m6 results-m7
model-m8:
	Rscript --vanilla run-m8.R results-m5 results-m6 results-m7 results-m8
mutate-m8:
	Rscript --vanilla tests/mutate-m8.R
verify-m8:
	ruby tests/verify-m8-traces.rb results-m8 results-m6 results-m5 results-m7
	Rscript --vanilla tests/verify-m8-output.R results-m8 results-m5 results-m6 results-m7
check-complete: check-m8

.PHONY: check-m9 check-m9-admission model-m9 mutate-m9 verify-m9
check-m9:
	Rscript --vanilla tests/test-m9.R
check-m9-admission:
	Rscript --vanilla tests/test-m9-admission.R results-m5
model-m9:
	Rscript --vanilla run-m9.R results-m5 results-m9
mutate-m9:
	Rscript --vanilla tests/mutate-m9.R
verify-m9:
	ruby tests/verify-m9-traces.rb results-m9 results-m5
	Rscript --vanilla tests/verify-m9-output.R results-m9 results-m5
check-complete: check-m9

.PHONY: check-m10 check-m10-admission model-m10 mutate-m10 verify-m10
check-m10:
	Rscript --vanilla tests/test-m10.R
check-m10-admission:
	Rscript --vanilla tests/test-m10-admission.R results-m5
model-m10:
	Rscript --vanilla run-m10.R results-m5 results-m10
mutate-m10:
	Rscript --vanilla tests/mutate-m10.R
verify-m10:
	Rscript --vanilla tests/verify-m10-output.R results-m10 results-m5
	ruby tests/verify-m10-traces.rb results-m10
check-complete: check-m10

.PHONY: check-m11 check-m11-admission model-m11 mutate-m11 verify-m11
check-m11:
	Rscript --vanilla tests/test-m11.R
check-m11-admission:
	Rscript --vanilla tests/test-m11-admission.R .
model-m11:
	Rscript --vanilla run-m11.R . results-m11
mutate-m11:
	Rscript --vanilla tests/mutate-m11.R
verify-m11:
	Rscript --vanilla tests/verify-m11-output.R results-m11 .
check-complete: check-m11

.PHONY: check-m12 check-m12-admission model-m12 mutate-m12 verify-m12
check-m12:
	Rscript --vanilla tests/test-m12.R
check-m12-admission:
	Rscript --vanilla tests/test-m12-admission.R .
model-m12:
	Rscript --vanilla run-m12.R . results-m12
mutate-m12:
	Rscript --vanilla tests/mutate-m12.R
verify-m12:
	Rscript --vanilla tests/verify-m12-output.R results-m12 .
check-complete: check-m12

.PHONY: check-m13 check-m13-admission check-m13-firewall model-m13 mutate-m13 verify-m13
check-m13:
	Rscript --vanilla tests/test-m13.R
check-m13-admission:
	Rscript --vanilla tests/test-m13-admission.R .
check-m13-firewall:
	Rscript --vanilla tests/test-m13-firewall.R .
model-m13:
	Rscript --vanilla run-m13.R . results-m13
mutate-m13:
	Rscript --vanilla tests/mutate-m13.R
verify-m13:
	Rscript --vanilla tests/verify-m13-output.R results-m13 .
check-complete: check-m13

.PHONY: check-m14 mutate-m14 model-m14 verify-m14 check-m14-export
check-m14:
	Rscript --vanilla tests/test-m14.R
mutate-m14:
	Rscript --vanilla tests/mutate-m14.R
model-m14:
	Rscript --vanilla run-m14.R . results-m14
verify-m14:
	cd results-m14/public-package && Rscript --vanilla verify-package.R && Rscript --vanilla verify.R expected
check-m14-export:
	Rscript --vanilla tests/test-m14-export.R . results-m14
check-complete: check-m14
