"""Compile one semantic mutation at a time; no hash-rejection oracle."""
from pathlib import Path
import types,contextlib,io,tempfile,shutil
import audit_derived15 as ad
import econ15 as e,derive15 as d,verify15 as v
CASES=[
('e','return price*weight','return price','ignores mode-specific price weight'),
('e','return price*weight','return 2*price*weight','charges reliability twice'),
('e','return gross-c','return gross+c','turns resource cost into subsidy'),
('e','return gross-c','return gross-2*c','double net cost'),
('e',"z['firm']>=c and z['joint']>=c","z['firm']>=0 and z['joint']>=c",'checks gross firm participation'),
('e',"z['firm']>=c and z['joint']>=c","z['firm']>=c and z['joint']>=0",'checks gross welfare participation'),
('e',"z['firm']>=c and z['joint']>=c","z['firm']>c and z['joint']>=c",'rejects valid weak participation equality'),
('e',"return (target,c) if obj=='firm' else (c,target)","return (target,Z) if obj=='firm' else (c,target)",'drops welfare net floor'),
('e',"return (target,c) if obj=='firm' else (c,target)","return (target,c) if obj=='firm' else (Z,target)",'drops firm net floor'),
('e',"return (('off',Z,Z,(Z,Z),(Z,Z)),)","return model.pieces(Z)",'hard off allows positive rate'),
('e',"return model.pieces(d)","return model.pieces(Z)",'enabled radius silently removed'),
('e',"assert weight>=Z","assert True",'negative cost weight accepted'),
('d','U=max(uu.values())','U=min(uu.values())','wrong menu upper aggregation'),
('d','if uu[n]>=L','if uu[n]>L','excludes exact-tied tier'),
('d','paidL-freeU','paidL-freeL','overstates guaranteed paid gain'),
('d','paidU-freeL','paidU-freeU','understates possible paid gain'),
('d','Q(pair(j,hi)[\'gross_lower\'])','Q(pair(j,lo)[\'gross_lower\'])','uses cheaper-price witness throughout band'),
('d','Q(pair(n,lo)[\'gross_upper\'])','Q(pair(n,hi)[\'gross_upper\'])','uses expensive-price upper throughout band'),
('d','min(difference(j,n,lo),difference(j,n,hi))>0','max(difference(j,n,lo),difference(j,n,hi))>0','one endpoint substituted for uniform dominance'),
('d','min(difference(j,n,lo),difference(j,n,hi))>0','min(difference(j,n,lo),difference(j,n,hi))>=0','weak inequality wrongly excludes ties'),
]
def run():
    v.run();killed=[]
    for mod,old,new,name in CASES:
        orig=e if mod=='e' else d
        src=Path(orig.__file__).read_text();assert old in src,name
        mutant=types.ModuleType('mutant_'+mod);mutant.__file__=orig.__file__
        exec(compile(src.replace(old,new,1),orig.__file__+'::'+name,'exec'),mutant.__dict__)
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                if mod=='e':v.accounting(mutant)
                else:
                    v.menu(mutant)
                    # Supplement small targeted fixtures with the actual
                    # frozen tier-prices to exercise close threshold bands.
                    with tempfile.TemporaryDirectory() as tmp:
                        path=Path(tmp);shutil.copyfile(d.H/'m15-results/tier-frontier.csv',path/'tier-frontier.csv')
                        mutant.generate(path);orig=ad.R;ad.R=path
                        try:ad.run()
                        finally:ad.R=orig
        except AssertionError as ex:print('KILLED',name,':',str(ex)[:90]);killed.append(name)
        else:print('SURVIVED',name)
    assert len(killed)==len(CASES),set(r[3] for r in CASES)-set(killed)
    print(f'PASS {len(killed)} compiled semantic mutants')
if __name__=='__main__':run()
