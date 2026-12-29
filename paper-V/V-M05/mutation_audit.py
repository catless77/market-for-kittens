"""Bounded semantic mutants; modify only isolated temporary copies."""
import tempfile,subprocess,sys,json
from pathlib import Path
src=Path(__file__).with_name('decision_model.py').read_text()
test=Path(__file__).with_name('test_decision_model.py').read_bytes()
mutants={
 'omit_discount_from_continuation':('out[a]=-cost(self.p,a)+self.p.beta*ev','out[a]=-cost(self.p,a)+ev'),
 'ignore_search_token':('if B>=1:\n            for a in STOP[1:]','if B>=0:\n            for a in STOP[1:]'),
 'reverse_likelihood_fit_signal':('if x[j] else .5-d/2','if not x[j] else .5-d/2'),
 'do_not_shorten_calendar_horizon':('range(p.C-t)','range(p.C)'),
 'omit_outside_flow_from_cost':('d+s*p.o','d'),
 'omit_failure_loss':('search-(1-q)*failure','search'),
 'zero_mentor_skill_transfer':('(3,1),0,.60','(3,0),0,.60'),
 'ignore_zero_probability_condition':('if z>0 else None','if z>=0 else None'),
 'omit_training_cost_in_policy_eval':('expected_cost+=mass*(actual.p.beta**t)*cost(actual.p,a)','expected_cost+=0.'),
 'ignore_actual_model_belief_for_stress':('b=actual.belief(c)','b=actual.prior'),
 'disable_independence_preserving_no_info':('if no_info:return (.5,)*4','if no_info:return (.4,.4,.6,.6)')
}
# Last mutant: no-info solver directly preserves prior, so likelihood alone is unused
# in its recurrence. Detect by testing the public likelihood semantics as well.
roster=[]
for name,(a,b) in mutants.items():
    assert src.count(a)==1,(name,src.count(a))
    with tempfile.TemporaryDirectory() as td:
        p=Path(td);(p/'decision_model.py').write_text(src.replace(a,b));(p/'test_decision_model.py').write_bytes(test)
        r=subprocess.run([sys.executable,str(p/'test_decision_model.py')],cwd=p,capture_output=True,text=True)
        failures=[ln for ln in r.stderr.splitlines() if ln.startswith(('FAIL:','ERROR:'))]
        roster.append(dict(mutant=name,killed=r.returncode!=0,failures=failures))
out=Path(sys.argv[1]);out.write_text(json.dumps(roster,indent=2)+'\n')
print(f'{sum(r["killed"] for r in roster)}/{len(roster)} semantic mutants killed')
assert all(r['killed'] for r in roster)
