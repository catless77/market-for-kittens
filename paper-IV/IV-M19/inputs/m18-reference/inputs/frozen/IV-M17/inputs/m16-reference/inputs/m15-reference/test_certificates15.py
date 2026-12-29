"""Semantic tampering of evidence, not manifest-based rejection."""
import audit15 as a,audit_derived15 as d
import contextlib,io
CASES=[
(a,'tier-frontier.csv','wrong reliability cost',lambda r:r[0].update(cost='1')),
(a,'tier-frontier.csv','hard off nominal changed',lambda r:r[0].update(team_rate='1/100')),
(a,'tier-frontier.csv','invented source upper',lambda r:r[0].update(source_upper='1')),
(a,'tier-frontier.csv','net deduction omitted',lambda r:next(z for z in r if z['cost']!='0').update(net_lower='1')),
(a,'tier-frontier.csv','wrong actual firm surplus',lambda r:r[0].update(firm='1')),
(a,'conditional-cover.csv','missing leaf',lambda r:r.pop(0)),
(a,'conditional-cover.csv','wrong closed quality endpoint',lambda r:next(z for z in r if z['kind']=='BOUND').update(q_lo='0')),
(a,'conditional-cover.csv','false inherited bound',lambda r:next(z for z in r if z['kind']=='BOUND').update(kind='FROZEN',threshold='1')),
(d,'menu-frontier.csv','invented unique tier',lambda r:r[0].update(unique_tier='off')),
(d,'price-bands.csv','unverified interval dominance',lambda r:r[0].update(excluded_by='coarse:exact')),
(d,'switches.csv','false break-even threshold',lambda r:r[0].update(smallest_tested_strict_free_price='0')),
]
def run():
    for mod,target,name,change in CASES:
        orig=mod.read
        def read(p):
            rows=orig(p)
            if p==mod.R/target:change(rows)
            return rows
        mod.read=read
        rejected=False
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                mod.main() if mod is a else mod.run()
        except (AssertionError,KeyError) as ex:print('REJECTED',name,':',str(ex)[:100],flush=True);rejected=True
        finally:mod.read=orig
        assert rejected,name
    print(f'PASS {len(CASES)} semantic evidence tamper cases')
if __name__=='__main__':run()
