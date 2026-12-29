"""Compiled semantic mutations of primary and independent code."""
from pathlib import Path
import types,contextlib,io
import model16 as m,audit16 as a,verify16 as v
CASES=[
('m','-min(K,c/2)','-min(K,c)','charges total bill to each worker'),
('m','-min(K,c/2)','-c/2','drops individual transfer bound'),
('m',"else -K","else Z",'surplus contribution removed'),
('m','max(hmin,wa-w[0],wb-w[1])','max(hmin,wb-w[1])','actor A guarantee ignored'),
('m','max(hmin,wa-w[0],wb-w[1])','max(hmin,wa-w[0])','actor B guarantee ignored'),
('m','max(hmin,wa-w[0],wb-w[1])','max(wa-w[0],wb-w[1])','minimum transfer bound omitted'),
('m','return f-2*h-c,j-c,w[0]+h,w[1]+h','return f-h-c,j-c,w[0]+h,w[1]+h','one worker contribution missing'),
('m','return f-2*h-c,j-c,w[0]+h,w[1]+h','return f-2*h+c,j-c,w[0]+h,w[1]+h','resource cost sign wrong'),
('m','return f-2*h-c,j-c,w[0]+h,w[1]+h','return f-2*h-c,j-2*c,w[0]+h,w[1]+h','joint cost deducted twice'),
('m','not hmin<=h<=K','not -K<=h<=K','fixed contribution cap bypassed'),
('m','or w1<wa or w2<wb','or w1<Z or w2<Z','worker guarantee bypassed'),
('m','if g.intersect(rect,[(a+b*p,e,t) for a,b,t,e in x.deviations(game,ab)]):return None','if False:return None','actual weak alternative admitted'),
('m','m.eligible(z,fee,jt+c,cap,coop)','m.eligible(z,fee,jt,cap,coop)','ignores cost on welfare floor'),
('m','(ft+c,Z,Z)) for l in d]','(ft,Z,Z)) for l in d]','ignores firm resource cost at corner'),
('m','if forced_firms:', 'if False:', 'cross-scenario common transfer relaxed'),
('m','if ep[e] is None:continue','if ep[e] is None:ep=tuple(() for _ in ep)','missing mandatory corner admitted'),
('m','if f is None or min(g.aff(f,p) for p in box)<0:univers.append((proj,f))','if False:univers.append((proj,f))','interior response implications dropped'),
('a','F=prefa-c-2*h','F=prefa-c-h','raw contribution counted once'),
('a','J=pj-c','J=pj+c','raw resource cost sign wrong'),
('a','a.allowed(z[1],fee,jt+c,cap)','a.allowed(z[1],fee,jt,cap)','raw welfare expense omitted'),
('a','u.plus((ft+c,Z,Z),u.mul(d,2))','u.plus((ft,Z,Z),u.mul(d,2))','raw firm corner expense omitted'),
('a','if mandatory:','if False:','raw common transfer constraints omitted'),
('a','if ls is None:continue','if ls is None:ls=()','raw missing corner admitted'),
('a','if f is None or min(u.val(f,p) for p in box)<0:imp.append((proj,f))','if False:imp.append((proj,f))','raw interior weak profile implication dropped'),
]
def run():
    v.run();killed=[]
    for mod,old,new,name in CASES:
        orig=m if mod=='m' else a
        src=Path(orig.__file__).read_text();assert old in src,name
        mutant=types.ModuleType('mutant_'+mod);mutant.__file__=orig.__file__
        changed=src.replace(old,new,-1 if 'welfare floor' in name or 'welfare expense' in name else 1)
        if name=='raw welfare expense omitted':changed=changed.replace('a.allowed(z,fee,jt+c,cap)','a.allowed(z,fee,jt,cap)')
        exec(compile(changed,orig.__file__+'::'+name,'exec'),mutant.__dict__)
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                v.run(mutant,a) if mod=='m' else v.run(m,mutant)
        except AssertionError as ex:print('KILLED',name,':',str(ex)[:90]);killed.append(name)
        else:print('SURVIVED',name)
    assert len(killed)==len(CASES),set(r[3] for r in CASES)-set(killed)
    print(f'PASS {len(killed)} compiled semantic mutants')
if __name__=='__main__':run()
