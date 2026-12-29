"""Semantic tamper probes, not manifest-hash rejections."""
import audit16 as a,audit_derived16 as d,audit_challenge16 as ch
import contextlib,io
CASES=[
(a,'reference.csv','wrong sensitivity employer upper',lambda r:r[0].update(firm_upper='1')),
(a,'reference.csv','wrong actor-specific anchor guarantee',lambda r:r[0].update(worker_b_ref='1')),
(a,'alignment.csv','wrong weak outside threshold',lambda r:r[0].update(firm_weak='0')),
(a,'alignment.csv','invented bill-only bound',lambda r:r[0].update(source_upper='0')),
(a,'alignment.csv','wrong actual signed payment',lambda r:next(z for z in r if z['verdict']=='ACCEPTED').update(transfer='0')),
(a,'quality-cover.csv','missing weak exclusion leaf',lambda r:r.pop(0)),
(a,'quality-cover.csv','wrong closed quality endpoint',lambda r:next(z for z in r if z['kind']=='EXCLUDED').update(q_lo='0')),
(d,'transfer-intervals.csv','invented least-charge transfer',lambda r:r[0].update(h_max='0')),
(d,'rival-witnesses.csv','invented rival surplus',lambda r:r[0].update(rival_firm='1')),
(ch,'global-challenge.csv','wrong known rival floor',lambda r:r[0].update(firm_weak='0')),
(ch,'global-cover.csv','missing uniform-rule exclusion leaf',lambda r:r.pop(0)),
(ch,'global-cover.csv','incorrect uniform-rule branch endpoint',lambda r:next(z for z in r if z['kind']=='EXCLUDED').update(q_hi='0')),
]
def run():
    for mod,target,name,change in CASES:
        orig=mod.read
        def read(p):
            rows=orig(p)
            if p==mod.R/target:change(rows)
            return rows
        mod.read=read;denied=False
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                mod.main() if mod is a else mod.run()
        except (AssertionError,KeyError) as ex:print('REJECTED',name,':',str(ex)[:100],flush=True);denied=True
        finally:mod.read=orig
        assert denied,name
    print(f'PASS {len(CASES)} semantic evidence tamper cases')
if __name__=='__main__':run()
