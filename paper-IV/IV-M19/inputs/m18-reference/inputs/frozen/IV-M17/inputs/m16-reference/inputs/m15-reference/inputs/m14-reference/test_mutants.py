"""Recompile each individually changed module; semantic tests, not hashes."""
from pathlib import Path
import model14 as m,audit14 as a,verify14 as v
import types,contextlib,io
CASES=[
('m','max(Z,s-d),min(T,s+d)','s-d,min(T,s+d)','no lower clipping'),
('m','max(Z,s-d),min(T,s+d)','max(Z,s-d),s+d','no upper clipping'),
('m',"('middle',d,T-d,(-d,O),(d,O))","('middle',d,T-d,(Z,O),(d,O))",'middle lower nominal instead of delivered'),
('m',"('right',T-d,T,(-d,O),(T,Z))","('right',T-d,T,(-d,O),(d,O))",'right upper unclipped'),
('m','if c==0:vert.append((a,b,Z))','if c==0:pass','vertical constraint dropped'),
('m','sub(u,l) for l in ll','sub(l,u) for l in ll','crossed projection inequality'),
('m','ll=[(lower[0],Z,lower[1])]','ll=[(Z,Z,Z)]','missing delivered lower'),
('m','uu=[(upper[0],Z,upper[1])]','uu=[(T,Z,Z)]','missing delivered upper'),
('m','if ep[e] is None:continue','if ep[e] is None:ep=tuple(() for _ in ep)','missing corner accepted'),
('m','if full:\n','if False:\n','all-band implications omitted'),
('m','scale(l,2)),(ft,Z,Z)) for l in d]','scale(l,1)),(ft,Z,Z)) for l in d]','signing only once'),
('m','for r in (rl,rh))\n        j.append','for r in (rl,))\n        j.append','ignores worst upper rate'),
('m','if g.intersect(rect,ls):','if False:','weak pure tie discarded'),
('m','if k_fixed is None else k_fixed','if True else k_fixed','fixed transfer silently reoptimized'),
('m','Z<=s<=T and B<=q<=O','Z<=s<=O and B<=q<=O','nominal rate domain widened'),
('a','(-rl[0],Z,-rl[1],O)','(Z,Z,Z,O)','independent missing lower'),
('a','(rh[0],Z,rh[1],-O)','(T,Z,Z,-O)','independent missing upper'),
('a','if l[3]==0]','if False]','independent vertical omitted'),
('a','mul(l,-r[3])','mul(l,r[3])','independent projection sign'),
('a','if ls is None:continue','if ls is None:ls=()','independent missing mandatory corner accepted'),
('a','mul(d,2))) for d in deficits','mul(d,1))) for d in deficits','independent single signing'),
('a','if f is None or min(val(f,p) for p in box)<0:imp.append((proj,f))','if False:imp.append((proj,f))','independent all-band implications omitted'),
('a','for r in (rl,rh))\n        jj.append','for r in (rl,))\n        jj.append','independent ignores worst rate'),
('a','if a.intersect(rect,[(l[0]+l[1]*p,l[2],l[3]) for l in devs(game,ab)]):','if False:','independent weak tie discarded'),
('a','Z<=s<=T and B<=q<=O','Z<=s<=O and B<=q<=O','independent nominal domain widened'),
]
def run():
    v.run();killed=[]
    for mod,old,new,name in CASES:
        orig=m if mod=='m' else a
        src=Path(orig.__file__).read_text();assert old in src,(name,'no target')
        mutant=types.ModuleType('mutant_'+mod);mutant.__file__=orig.__file__
        exec(compile(src.replace(old,new,1),orig.__file__+'::'+name,'exec'),mutant.__dict__)
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                v.run(mutant,a) if mod=='m' else v.run(m,mutant)
        except AssertionError as e:print('KILLED',name,':',str(e)[:80],flush=True);killed.append(name)
        else:print('SURVIVED',name,flush=True)
    assert len(killed)==len(CASES),set(c[3] for c in CASES)-set(killed)
    print(f'PASS {len(killed)} compiled semantic mutants')
if __name__=='__main__':run()
