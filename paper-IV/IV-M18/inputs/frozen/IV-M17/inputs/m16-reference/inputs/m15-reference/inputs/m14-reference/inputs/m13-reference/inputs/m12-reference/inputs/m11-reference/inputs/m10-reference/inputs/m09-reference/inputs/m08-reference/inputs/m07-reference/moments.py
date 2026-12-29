"""Replay nominal predecessor archive and simulate three counterfactual monitors."""
from itertools import combinations_with_replacement,product
from fractions import Fraction as Q
from kernel import *

def compute():
    b=baseline();floors=floors_for(b);res=[{"schedule":"reviewed",**z} for z in b]
    # Archived IV-M06 rows are consumed unchanged. Recheck all ten no-program
    # floors, independently rederive one asymmetric baseline moment per context.
    idx={(context(z),z["A_rule"],z["B_rule"]):z for z in b}
    for ctx in x.CONTEXTS:
        assert floors[ctx]==x.fallback(ctx)
        z=x.evaluate_moments(x.world(ctx),ctx[1],("cooperate","harm"))
        expect=row(ctx,"cooperate","harm",z,floors[ctx])
        assert {k:str(v) for k,v in expect.items()}==idx[ctx,"cooperate","harm"]
        print("PASS IV-M06 reference asymmetric moments and reservation",*ctx,flush=True)
    for name,mon in catalogue().items():
        if name=="reviewed":continue
        for ctx in x.CONTEXTS:
            w=world(ctx,mon);moment={}
            for a,b in combinations_with_replacement(x.ROLES,2):
                z=x.evaluate_moments(w,ctx[1],(a,b))
                moment[a,b]=z
                if a!=b:moment[b,a]=z.swap()
            # Independent frozen M05 physical and utility evaluator (not M06's moment engine).
            direct=x.x.evaluate(w,ctx[1],rules=("cooperate","harm"))
            assert moment["cooperate","harm"].base==direct
            for a,b in product(x.ROLES,repeat=2):
                z=moment[a,b];line=row(ctx,a,b,z,floors[ctx])
                pp=gameprofile(line,Q(1),Q(1),Q(0))
                assert pp==x.profile(z,Q(1),Q(1),Q(0))
                res.append({"schedule":name,**line})
            print("PASS",name,*ctx,flush=True)
    write(HERE/"m07-results/profile-moments.csv",["schedule",*MOMENT_COLS],res)
    print("PASS",len(res),"oriented rows (160 frozen + 480 alternate); 30 alternate direct asymmetric exact comparisons",flush=True)

if __name__=="__main__":compute()
