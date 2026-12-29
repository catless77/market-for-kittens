# Paper V / V-M05
Status: H5 conditional decision model qualified; no empirical calibration or personalized career recommendation. The fixed design is MODEL-CONTRACT.md; exact derivation, findings and limits in RESEARCH-NOTE.md. All outputs are illustrative simulated decision calculations, no participant rows.

Reproduce from a fresh private/scratch output directory (Python 3.14.7 standard library, R 4.5.3 base):
    
    export LC_ALL=C LANG=C
    OUT="$(mktemp -d)"
    python3 test_decision_model.py
    python3 run_experiment.py "$OUT"
    python3 make_oracle_cases.py "$OUT"
    python3 witness_stress.py "$OUT"
    python3 mutation_audit.py "$OUT/mutation-audit.json"
    Rscript --vanilla verify_model.R "$OUT"
    Rscript --vanilla make_figures.R "$OUT"

Compare regenerated numerical CSV/JSON with sealed equivalents (floating-point/platform tolerance; PNG typography may differ). Scenario tables, one-shot benchmark, two maps, reference, witnesses, stress results, independent boundary roster and figures are all flat files so installer exact inventory can be verified. No hidden real-data fitting, no empirical likelihood, no IQ cutoff. The secondary witness stress is expressly illustrative post-grid; reference stress and locked main grid remain unchanged.
