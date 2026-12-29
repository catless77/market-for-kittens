"""Global gated opt-in; costs in the same normalized robust ledger as M16."""
from pathlib import Path
from fractions import Fraction as Q
import json
H=Path(__file__).resolve().parent
REF=H/'inputs/m16-reference'
CFG=json.loads((H/'inputs/design.json').read_text())
ZERO=Q(0);ALPHA=Q(CFG['welfare_retention']);EPS=Q(CFG['strict_employer_improvement'])
KEYS=('group','technology','price','switch_cost','worker_floor')
def floors(ref,w):
    return (ZERO,ZERO) if w=='reservation' else (Q(ref['worker_a_ref']),Q(ref['worker_b_ref']))
def thresholds(ref,w,v):
    """Fixed implementable gate; no oracle of the true welfare supremum.
    Weak test includes ties with the known no-sharing lower bound.
    Strong witness strictly beats the no-sharing certified upper bound.
    Floors in the inherited M16 coordinate system are BEFORE verification."""
    a,b=floors(ref,w)
    F_L=Q(ref['firm_lower']);F_U=Q(ref['firm_upper']);J=ALPHA*Q(ref['joint_upper'])
    return F_L+v,max(J,F_L+a+b)+v,F_U+EPS+v,max(J,F_U+EPS+a+b)+v,a,b
def adapter(ref,w,v):
    """Translate absolute fixed welfare floor and weak tie test to M16.
    This is only a solver coordinate change, checked independently."""
    return dict(firm_lower=Q(ref['firm_lower'])+v-EPS,
                firm_upper=Q(ref['firm_upper'])+v,
                joint_lower=Q(ref['joint_upper'])+v/ALPHA,
                joint_upper=Q(ref['joint_upper'])+v/ALPHA,
                worker_a_ref=Q(ref['worker_a_ref']),worker_b_ref=Q(ref['worker_b_ref']))
def surplus_before(x,ref,w):
    fw,jw,fs,js,a,b=thresholds(ref,w,ZERO)
    return min(Q(x['firm'])-fs,Q(x['joint'])-js)
def net(x,v):
    return Q(x['firm'])-v,Q(x['joint'])-v
def classify(attempts,alltiers):
    if any(x=='ACCEPTED' for x in attempts.values()):return 'ADOPT'
    if set(attempts)==set(alltiers) and all(x=='EXCLUDED' for x in attempts.values()):return 'NO_ADOPT'
    return 'UNRESOLVED'
