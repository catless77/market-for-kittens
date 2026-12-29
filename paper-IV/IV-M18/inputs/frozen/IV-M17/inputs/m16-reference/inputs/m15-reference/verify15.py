"""Targeted economic semantics and a synthetic exact menu, tied and crossing."""
from fractions import Fraction as Q
from pathlib import Path
import tempfile,csv,io,contextlib
import econ15 as ec
import derive15 as d
import audit_derived15 as a
Z=Q(0);O=Q(1)
class Model:
    def pieces(self,d):return ('enabled',d)
def accounting(e=ec):
    n=0
    def ck(v,label):
        nonlocal n
        assert v,label;n+=1
    tier={'name':'fine','radius':'1/1000','weight':'3/5'}
    p=Q(1,1000);c=Q(3,5000)
    ck(e.cost(p,tier)==c,'exact price weight')
    ck(e.cost(Z,tier)==Z,'zero price no cost')
    ck(e.cost(p,dict(tier,weight='0'))==Z,'free tier')
    ck(e.net(Q(9,100),c)==Q(447,5000),'one resource deduction')
    ck(e.net(c,c)==Z,'net participation equality')
    ck(e.admitted({'firm':c,'joint':c},c),'weak participation boundary')
    ck(not e.admitted({'firm':c-Q(1,1000000),'joint':O},c),'firm participation after expense')
    ck(not e.admitted({'firm':O,'joint':c-Q(1,1000000)},c),'joint participation after expense')
    ck(e.thresholds('firm',c,O)==(O,c),'firm objective floor')
    ck(e.thresholds('joint',c,O)==(c,O),'welfare objective floor')
    ck(e.pieces({'name':'off','radius':'0','weight':'0'},Model())==(('off',Z,Z,(Z,Z),(Z,Z)),),'hard off exact zero')
    ck(e.pieces(tier,Model())==('enabled',Q(1,1000)),'positive radius enabled')
    ck(e.pieces({'name':'exact','radius':'0','weight':'1'},Model())==('enabled',Z),'exact enabled distinct from off')
    for bad in [Q(-1,100),Z]:
        try:e.cost(bad,dict(tier,weight='-1'))
        except AssertionError:ck(True,'negative cost or weight refused')
        else:ck(False,'negative cost or weight admitted')
    return n
def menu_fixture(path):
    names=['off','coarse','medium','fine','exact'];weights=[Z,Z,Q(1,5),Q(3,5),O]
    rows=[]
    for p in list(map(Q,d.CFG['prices'])):
        for i,(name,w) in enumerate(zip(names,weights)):
            # Off and coarse tie exactly; exact wins at zero but high-price
            # gross feasible frontier falls with the participation floor.
            base=Q(1,10)+[Z,Z,Q(1,10000),Q(1,5000),Q(3,10000)][i]
            gross=base-(p/10 if i>=2 else Z)-(Q(1,4000) if i==4 and p>0 else Z)
            upper=gross+(Q(1,100000) if i>=2 or p==Q(1,20000) else Z)
            rows.append(dict(group='fixture',technology='fixture',objective='joint',tier=name,price=p,gross_lower=gross,gross_upper=upper,net_lower=gross-w*p,net_upper=upper-w*p))
    with (path/'tier-frontier.csv').open('w',newline='') as f:
        wr=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator='\n');wr.writeheader();wr.writerows(rows)
def menu(module=d):
    with tempfile.TemporaryDirectory() as tmp:
        path=Path(tmp);menu_fixture(path)
        with contextlib.redirect_stdout(io.StringIO()):
            module.generate(path)
            old=a.R;a.R=path
            try:a.run()
            finally:a.R=old
        rows=d.read(path/'menu-frontier.csv')
        assert rows[0]['unique_tier']=='exact','exact low-price optimum'
        assert rows[-1]['possible_tiers']=='off|coarse','retain exact free-tier tie'
        bands=d.read(path/'price-bands.csv')
        assert len(bands)==7,'closed complete price roster'
def run():
    n=accounting();menu();print(f'PASS {n} accounting assertions and independently checked synthetic crossing/tie fixture')
if __name__=='__main__':run()
