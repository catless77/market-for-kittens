from copy import deepcopy
from pathlib import Path
import tempfile
import audit18 as a
s,r,t,p=a.load()
def kill(name,action,expect):
    try:action()
    except AssertionError as e:
        if expect not in str(e):raise AssertionError(f'wrong rejection for {name}: {e}')
        print('KILLED',name,':',e)
    else:raise AssertionError('survived '+name)
def check(spec=s,reg=r,tex=t,paper=p):
    return a.check_editorial(a.H,spec,reg,tex,paper)
def mutate_rec(field,value):
    q=deepcopy(r);q[0][field]=value;return q
check()
kill('altered exact number',lambda:check(reg=mutate_rec('raw_value','0')),'register raw_value')
kill('altered displayed number',lambda:check(reg=mutate_rec('display','100')),'register display')
kill('altered source selector',lambda:check(reg=mutate_rec('selector','[]')),'register selector')
kill('altered scope',lambda:check(reg=mutate_rec('scope','universal real-world law')),'register scope')
kill('missing scalar',lambda:check(reg=r[:-1]),'register roster')
kill('duplicate scalar',lambda:check(reg=r+[r[0]]),'register roster')
kill('altered contributing row count',lambda:check(reg=mutate_rec('matched_rows','999')),'register matched_rows')
kill('manuscript macro overwritten',lambda:check(tex=t.replace('0.25605','9.99999',1)),'macro value')
kill('invented manuscript number',lambda:check(paper=p.replace(r'\M{m1aU}',r'\M{not_a_metric}')),'unknown manuscript metric')
kill('missing claim reference',lambda:check(paper=p.replace(r'\claim{C18}','')),'manuscript claim roster')
q=deepcopy(s);q['metrics'][0]['where'][0][-1]='constructed_B'
kill('wrong selector in claim specification',lambda:check(spec=q),'register selector')
with tempfile.TemporaryDirectory() as d:
    path=Path(d)/'SOURCE-PINS.sha256';path.write_text((a.H/'SOURCE-PINS.sha256').read_text()+'0'*64+'  paper-IV/IV-M18/SHA256SUMS\n')
    kill('extra source pin',lambda:a.source_audit(Path(d),s),'source pin roster')
print('PASS 12 editorial semantic mutations rejected for intended predicates; predecessor solver/admission mutations separately replayed')
