"""Corrupt certificates directly in memory, without consulting the manifest."""
import audit14 as a
import audit_derived as d
import contextlib,io
CASES=[
(a,'survival.csv','wrong delivered low',lambda rs:rs[1].update(rate_lo='1')),
(a,'survival.csv','wrong frozen survival status',lambda rs:rs[0].update(status='CC_NOT_UNIVERSAL')),
(a,'frontier.csv','wrong actual payoff',lambda rs:rs[0].update(firm='1')),
(a,'frontier.csv','wrong retention floor',lambda rs:rs[0].update(floor='1')),
(a,'quality-cover.csv','missing leaf',lambda rs:rs.pop(next(i for i,r in enumerate(rs) if r['kind']=='BOUND'))),
(a,'quality-cover.csv','corrupt threshold',lambda rs:next(r for r in rs if r['kind']=='BOUND').update(threshold='1')),
(a,'quality-cover.csv','wrong closed quality endpoint',lambda rs:next(r for r in rs if r['kind']=='BOUND').update(q_lo='0')),
(a,'quality-cover.csv','wrong nominal piece',lambda rs:rs[0].update(piece='missing')),
(d,'matched-loss.csv','inflated strict loss',lambda rs:rs[0].update(loss_lower='1')),
(d,'survival-summary.csv','false survival counts',lambda rs:rs[0].update(passed='0')),
]
def run():
    for mod,target,label,change in CASES:
        original=mod.read
        def read(p):
            rows=original(p)
            if p==mod.R/target:change(rows)
            return rows
        mod.read=read;denied=False
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                mod.main() if mod is a else mod.run()
        except (AssertionError,KeyError) as e:
            print('REJECTED',label,':',str(e)[:110],flush=True);denied=True
        finally:mod.read=original
        assert denied,label
    print(f'PASS {len(CASES)} semantic certificate/result tamper cases')
if __name__=='__main__':run()
