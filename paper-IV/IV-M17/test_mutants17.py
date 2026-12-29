"""Compile one semantic mutation at a time; each must fail exact fixtures."""
from pathlib import Path
import types
import verify17 as v
P=Path(__file__).with_name('model17.py');original=P.read_text()
CASES=[
('welfare threshold loosened','ALPHA=Q(CFG[\'welfare_retention\'])','ALPHA=Q(9,10)'),
('strict improvement omitted','EPS=Q(CFG[\'strict_employer_improvement\'])','EPS=Q(0)'),
('incumbent actor swapped',"(Q(ref['worker_a_ref']),Q(ref['worker_b_ref']))","(Q(ref['worker_b_ref']),Q(ref['worker_a_ref']))"),
('reservation inherits worker deficits',"(ZERO,ZERO) if w=='reservation'","(Q(ref['worker_a_ref']),Q(ref['worker_b_ref'])) if w=='reservation'"),
('weak uses upper not lower','return F_L+v,','return F_U+v,'),
('weak ties excluded','return F_L+v,','return F_L+v+EPS,'),
('firm cost omitted','return F_L+v,','return F_L,'),
('joint cost omitted','max(J,F_L+a+b)+v','max(J,F_L+a+b)'),
('strong cost omitted','F_U+EPS+v,max','F_U+EPS,max'),
('strong joint expense omitted','max(J,F_U+EPS+a+b)+v','max(J,F_U+EPS+a+b)'),
('weak aggregate guarantee omitted','max(J,F_L+a+b)+v','J+v'),
('strong aggregate guarantee omitted','max(J,F_U+EPS+a+b)+v','J+v'),
('gate uses uncertified lower',"J=ALPHA*Q(ref['joint_upper'])","J=ALPHA*Q(ref['joint_lower'])"),
('adapter weak tie offset omitted',"Q(ref['firm_lower'])+v-EPS","Q(ref['firm_lower'])+v"),
('adapter verification mis-scaled',"joint_lower=Q(ref['joint_upper'])+v/ALPHA","joint_lower=Q(ref['joint_upper'])+v"),
('adapter strong verification omitted',"joint_upper=Q(ref['joint_upper'])+v/ALPHA","joint_upper=Q(ref['joint_upper'])"),
('net double counts expense',"Q(x['firm'])-v,Q(x['joint'])-v","Q(x['firm'])-2*v,Q(x['joint'])-v"),
('net welfare ignores expense',"Q(x['joint'])-v","Q(x['joint'])"),
('slack uses maximum instead of minimum',"return min(Q(x['firm'])-fs,Q(x['joint'])-js)","return max(Q(x['firm'])-fs,Q(x['joint'])-js)"),
('partial tier roster treated as exclusion','set(attempts)==set(alltiers) and all','all'),
('open tier counted as exclusion',"all(x=='EXCLUDED' for x in attempts.values())","all(x!='ACCEPTED' for x in attempts.values())"),
('requires every tier to support adoption',"any(x=='ACCEPTED' for x in attempts.values())","all(x=='ACCEPTED' for x in attempts.values())"),
]
for name,old,new in CASES:
    assert original.count(old)==1,(name,original.count(old))
    x=types.ModuleType('mutant');x.__file__=str(P)
    exec(compile(original.replace(old,new),str(P),'exec'),x.__dict__)
    try:v.run(x)
    except AssertionError:print('KILLED',name,flush=True)
    else:raise AssertionError('surviving mutant: '+name)
print('PASS',len(CASES),'compiled semantic mutants')
