"""Tamper checks without hash mismatch, using actual independent verifiers."""
import audit13 as a
import audit_derived as d
import contextlib,io
def cases():
    return [
     (a,'quality-cover.csv','missing leaf',lambda rows:rows.pop(next(i for i,r in enumerate(rows) if r['kind']=='BOUND'))),
     (a,'quality-cover.csv','inflated firm threshold',lambda rows:next(r for r in rows if r['kind']=='BOUND').update(threshold='1')),
     (a,'quality-cover.csv','wrong closed quality interval',lambda rows:next(r for r in rows if r['kind']=='BOUND').update(q_lo='0')),
     (a,'frontier.csv','wrong actual payoff',lambda rows:rows[0].update(firm='1')),
     (d,'summary.csv','inflated welfare gain',lambda rows:rows[0].update(joint_gain_lb='1')),
     (d,'frontier-bands.csv','wrong monotone bound',lambda rows:rows[0].update(lower='1')),
     (d,'matched-old99.csv','false matched comparison',lambda rows:rows[0].update(new_lower='1')),
    ]
def run():
    for mod,target,label,change in cases():
        original=mod.read
        def read(p):
            rows=original(p)
            if p==mod.R/target:change(rows)
            return rows
        mod.read=read;denied=False
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                mod.main() if mod is a else mod.run()
        except AssertionError as e:print('REJECTED',label,':',str(e)[:100],flush=True);denied=True
        finally:mod.read=original
        assert denied,label
    print(f'PASS {len(cases())} proof/result tamper cases')
if __name__=='__main__':run()
