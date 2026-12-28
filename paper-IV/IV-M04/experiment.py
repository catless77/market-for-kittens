"""Finite conditional fixed-rule experiment grid, evaluated with exact fractions."""
from itertools import combinations_with_replacement,product
from dataclasses import replace
from fractions import Fraction as Q
import model as x

W,I,P,S=x.load()
ROLES=x.ACTIONS
HORIZONS=(3,5)
INSTITUTIONS=("private_free","shared_record")
METRICS=("actual_U","actual_firm","E","C","high_skill","detected","public_record","actual_output","bonus","harm_verified","harm_exit")
PAIR_METRICS=("joint_modeled","primary_firm","total_output","worker_payoff","harm_destroyed","contest_slots","bonus_pool_paid")
def row(a,c,j):
    return [*map(x.fmt,(a[k] for k in x.INDIVIDUAL)),*map(x.fmt,(c[k] for k in x.INDIVIDUAL)),*map(x.fmt,(j[k] for k in x.PAIR))]
def contrast(now,base):
    a,c,j=now;u,v,k=base
    return [*map(x.fmt,(a[n]-u[n] for n in METRICS)),*map(x.fmt,(c[n]-v[n] for n in METRICS)),*map(x.fmt,(j[n]-k[n] for n in PAIR_METRICS))]
def prefix(cols,p):return [p+k for k in cols]
cols_out=[*prefix(x.INDIVIDUAL,"A_"),*prefix(x.INDIVIDUAL,"B_"),*prefix(x.PAIR,"pair_")]
cols_delta=[*prefix(METRICS,"delta_A_"),*prefix(METRICS,"delta_B_"),*prefix(PAIR_METRICS,"delta_pair_")]

def run():
    results={};oriented=[];deviations=[];relative=[];slots=[];bundle=[]
    contexts=list(product(W,HORIZONS,INSTITUTIONS,S))
    for name,H,inst,scheme in contexts:
        w=x.World(W[name].inst(I[inst]),P[name],S[scheme])
        vals={}
        # Complete 4x4 profiles; symmetric rank reversal is exact under same
        # primitives/initial states. Compute the ten unordered profiles once.
        for a,b in combinations_with_replacement(ROLES,2):
            v=x.evaluate(w,H,rules=(a,b));vals[a,b]=v
            if a!=b:vals[b,a]=(v[1],v[0],v[2])
        for a,b in product(ROLES,repeat=2):
            v=vals[a,b];results[name,H,inst,scheme,a,b]=v
            oriented.append((name,H,inst,scheme,a,b,*row(*v)))
            if a!="neutral":
                deviations.append((name,H,inst,scheme,a,b,"neutral",*contrast(v,vals["neutral",b])))
            if a=="harm":
                deviations.append((name,H,inst,scheme,a,b,"improve",*contrast(v,vals["improve",b])))
        print(f"PASS profiles {name} H={H} {inst} {scheme}",flush=True)
    # Equal-to-relative fixed-policy, matched payout-pool contrasts. Output,
    # state distributions and whole-system payoff must be invariant.
    pay_only={"bonus","actual_U","actual_firm","actual_wages"}
    for name,H,inst in product(W,HORIZONS,INSTITUTIONS):
        for a,b in product(ROLES,repeat=2):
            f=results[name,H,inst,"equal",a,b];r=results[name,H,inst,"relative",a,b]
            for i in (0,1):
                assert all(f[i][k]==r[i][k] for k in x.INDIVIDUAL if k not in pay_only),(name,H,inst,a,b,i)
            assert f[2]==r[2],("fixed-behavior payout scheme changes total",name,H,inst,a,b)
            relative.append((name,H,inst,a,b,*contrast(r,f)))
    # Static coemployment slot audits: all 16 profiles, matched identical low
    # skill and workload, isolated from search and career state transitions.
    for name,scheme in product(W,S):
        w=x.World(W[name],P[name],S[scheme]);s=x.employed(w)
        br=x.m.transitions(s,w.base,1,"work");y=br[0][3][x.BF["output"]]
        for a,b in product(ROLES,repeat=2):
            aa,bb=x.slot_pair(w,y,y,1,1,a,b,True)
            slots.append((name,scheme,a,b,*map(x.fmt,(aa.base_output,aa.score,bb.score,aa.bonus,bb.bonus,aa.cost,bb.cost,aa.harm_sent,bb.harm_sent,aa.cooperation_sent,bb.cooperation_sent))))
    # Cross-mechanism integration, conditional on both choosing a fixed
    # bundle when possible. Full-workload bundles have no extra interaction
    # resource; the neutral and attempted-harm policy must coincide.
    for name,inst,scheme in product(W,INSTITUTIONS,S):
        w=x.World(W[name].inst(I[inst]),P[name],S[scheme])
        H=3
        for plan in ("compatible_authorized","delegation_authorized"):
            plans=(plan,"single")
            f=x.evaluate(w,H,plans,("neutral","neutral"))
            h=x.evaluate(w,H,plans,("harm","neutral"))
            if plan=="compatible_authorized":assert f==h,("full capacity comparator",name,inst,scheme)
            else:assert h[0]["harm_slots"]>0,("provider plan can have residual capacity",name,inst,scheme)
            bundle.append((name,H,inst,scheme,plan,"single","harm","neutral",*contrast(h,f)))
    # Observed finite-grid claim regressions: these are checked AFTER the
    # comparisons, not assumed by the economic dynamics.
    def dif(c,a,b,metric,role=0,comp="neutral"):
        return results[(*c,a,b)][role][metric]-results[(*c,comp,b)][role][metric]
    for scheme in S:
        grid=list(product(W,HORIZONS,INSTITUTIONS,(scheme,)))
        pairs=[(c,b) for c in grid for b in ROLES]
        gains=[(c,b) for c,b in pairs if dif(c,"harm",b,"actual_U")>0]
        losses=[(c,b) for c,b in gains if dif(c,"harm",b,"joint_modeled",2)<0]
        assert len(gains)==len(losses)==(14 if scheme=="relative" else 0)
        neutral_gain=[c for c in grid if dif(c,"harm","neutral","actual_U")>0]
        assert len(neutral_gain)==(4 if scheme=="relative" else 0)
        assert all(dif(c,"harm","neutral","joint_modeled",2)<0 for c in grid)
        assert all(dif(c,"improve","neutral","joint_modeled",2)>0 and dif(c,"cooperate","neutral","joint_modeled",2)>0 for c in grid)
        assert all(dif(c,"cooperate","neutral","actual_U")<0 for c in grid)
        assert all(dif(c,"improve","neutral","actual_U")*(1 if scheme=="relative" else -1)>0 for c in grid)
    A=("constructed_A",5,"private_free","relative")
    n=results[(*A,"neutral","neutral")];h=results[(*A,"harm","neutral")];i=results[(*A,"improve","neutral")];c=results[(*A,"cooperate","cooperate")];hh=results[(*A,"harm","harm")]
    assert h[0]["actual_U"]>i[0]["actual_U"]>n[0]["actual_U"]
    assert h[1]["actual_U"]<n[1]["actual_U"] and h[1]["E"]<n[1]["E"]
    assert h[1]["detected"]==h[1]["public_record"]==0 and h[0]["detected"]>0
    assert hh[0]["actual_U"]<n[0]["actual_U"] and hh[1]["actual_U"]<n[1]["actual_U"]
    assert c[2]["joint_modeled"]>n[2]["joint_modeled"]>h[2]["joint_modeled"]>hh[2]["joint_modeled"]
    print("PASS exact reported claim witnesses; fixed-profile payroll invariance, divergence counts and selected career comparisons.",flush=True)
    dest=x.HERE/"m04-results";dest.mkdir(exist_ok=True)
    x.write(dest/"dynamic-pair-outcomes.csv",["world","H","institution","scheme","A_rule","B_rule",*cols_out],oriented)
    x.write(dest/"matched-deviations.csv",["world","H","institution","scheme","A_rule","B_rule","A_comparator",*cols_delta],deviations)
    x.write(dest/"reward-scheme-contrasts.csv",["world","H","institution","A_rule","B_rule",*cols_delta],relative)
    x.write(dest/"slot-audits.csv",["world","scheme","A_rule","B_rule","base_output_each","actual_output_A","actual_output_B","bonus_A","bonus_B","cost_A","cost_B","harm_A_to_B","harm_B_to_A","cooperation_A_to_B","cooperation_B_to_A"],slots)
    x.write(dest/"bundle-capacity-contrasts.csv",["world","H","institution","scheme","A_bundle","B_bundle","A_rule","A_comparator",*cols_delta],bundle)
    assert (len(oriented),len(deviations),len(relative),len(slots),len(bundle))==(384,384,192,96,24)
    print("PASS 384 oriented profile outcomes, 384 matched deviations, 192 payroll-scheme contrasts, 96 slot audits, 24 bundle capacity contrasts.",flush=True)
    return results

if __name__=="__main__":run()
