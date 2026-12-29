"""Generate exact profile moments, complete budget arrangements and witnesses."""
from itertools import product,combinations_with_replacement
from fractions import Fraction as Q
import csv,json
import model as x
import regions as r

def exact(z):return str(z)
def arange(z):return (str(z.lo),str(z.hi),int(z.lc),int(z.hc)) if z else ("","","","")
def matches(base,row):
    for o,keys,pre in zip(base,(x.x.IND,x.x.IND,x.x.PAIR),("A_","B_","pair_")):
        for k in keys:
            assert x.fmt(o[k])==row[pre+k],("archived M05 parity",pre,k)
def moments():
    ref=x.HERE/"inputs/m05-reference/IV-M05-fixed-profile-outcomes.csv"
    arc={(z["world"],int(z["H"]),z["institution"],z["A_rule"],z["B_rule"]):z for z in csv.DictReader(open(ref)) if z["contract"]=="credited_reviewed"}
    assert len(arc)==160
    responses={(z["world"],int(z["H"]),z["institution"]):z["pure_profiles"] for z in csv.DictReader(open(x.HERE/"inputs/m05-reference/IV-M05-pure-response-envelopes.csv")) if z["contract"]=="credited_reviewed"}
    out={};floors={};rows=[];reduction=[]
    for ctx in x.CONTEXTS:
        w=x.world(ctx);H=ctx[1];game={};floors[ctx]=x.fallback(ctx)
        for a,b in combinations_with_replacement(x.ROLES,2):
            z=x.evaluate_moments(w,H,(a,b));game[a,b]=z
            if a!=b:game[b,a]=z.swap()
        nominal={}
        for a,b in product(x.ROLES,repeat=2):
            z=game[a,b];matches(z.base,arc[(*ctx,a,b)])
            p=x.profile(z,Q(1),Q(1),Q(0));u,c,f=z.base
            assert p.a.at(x.POOL)==u["net_U"] and p.b.at(x.POOL)==c["net_U"] and p.firm.at(x.POOL)==f["net_primary_firm"] and p.joint.at(x.POOL)==f["net_joint"]
            nominal[a,b]=p
            reduction.append((*ctx,a,b,2*len(x.x.IND)+len(x.x.PAIR),"EXACT_NOMINAL_LEDGER_AND_ARCHIVE_DECIMAL"))
            rows.append((*ctx,a,b,*map(exact,(z.exposure,z.raw_a,z.raw_b,z.credit_a,z.credit_b,z.team_output,
                u["net_U"]-u["bonus"],c["net_U"]-c["bonus"],f["net_primary_firm"]+f["bonus_pool_paid"],f["net_joint"],
                f["monitor_cost"]+f["review_cost"],f["expected_false_victims"],*floors[ctx])),
                int(p.harm),int(p.productive),int(p.cooperative)))
        assert ";".join(a+"|"+b for a,b in r.pure(nominal,x.POOL))==responses[ctx]
        # Independent exact frozen evaluator for one asymmetric representative
        # per context, separate from the archive decimal check.
        assert game["cooperate","harm"].base==x.x.evaluate(w,H,rules=("cooperate","harm"))
        out[ctx]=game
        print("PASS exact moments and original M05 response",*ctx,flush=True)
    dest=x.HERE/"m06-results";dest.mkdir(exist_ok=True)
    x.write(dest/"IV-M05-credit-reduction.csv",["world","H","institution","A_rule","B_rule","inherited_metrics","verdict"],reduction)
    x.write(dest/"payoff-moments.csv",["world","H","institution","A_rule","B_rule","eligible_discounted_slots","raw_A","raw_B","credit_A","credit_B","team_output","worker_A_before_bonus","worker_B_before_bonus","firm_before_bonus","joint_nominal","monitor_review_cost","expected_false_victims","worker_reservation","firm_reservation","joint_reservation","harm","productive","mutual_cooperation"],rows)
    return out,floors

def settings():
    d=json.loads((x.HERE/"inputs/design.json").read_text())
    assert tuple(map(Q,d["budget_range"]))==(0,r.MAX_POOL) and Q(d["transfer_cap_per_worker"])==r.TRANSFER_CAP
    for g in d["groups"]:
        ctx=g["contexts"]
        if ctx=="H3_all":ctx=[z for z in x.CONTEXTS if z[1]==3]
        elif ctx=="H5_private":ctx=[z for z in x.CONTEXTS if z[1]==5 and z[2]=="private_free"]
        else:ctx=list(map(tuple,ctx))
        yield g["name"],ctx,list(map(Q,g["accuracy"])),list(map(Q,g["cost_scale"])),Q(g["false_cap"]),list(map(Q,d["team_rates"]))

def design(out,floors):
    regions=[];summary=[];chosen=[];witnesses=[]
    for name,contexts,qualities,costs,cap,teams in settings():
        group_candidates=[]
        for rate in teams:
            scenarios=[]
            for ctx,q,c in product(contexts,qualities,costs):
                label="/".join(map(str,(*ctx,q,c)))
                u,f,j=floors[ctx]
                game={k:x.profile(z,q,c,rate) for k,z in out[ctx].items()}
                scenarios.append((label,game,u,f))
            counts={};candidates=[]
            # monitoring cost scales firm payoff only: breakpoints are safely
            # deduplicated by using all scenario games; equality roots retained.
            for index,cell in enumerate(r.cells(g for _,g,_,_ in scenarios)):
                status,region,wit,resp=r.analyze(cell,scenarios,cap)
                counts[status]=counts.get(status,0)+1
                sig=";".join(n+":"+",".join(a+"|"+b for a,b in rr) for n,rr in resp)
                regions.append((name,str(rate),index,len(scenarios),str(cap),*arange(cell),status,*arange(region),
                    *([*map(str,wit[:7]),int(wit[7])] if wit else [""]*8),sig))
                if wit:
                    p,k,h,wm,fm,jm,err,co=wit
                    candidate=(rate,index,region,wit,scenarios,resp)
                    candidates.append(candidate);group_candidates.append(candidate)
            summary.append((name,str(rate),len(scenarios),str(cap),sum(counts.values()),counts.get("FEASIBLE",0),
                counts.get("UNRESOLVED_NO_PURE",0),counts.get("HARM_RESPONSE",0),counts.get("NONPRODUCTIVE_RESPONSE",0),counts.get("FALSE_DISCIPLINE_CAP",0),counts.get("PARTICIPATION",0),
                str(min(z[2].lo for z in candidates)) if candidates else "",str(max(z[2].hi for z in candidates)) if candidates else ""))
            print("PASS exact cells",name,"team",rate,"scenarios",len(scenarios),"feasible",len(candidates),flush=True)
        if not group_candidates:
            chosen.append((name,"NO_FEASIBLE_REGION",*[""]*10));continue
        # Selection is explicitly from deterministic cell representatives, not
        # a claim of a continuous global optimum. Every tie is retained.
        best=max(z[3][4] for z in group_candidates)
        for rate,index,region,wit,scenarios,resp in group_candidates:
            p,k,h,wm,fm,jm,err,co=wit
            if fm!=best:continue
            chosen.append((name,"SELECTED_REPRESENTATIVE",str(rate),index,*map(str,(p,k,h,wm,fm,jm,err)),int(co)))
            for (n,g,ur,fr),(n2,rr) in zip(scenarios,resp):
                assert n==n2
                for a,b in rr:
                    z=g[a,b]
                    witnesses.append((name,str(rate),index,n,a,b,*map(str,(p,k,z.a.at(p)+k,z.b.at(p)+k,z.firm.at(p)-2*k,z.joint.at(p),ur,fr,z.false)),
                        int(z.harm),int(z.productive),int(z.cooperative)))
    dest=x.HERE/"m06-results"
    x.write(dest/"budget-regions.csv",["group","team_rate","cell","scenarios","false_cap","cell_lo","cell_hi","cell_lo_closed","cell_hi_closed","status","feasible_lo","feasible_hi","feasible_lo_closed","feasible_hi_closed","witness_pool","transfer_min","transfer_max","worst_worker_margin","worst_firm_margin","worst_joint_margin","worst_false_victims","all_mutual_cooperation","response_sets"],regions)
    x.write(dest/"region-summary.csv",["group","team_rate","scenarios","false_cap","cells","feasible_cells","no_pure_cells","harm_cells","nonproductive_cells","error_cap_cells","participation_cells","feasible_infimum","feasible_supremum"],summary)
    x.write(dest/"selection.csv",["group","status","team_rate","cell","pool","transfer_per_worker","transfer_max","worst_worker_margin","worst_firm_margin","worst_joint_margin","worst_false_victims","all_mutual_cooperation"],chosen)
    x.write(dest/"selected-response-witnesses.csv",["group","team_rate","cell","scenario","A_rule","B_rule","pool","transfer","worker_A","worker_B","firm","joint","worker_floor","firm_floor","expected_false_victims","harm","productive","mutual_cooperation"],witnesses)
    print("PASS",len(regions),"exact arrangement cells;",len(summary),"group/rate summaries;",len(chosen),"selection rows;",len(witnesses),"selected response witnesses",flush=True)

if __name__=="__main__":
    design(*moments())
