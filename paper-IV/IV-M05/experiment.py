"""Announced contract screening with complete fixed-rule response correspondence.
No dynamic/global strategy optimization; scenario grids are synthetic."""
from itertools import product,combinations_with_replacement
from dataclasses import replace
import csv
import model as x
import decision as d
W,I,P,S,M,C=x.load()
ROLES=d.RULES
# All worlds at H3 under both record regimes; H5 extensions under private
# records, plus A/shared to probe persistent erroneous record effects.
CONTEXTS=tuple(product(W,(3,),("private_free","shared_record")))+tuple(product(W,(5,),("private_free",)))+(("constructed_A",5,"shared_record"),)
SCREENS=("zero_profit","opportunity_cost","harm_free")
METRICS=("net_U","net_firm","net_joint","E","high_skill","detected","ever_false_upheld","ever_false_shared","any_adverse",
         "bonus","harm_slots","harm_verified","false_signal","false_upheld","process_cost","escalated","actual_output")
PAIR_METRICS=("net_primary_firm","net_worker","net_joint","total_output","bonus_pool_paid","harm_destroyed","monitor_cost","review_cost","credit_cost","false_upheld","expected_false_victims","true_upheld","escalated_slots")
allcols=[*["A_"+k for k in x.IND],*["B_"+k for k in x.IND],*["pair_"+k for k in x.PAIR]]
dcols=[*["delta_A_"+k for k in METRICS],*["delta_B_"+k for k in METRICS],*["delta_pair_"+k for k in PAIR_METRICS]]
def output(z):
    return [*map(x.fmt,(z[0][k] for k in x.IND)),*map(x.fmt,(z[1][k] for k in x.IND)),*map(x.fmt,(z[2][k] for k in x.PAIR))]
def delta(a,b):
    return [*map(x.fmt,(a[0][k]-b[0][k] for k in METRICS)),*map(x.fmt,(a[1][k]-b[1][k] for k in METRICS)),*map(x.fmt,(a[2][k]-b[2][k] for k in PAIR_METRICS))]
def val(q):return "" if q is None else x.fmt(q)
def label(z):return ";".join(a+"|"+b for a,b in z)

def run():
    archive={(r["world"],int(r["H"]),r["institution"],r["scheme"],r["A_rule"],r["B_rule"]):r for r in csv.DictReader(open(x.HERE/"inputs/m04-reference/IV-M04-dynamic-pair-outcomes.csv"))}
    profiles=[];envelopes=[];admission=[];selection=[];contrasts=[];audits=[];full={}
    for name,H,inst in CONTEXTS:
        ctx=(name,H,inst);base=x.v.World(W[name].inst(I[inst]),P[name],S["relative"])
        w=x.World(base,M,C,"legacy_equal")
        fallback=x.evaluate(replace(w,enabled=False,base=replace(base,enabled=False)),H)
        firm_ref=fallback[2]["net_primary_firm"];worker_ref=fallback[0]["net_U"]
        assert worker_ref==fallback[1]["net_U"]
        envs={};matrices={}
        for contract in C:
            ww=replace(w,contract=contract)
            game={}
            for a,b in combinations_with_replacement(ROLES,2):
                z=x.evaluate(ww,H,rules=(a,b));game[a,b]=z
                if a!=b:game[b,a]=(z[1],z[0],z[2])
            for a,b in product(ROLES,repeat=2):
                z=game[a,b];profiles.append((*ctx,contract,a,b,*output(z)))
                if contract.startswith("legacy_"):
                    prior=archive[(*ctx,contract.removeprefix("legacy_"),a,b)]
                    for j,ks,prefix in ((0,x.v.INDIVIDUAL,"A_"),(1,x.v.INDIVIDUAL,"B_"),(2,x.v.PAIR,"pair_")):
                        assert all(x.fmt(z[j][k])==prior[prefix+k] for k in ks),("enabled legacy differs",ctx,contract,a,b)
            e=d.envelope(game);envs[contract]=e;matrices[contract]=game
            envelopes.append((*ctx,contract,len(e.responses),label(e.responses),val(e.firm_low),val(e.firm_high),val(e.worker_low),val(e.joint_low),val(e.joint_high),e.harm_free,e.productive,val(e.false_high),x.fmt(firm_ref),x.fmt(worker_ref)))
        for screen in SCREENS:
            floor=firm_ref if screen=="opportunity_cost" else x.ZERO
            selected,states=d.select(envs,floor,worker_ref,screen=="harm_free")
            for contract,e in envs.items():
                admission.append((*ctx,screen,contract,x.fmt(floor),x.fmt(worker_ref),states[contract],contract in selected))
            selection.append((*ctx,screen,x.fmt(floor),x.fmt(worker_ref),";".join(selected),
                              "SELECTED_AMONG_RESOLVED" if selected else "NO_ADMITTED_PURE_RESPONSE",
                              ";".join(k for k,e in envs.items() if not e.responses),
                              val(max(envs[k].firm_low for k in selected)) if selected else ""))
        for a,b in product(ROLES,repeat=2):
            for new,old in (("relative_intense","relative_light"),("relative_reviewed","relative_intense"),("credited_reviewed","relative_reviewed"),("responsive","relative_light")):
                z=matrices[new][a,b];p=matrices[old][a,b]
                contrasts.append((*ctx,a,b,new,old,*delta(z,p)))
                if new=="credited_reviewed":
                    # Output/state/discipline unchanged when fixed policies
                    # differ only by a paid attribution channel.
                    skip={"bonus","actual_U","actual_firm","actual_wages","credit_cost","net_U","net_firm","net_joint"}
                    for i in (0,1):
                        assert all(z[i][k]==p[i][k] for k in x.IND if k not in skip),("attribution changes nonpay metric",ctx,a,b)
                    assert z[2]["net_worker"]==p[2]["net_worker"]
                    assert z[2]["net_joint"]==p[2]["net_joint"]-z[2]["credit_cost"]
        # Exact observation-independent same-profile checks (not causal
        # statements about equilibrium choice).
        intense=matrices["relative_intense"]["neutral","neutral"];review=matrices["relative_reviewed"]["neutral","neutral"]
        assert intense[2]["expected_false_victims"]>review[2]["expected_false_victims"]>0
        assert intense[0]["detected"]==review[0]["detected"]==0
        assert matrices["responsive"]["neutral","neutral"][2]["escalated_slots"]>0
        full[ctx]=(envs,matrices,firm_ref,worker_ref)
        print(f"PASS profiles and correspondence {name} H={H} {inst}",flush=True)
    for name,inst,contract,rule in product(W,("private_free","shared_record"),("relative_light","relative_intense","relative_reviewed"),("neutral","harm")):
        w=x.World(x.v.World(W[name].inst(I[inst]),P[name],S["relative"]),M,C,contract);c=C[contract]
        s=x.Person(x.v.employed(w.base))
        br=tuple(x.m.transitions(s.base,w.base.base,2,"work"));y=br[0][3][x.v.BF["output"]]
        slot,_=x.slots(w,c,y,y,1,1,rule,"neutral",True)
        rows=x.monitored_rows(w,c,s,2,br,slot,False)
        measure={k:sum(pr*x.ev(e)[k] for l,pr,n,r,u,e,f in rows) for k in x.EXT}
        audits.append((name,inst,contract,rule,*map(x.fmt,(measure[k] for k in x.EXT))))
    # Reported bounded claim witnesses, evaluated after the complete game
    # grid. They are result regressions, not constraints on dynamics.
    selected_counts={k:0 for k in C};no_opportunity=0;responsive_harm=0;responsive_multiple=0
    for ctx,(envs,matrices,firm_ref,worker_ref) in full.items():
        assert envs["credited_reviewed"].responses==(("cooperate","cooperate"),)
        assert envs["relative_intense"].responses==envs["relative_reviewed"].responses==(("improve","improve"),)
        assert envs["legacy_equal"].responses==(("neutral","neutral"),)
        selected,_=d.select(envs,0,worker_ref)
        safe,_=d.select(envs,0,worker_ref,True)
        alternative,opstatus=d.select(envs,firm_ref,worker_ref)
        assert all(z=="FIRM_FLOOR" for z in opstatus.values())
        assert selected==safe and len(selected)==1
        selected_counts[selected[0]]+=1;no_opportunity+=int(not alternative)
        responsive_harm+=int(not envs["responsive"].harm_free)
        responsive_multiple+=int(len(envs["responsive"].responses)>1)
    assert selected_counts["credited_reviewed"]==7 and selected_counts["legacy_relative"]==3
    assert no_opportunity==10 and responsive_harm==7 and responsive_multiple==3
    envs,matrices,firm_ref,worker_ref=full["constructed_A",5,"private_free"]
    co=matrices["credited_reviewed"]["cooperate","cooperate"]
    assert co[0]["net_U"]>worker_ref and 0<co[2]["net_primary_firm"]<firm_ref
    assert co[2]["net_joint"]>2*worker_ref+firm_ref
    assert envs["responsive"].responses==(("improve","improve"),("harm","harm"))
    envs,matrices,firm_ref,worker_ref=full["constructed_A",5,"shared_record"]
    i=matrices["relative_intense"]["neutral","neutral"];r=matrices["relative_reviewed"]["neutral","neutral"]
    assert i[0]["ever_false_upheld"]>r[0]["ever_false_upheld"]>0
    assert i[0]["E"]<r[0]["E"] and i[2]["net_joint"]<r[2]["net_joint"]
    assert i[0]["detected"]==r[0]["detected"]==0
    print("PASS exact reported claim witnesses: complete pure correspondence, selection counts, opportunity-cost refusal, reviewed false discipline and modeled gain/participation conflict.",flush=True)
    dest=x.HERE/"m05-results";dest.mkdir(exist_ok=True)
    x.write(dest/"fixed-profile-outcomes.csv",["world","H","institution","contract","A_rule","B_rule",*allcols],profiles)
    x.write(dest/"pure-response-envelopes.csv",["world","H","institution","contract","pure_count","pure_profiles","firm_low","firm_high","worker_low","joint_low","joint_high","all_harm_free","all_productive","false_victims_high","fallback_firm","fallback_worker"],envelopes)
    x.write(dest/"employer-admission.csv",["world","H","institution","screen","contract","firm_floor","worker_floor","status","selected"],admission)
    x.write(dest/"employer-selection.csv",["world","H","institution","screen","firm_floor","worker_floor","selected_contracts","status","unresolved_contracts","selected_firm_low"],selection)
    x.write(dest/"fixed-contract-contrasts.csv",["world","H","institution","A_rule","B_rule","contract","comparator",*dcols],contrasts)
    x.write(dest/"signal-audits.csv",["world","institution","contract","rule",*x.EXT],audits)
    n=len(CONTEXTS)
    assert (len(profiles),len(envelopes),len(admission),len(selection),len(contrasts),len(audits))==(n*7*16,n*7,n*3*7,n*3,n*4*16,36)
    print(f"PASS {len(profiles)} oriented profiles, {len(envelopes)} correspondence envelopes, {len(admission)} participation decisions, {len(selection)} selections, {len(contrasts)} fixed-contract contrasts, {len(audits)} signal audits.",flush=True)
    return full

if __name__=="__main__":run()
