"""Semantic tampering of result/certificate data, independent of file hashes."""
import audit12 as a
import contextlib,io
original=a.read
cases=[
 ('quality-cover.csv','missing leaf',lambda rows:rows.pop(next(i for i,r in enumerate(rows) if r['level']=='199/200' and r['menu']=='continuous' and r['kind']=='EXCLUDED'))),
 ('quality-cover.csv','increased objective threshold',lambda rows:next(r for r in rows if r['level']=='199/200' and r['menu']=='continuous' and r['kind']=='EXCLUDED').update(threshold='1')),
 ('quality-cover.csv','wrong quality partition',lambda rows:next(r for r in rows if r['level']=='199/200' and r['menu']=='continuous' and r['kind']=='EXCLUDED').update(q_lo='0')),
 ('frontier.csv','wrong actual team reward',lambda rows:next(r for r in rows if r['level']=='199/200' and r['menu']=='continuous').update(team_rate='0')),
 ('frontier-bands.csv','reversed continuum bound',lambda rows:rows[0].update(lower=rows[0]['upper'])),
 ('comparison.csv','inflated relative objective share',lambda rows:rows[0].update(new_share_lb='1')),
]
def run():
    for target,label,mutate in cases:
        def read(p):
            rows=original(p)
            if p==a.R/target:mutate(rows)
            return rows
        a.read=read
        denied=False
        try:
            with contextlib.redirect_stdout(io.StringIO()):a.main()
        except AssertionError as e:
            print('REJECTED',label,':',str(e)[:100],flush=True);denied=True
        finally:a.read=original
        assert denied,label
    print(f'PASS {len(cases)} certificate/data tamper cases')
if __name__=='__main__':run()
