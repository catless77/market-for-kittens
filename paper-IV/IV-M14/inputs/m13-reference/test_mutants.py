"""Compiled semantic mutants; hash mismatch is never the rejection oracle."""
from pathlib import Path
import types,contextlib,io
import model13 as m
import audit13 as a
import verify13 as v
cases=[
 ('m','lowers=[(Z,hi,Z)]','lowers=[(Z,Z,Z)]','projection lower quality dropped'),
 ('m','uppers=[(Z,O,Z)]','uppers=[(Z,Q(2),Z)]','projection upper quality widened'),
 ('m','if d==0:vert.append((a,b,c))','if d==0:pass','vertical deviation omitted'),
 ('m','sub(u,l) for l in lowers','sub(l,u) for l in lowers','elimination comparison reversed'),
 ('m','g.aff(l,c)<=0','g.aff(l,c)<0','strict complement admits ties'),
 ('m','strict=(scale(l,-1),)','ls=(scale(l,-1),)','weak complement instead of strict'),
 ('m','z[5] and not z[6]','z[5]','harm response flag removed'),
 ('m','z[5] and not z[6]','not z[6]','productive response flag removed'),
 ('m','z[8]<=cap and','True and','error cap removed'),
 ('m','z[3]-fee*z[4]>=jt','z[3]+fee*z[4]>=jt','welfare fee added'),
 ('m','scale(l,2)),(ft,Z,Z)) for l in ds','scale(l,1)),(ft,Z,Z)) for l in ds','signing only deducted once'),
 ('m','if full:\n','if False:\n','all-band implications omitted'),
 ('m','if ep[e] is None:continue','if ep[e] is None:ep[e]=()','missing endpoint accepted'),
 ('m','state(BOX if rate is None else ((Z,rate),(P,rate)))','state(BOX)','rate restriction dropped'),
 ('a','(Z,-h,O,Z)','(Z,Z,O,Z)','independent quality floor dropped'),
 ('a','(Z,O,-O,Z)','(Z,Q(2),-O,Z)','independent quality upper widened'),
 ('a','if l[2]==0]','if False]','independent vertical comparison omitted'),
 ('a','mul(l,-u[2])','mul(l,u[2])','independent crossed sign'),
 ('a','max(val(l,x) for x in p)<=0','max(val(l,x) for x in p)<0','independent strict tie admitted'),
 ('a','mul(d,2))) for d in deficits','mul(d,1))) for d in deficits','independent signing amount'),
 ('a','if f is None or min(val(f,p) for p in BOX)<0:imp.append((proj,f))','if False:imp.append((proj,f))','independent projected implications omitted'),
 ('a','if ls is None:continue','if ls is None:ls=()','independent endpoint omission'),
 ('a','BOX if menu==\'continuous\' else ((Z,Z),(P,Z))','BOX','independent zero menu widened'),
]
def run():
    v.run();killed=[]
    for mod,old,new,name in cases:
        orig=m if mod=='m' else a
        src=Path(orig.__file__).read_text();assert old in src,(name,'no target')
        mutant=types.ModuleType('mutant_'+mod);mutant.__file__=orig.__file__
        exec(compile(src.replace(old,new,1),orig.__file__+'::'+name,'exec'),mutant.__dict__)
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                v.run(mutant,a) if mod=='m' else v.run(m,mutant)
        except AssertionError as e:print('KILLED',name,':',str(e)[:80],flush=True);killed.append(name)
        else:print('SURVIVED',name,flush=True)
    assert len(killed)==len(cases),set(c[3] for c in cases)-set(killed)
    print(f'PASS {len(killed)} compiled semantic mutants')
if __name__=='__main__':run()
