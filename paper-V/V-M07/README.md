# Paper V — M07: empirical gate closed NO_ADMISSION
This is a research-only historical milestone. No new empirical observations or participant data. See RESEARCH-NOTE.md, ADMISSION-CONTRACT.md and SOURCE-REGISTER.md. The optional author request is a draft, not sent. The code only reproduces fixed synthetic data and approximate planning calculations. It cannot certify access or scientific correctness of human source judgments; source criteria must be reviewed independently at every new acquisition.

Reproduce in a scratch copy of this directory so generated outputs do not change the installed manifest:
    mkdir -p /tmp/V-M07-reproduce
    cp -R . /tmp/V-M07-reproduce/
    cd /tmp/V-M07-reproduce
    shasum -a 256 -c SHA256SUMS
    python3 -B run.py
    python3 -B -m unittest -v test_synthetic
    Rscript verify.R .
    python3 -B mutation_audit.py

R oracle requires base R only; Python 3 standard library only. Predeclared contract SHA-256 in contract.sha256. Do not run these synthetic formulae on real research tables until design-specific admission and joint uncertainty protocol are independently established. No actual IQ/WM or career rule estimated.
