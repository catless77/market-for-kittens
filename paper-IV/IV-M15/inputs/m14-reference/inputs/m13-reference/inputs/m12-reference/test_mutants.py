"""Compile one semantic mutation at a time; original targeted assertions
must reject each changed executable, without relying on manifest mismatch.
"""
from pathlib import Path
import types,contextlib,io
import model12 as x
import audit12 as a
import verify12 as verify
cases=[
 ('model12','b[0]-a[0]','a[0]-b[0]','worker team coefficient sign'),
 ('model12','a[1]+q*a[2]','a[1]-q*a[2]','quality payout coefficient sign'),
 ('model12','z.prod and not z.harm','z.prod','harm response omitted'),
 ('model12','z.prod and not z.harm','not z.harm','nonproductive response admitted'),
 ('model12','z.error<=cap and','True and','false-discipline cap omitted'),
 ('model12','joint(z)-fee*z.d>=w','joint(z)-fee*z.d>=-w','welfare eligibility reversed'),
 ('model12','return (target-a)/b','return (target+a)/b','fee inverse algebra'),
 ('model12','if target<0:return None','if target<0:return B','negative fee allowance'),
 ('model12','fee=n.fee(tech(),lo);','fee=n.fee(tech(),hi);','unsound optimistic fee endpoint'),
 ('model12','set([hi,O])','set([lo,O])','unavailable delivered quality endpoint'),
 ('model12','for opts in optional:','for opts in []:','omitted optional disjunction'),
 ('model12','r0,r1=rate;domain=','r0,r1=Z,T;domain=','low-rate interval dropped'),
 ('model12','else:domain=((Z,rate),(P,rate))','else:domain=BOX','fixed team rate dropped'),
 ('model12','a0+t*(b0-a0)','a0-t*(b0-a0)','actual team transfer sign'),
 ('model12','z.f[0]-z.ff-p*z.d-fee*z.d','z.f[0]-z.ff+p*z.d-fee*z.d','actual pool transfer sign'),
 ('audit12','return a*min(f,Q(1,2))+b*max(Z,f-Q(1,2))','return a*min(f,Q(1,2))-b*max(Z,f-Q(1,2))','independent progressive fee'),
 ('audit12','(maxfee-a/2)/(4*b)','(maxfee+a/2)/(4*b)','independent fee inverse'),
 ('audit12','if maxfee<0:return None','if maxfee<0:return B','independent negative fee'),
 ('audit12','price=fee(tech,lo);endpoints','price=fee(tech,hi);endpoints','independent optimistic fee endpoint'),
 ('audit12','endpoints=sorted({hi,O})','endpoints=sorted({lo,O})','independent available quality endpoint'),
 ('audit12','if i==len(optional):return True','if i==0:return True','independent optional disjunction omitted'),
 ('audit12','rl,rh=rate','rl,rh=Z,T','independent rate domain widened'),
 ('audit12','if lo>hi:return None','if lo>=hi:return None','weak singleton pure response omitted'),
 ('audit12','z[5] and not z[6] and z[8]<=cap,','z[5] and not z[6],','independent actual false cap omitted'),
 ('audit12','-price*z[4]-2*k','+price*z[4]-2*k','independent actual fee sign'),
 ('audit12','if max(vals)<0:return ()','if max(vals)<0:return poly','empty clipping admitted'),
]
def run():
    verify.run()
    killed=[]
    for mod,old,new,name in cases:
        orig=x if mod=='model12' else a
        src=Path(orig.__file__).read_text()
        assert old in src,(name,'missing mutation target')
        # In the endpoint case both the optional and forced loops originally
        # specify hi; a single-site mutation intentionally changes just one.
        changed=src.replace(old,new,1)
        mutant=types.ModuleType(mod+'_mutant');mutant.__file__=orig.__file__
        exec(compile(changed,orig.__file__+'::'+name,'exec'),mutant.__dict__)
        try:
            with contextlib.redirect_stdout(io.StringIO()):
                verify.run(mutant,a) if mod=='model12' else verify.run(x,mutant)
        except AssertionError as e:
            print('KILLED',name,':',str(e)[:100],flush=True);killed.append(name)
        else:
            print('SURVIVED',name,flush=True)
    assert len(killed)==len(cases),('surviving semantic mutants',set(z[3] for z in cases)-set(killed))
    print(f'PASS {len(killed)} compiled semantic mutants')
if __name__=='__main__':run()
