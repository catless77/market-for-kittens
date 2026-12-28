"""Independent state-mass calculation and checks for IV-M01."""
from collections import defaultdict
from copy import deepcopy
from fractions import Fraction as F
from functools import lru_cache
import csv
from pathlib import Path
import model

B=F(17,20)
HERE=Path(__file__).resolve().parent
W=model.load_worlds()
checks=0
def check(condition,msg):
    global checks
    if not condition:
        raise AssertionError(msg)
    checks+=1

@lru_cache(None)
def tag_probability(mask, j, b):
    # Independent labeled-person queue: recurse over seven explicitly distinct
    # rivals and one tag; mask tracks remaining rivals.
    if j<=0 or b<=0:
        return F(0)
    remaining=[i for i in range(7) if mask & (1<<i)]
    denom=1+2*len(remaining)
    result=F(1,denom)
    for i in remaining:
        p=F(21,40) if i<4 else F(261,400)
        remainder=mask^(1<<i)
        result+=F(2,denom)*(p*tag_probability(remainder,j-1,b-1)+
                            (1-p)*tag_probability(remainder,j,b-1))
    return result

def independent_anchor():
    a=tag_probability(127,3,5)
    return a*F(87,200),a*F(9,160)

def reference(world,policy,H):
    # Aggregate states (occupation status, cash, skill, entry, flag,
    # detection), no paths; calculate rewards and occupancy via marginal mass.
    claim, action = policy.split("_",1)
    a=world["application"][claim]
    h,f=independent_anchor() if a.get("paper_ii_anchor") else (F(a["hire"]), F(a["flag"]))
    state=defaultdict(F)
    for p,key in [(h,("career",2,False,True,False,False)),
                  (f,("search",2,False,False,True,False)),
                  (1-h-f,("search",2,False,False,False,False))]:
        state[key]+=p
    U=-F(a["worker_cost"])-f*F(world["flag_loss"])
    firm=-F(a["firm_cost"])
    wages=output=F(0)
    occupancy=h
    K=F(0)
    for t in range(2,H+1):
        next_state=defaultdict(F)
        stay_mass=F(0)
        discount=B**(t-1)
        for (z,c,high,ever,flag,det),m in state.items():
            if z!="career":
                outside=z=="outside"
                U+=m*discount*(F(".18") if outside else F(".08"))
                next_state[("outside",c+1 if outside else c-1,high,ever,flag,det)]+=m
                continue
            a=world["work"][action]
            sk="high" if high else "low"
            d=F(world["sanction"][claim][action])
            stays=(1-d)*F(a["stay_"+sk])
            sep=1-d-stays
            learns=F(0) if high else F(a["learn"])
            w=F(world["wage"])
            y=F(a["output_"+sk])
            U+=m*discount*(w-F(a["effort_cost"])-(sep+d)*F(world["separation_loss"])-d*F(world["detected_worker_loss"]))
            firm+=m*discount*(y-w-F(world["monitor_cost"])-(sep+d)*F(world["firm_separation_cost"])-d*F(world["detected_firm_cost"]))
            wages+=m*discount*w
            output+=m*discount*y
            for prob,key in [(d,("search",c+1,high,ever,flag,True)),
                             (sep,("search",c+1,high,ever,flag,det)),
                             (stays*(1-learns),("career",c+1,high,ever,flag,det)),
                             (stays*learns,("career",c+1,True,ever,flag,det))]:
                next_state[key]+=m*prob
            stay_mass+=m*stays
        state=next_state
        occupancy+=stay_mass
        K=stay_mass
    E=J=flag_mass=detect_mass=high_mass=F(0)
    for (z,c,high,ever,flag,det),m in state.items():
        check(c>=0,"reference cash")
        E+=m*(z=="career"); J+=m*ever
        flag_mass+=m*flag; detect_mass+=m*det; high_mass+=m*high
        U+=m*B**H*((F("1.15") if z=="career" else F(".10") if z=="outside" else F(0))+
                   (F(".18") if high and z!="outside" else F(0)))
    check(sum(state.values())==1,"reference mass")
    return dict(E=E,J=J,C=occupancy/H,T=J,K=K,FRESH=E-K,D=F(0),
                flag=flag_mass,detected=detect_mass,high_skill=high_mass,
                U=U,firm=firm,joint=U+firm,wages=wages,output=output)

def raises(f,label):
    try:
        f()
    except ValueError:
        check(True,label)
    else:
        raise AssertionError(label)

def main():
    check(model.baseline_kernel()==independent_anchor(),"independent labeled queue")
    total, paths = model.evaluate(W["II_M38_anchor"],"truthful_compliant",3,True)
    with (HERE/"inputs"/"II-M38-worked-example.csv").open() as f:
        source={r["path"]:r for r in csv.DictReader(f)}
    check(len(paths)==len(source)==5,"baseline branch count")
    for s,values in paths:
        row=source["-".join(s.path)]
        for k,val in [("probability",s.mass),*[(k,values[k]) for k in ("E","J","C","T","D","U")]]:
            check(abs(val-F(row[k]))<=F(1,10**14),f"baseline {row['path']} {k}")
    check(total["FRESH"]==0 and total["K"]==total["E"],"anchor retention identity")
    raises(lambda:model.evaluate(W["II_M38_anchor"],"inaccurate_compliant",3),"anchor is not extrapolated")
    for name,w in W.items():
        ps=["truthful_compliant"] if name=="II_M38_anchor" else list(model.POLICIES)
        for H in (1,3,6,9):
            for p in ps:
                v=model.evaluate(w,p,H)
                r=reference(w,p,H)
                for k in model.METRICS:
                    check(v[k]==r[k],f"reference {name} {H} {p} {k}")
                check(v["E"]<=v["J"] and v["E"]==v["K"]+v["FRESH"],"retention")
                check(v["detected"]<=v["J"] and v["flag"]+v["J"]<=1,"events")
                check(v["joint"]==v["U"]+v["firm"] and v["D"]==0,"accounting and liquidity")
                if p=="truthful_compliant":
                    check(v["detected"]==0,"no verified violation")
            if len(ps)>1:
                for p,q in [("truthful_compliant","truthful_hidden"),("inaccurate_compliant","inaccurate_hidden")]:
                    a,b=model.evaluate(w,p,H),model.evaluate(w,q,H)
                    check(a["J"]==b["J"] and a["flag"]==b["flag"],"posthire action cannot change hiring")
                    if H==1:
                        check(a==b,"no posthire action before hire")
    # Transfer cancellation: shift wage, no kernel changes.
    w=deepcopy(W["constructed_A"])
    v=model.evaluate(w,"truthful_hidden",6)
    w["wage"]="2.25"
    x=model.evaluate(w,"truthful_hidden",6)
    check(x["U"]>v["U"] and x["firm"]<v["firm"] and x["joint"]==v["joint"],"wage transfer cancellation")
    # Null-mechanism collapse: all differences removed.
    w=deepcopy(W["constructed_A"])
    w["application"]["inaccurate"]=deepcopy(w["application"]["truthful"])
    w["work"]["hidden"]=deepcopy(w["work"]["compliant"])
    w["sanction"]={c:{a:"0" for a in ("compliant","hidden")} for c in ("truthful","inaccurate")}
    for p in model.POLICIES:
        check(model.evaluate(w,p,6)==model.evaluate(w,"truthful_compliant",6),"null mechanism collapse")
    # Constructed counterexamples; no claims about parameter prevalence.
    for name,H,p,du,dj in [
        ("constructed_A",3,"inaccurate_compliant",1,1),
        ("constructed_A",3,"truthful_hidden",1,-1),
        ("constructed_B",3,"inaccurate_compliant",-1,-1),
        ("constructed_C",3,"inaccurate_hidden",1,-1),
        ("constructed_C",9,"inaccurate_hidden",-1,-1),
    ]:
        w=W[name]; b=model.evaluate(w,"truthful_compliant",H); a=model.evaluate(w,p,H)
        check((a["U"]-b["U"])*du>0 and (a["joint"]-b["joint"])*dj>0,"counterexample signs")
    w=deepcopy(W["constructed_A"]); w["application"]["truthful"]["hire"]="1"
    raises(lambda:model.evaluate(w,"truthful_compliant",3),"reject nonconserving application")
    w=deepcopy(W["constructed_A"]); w["sanction"]["truthful"]["hidden"]="1.1"
    raises(lambda:model.evaluate(w,"truthful_hidden",3),"reject invalid detection")
    print(f"PASS {checks} exact or tolerance-aware assertions; independent state-mass and labeled-queue replay.")
if __name__=="__main__":
    main()
