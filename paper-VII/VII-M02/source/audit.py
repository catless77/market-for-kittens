#!/usr/bin/env python3
"""Public-metadata arithmetic and synthetic readiness contract; never reads microdata."""
from pathlib import Path
import csv, json, math

ROOT = Path(__file__).resolve().parent.parent

def load(name):
    with (ROOT / "source" / name).open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f, delimiter="\t"))

def exact(condition, message):
    if not condition:
        raise ValueError(message)

def childhood(rows):
    exact([r["variable"] for r in rows] == ["M97","M86","M93","M95","M96"], "margin roster")
    out = []
    for r in rows:
        n, a,b,c,z,x,v,i = (int(r[k]) for k in ("file_rows","never","sometimes","often","not_stated","blank","published_valid","published_invalid"))
        exact(n == 14870 and min(a,b,c,z,x,v,i) >= 0, "row base/count")
        exact(a+b+c == v and v+i == n and z+x <= i, "margin reconciliation")
        residual = i-z-x
        out.append(dict(variable=r["variable"], file_rows=n, never=a, sometimes=b, often=c,
                        valid=v, invalid=i, not_stated=z, blank=x, unlisted_residual=residual,
                        valid_pct=round(100*v/n,2), never_pct_of_valid=round(100*a/v,2),
                        sometimes_pct_of_valid=round(100*b/v,2), often_pct_of_valid=round(100*c/v,2)))
    return out

def occupation(rows):
    exact([r["wave"] for r in rows] == ["6","7","8"], "wave roster")
    out=[]
    for r in rows:
        w=int(r["wave"]); year=int(r["year"]); age=int(r["age"])
        n=int(r["text_lines"]); missing=int(r["missing_text_lines"])
        exact(0<=missing<=n and year==1970+age and age==30+4*(w-6), "wave count")
        exact(r["file"]==f"bcs{w}_occupation_coding_cm", "file")
        for field,suffix in (("semi_code","SSOCC"),("semi_score","SSOCS"),("verification_code","VSOCC"),
                             ("verification_score","VSOCS"),("auto_code","ASOCC"),("auto_score","ASOCS"),("emp_status","EMPSTA")):
            exact(r[field]==f"B{w}{suffix}", "occupational field roster")
        out.append(dict(wave=w, year=year, age=age, text_lines=n, missing_text_lines=missing,
                        nonmissing_text_lines=n-missing, nonmissing_pct=round(100*(n-missing)/n,2)))
    return out

def support_gate(freeze, evidence, development=None, validation=None):
    """Demonstration on synthetic aggregate states only, NOT license/identity validation."""
    needed=freeze["required_witnesses"]
    missing=[w for w in needed if evidence.get(w) is not True]
    if missing:
        return {"disposition":"EMPIRICAL_NOT_ADMITTED_WITNESSES_PENDING","missing_witnesses":missing}
    if development is None or validation is None:
        return {"disposition":"EMPIRICAL_NOT_ADMITTED_COUNTS_PENDING"}
    counts=("core","comparator","unresolved","core_clusters","comparator_clusters")
    for p in (development,validation):
        exact(set(p)==set(counts),"aggregate schema")
        exact(all(type(p[k]) is int and p[k]>=0 for k in counts),"aggregate counts")
        exact(p["core_clusters"]<=p["core"] and p["comparator_clusters"]<=p["comparator"],"cluster count")
    g=freeze["guard"]; ds=development; vs=validation
    check={}
    for outcome,cluster,outname in (("core","core_clusters","positive"),("comparator","comparator_clusters","comparator")):
        check[f"{outcome}_total"]=ds[outcome]+vs[outcome]>=g[f"min_{outcome}_total"]
        check[f"{outcome}_development"]=ds[outcome]>=g[f"min_{outcome}_development"]
        check[f"{outcome}_validation"]=vs[outcome]>=g[f"min_{outcome}_validation"]
        check[f"{outcome}_clusters_development"]=ds[cluster]>=g[f"min_dev_{outname}_clusters"]
        check[f"{outcome}_clusters_validation"]=vs[cluster]>=g[f"min_validation_{outname}_clusters"]
    for name,p in (("development",ds),("validation",vs)):
        n=p["core"]+p["comparator"]+p["unresolved"]
        check["resolution_"+name]=n>0 and p["unresolved"]/n<=g["max_unresolved_fraction_each_partition"]
    failed=[k for k,v in check.items() if not v]
    return {"disposition":"D4_NOT_ADMITTED" if failed else "D4_FEASIBILITY_GUARDS_PASS_MODEL_DESIGN_PENDING",
            "checks":check,"failed":failed}

def make_audit():
    freeze=json.loads((ROOT/"source/freeze.json").read_text())
    mapping=load("childhood-map.tsv")
    exact([(r["item"],r["variable"]) for r in mapping]==[(chr(97+i),f"M{84+i}") for i in range(14)],"B1 map")
    exact([r["variable"] for r in mapping if r["role"]=="primary_D4"]==["M97"],"primary")
    exact([r["variable"] for r in mapping if r["role"]=="secondary"]==freeze["secondary_fields"],"secondary roster")
    core=load("core-soc2000.tsv")
    exact([r["unit"] for r in core]==freeze["candidate_adult"]["core_units"],"core roster")
    exact(sorted(set(r["minor"] for r in core))==freeze["candidate_adult"]["pure_core_minor_groups"],"minor roster")
    exact(all(r["unit"][:3]==r["minor"] for r in core),"hierarchy")
    exact(freeze["candidate_adult"]["age"]==30 and freeze["candidate_adult"]["year"]==2000 and freeze["candidate_adult"]["no_anchor_replacement"],"fixed anchor")
    exact(freeze["respondent_records_accessed"]==0 and freeze["joint_counts_computed"]==0,"scope")
    m=childhood(load("published-margins.tsv")); o=occupation(load("occupational-input.tsv"))
    # Scenarios only: no linked count or assumed prevalence.
    # Treat age-30 9,141 nonmissing text lines as if each were one fully usable member.
    # This is explicitly optimistic and not an observed member-level denominator.
    # The 93 validation-cluster floor with 25% holdout implies 372 core clusters in expectation.
    required=math.ceil(freeze["guard"]["min_validation_positive_clusters"]/freeze["split"]["validation_fraction"])
    scenarios=[]
    for rate in [0.01,0.02,0.03,0.04,0.05]:
        n=o[0]["nonmissing_text_lines"]
        expected=n*rate
        scenarios.append({"assumed_rate_pct":round(rate*100,2),"hypothetical_base":n,
                          "expected_core":round(expected,2),"expected_validation_core":round(expected*.25,2)})
    return {"milestone":"VII-M02","qualification_scope":"public metadata transcription and arithmetic; no person records",
            "childhood_margins":m,"occupational_text_input":o,"primary_core_units":[r["unit"] for r in core],
            "pure_core_minor_groups":freeze["candidate_adult"]["pure_core_minor_groups"],
            "sweep_marginals":{"age10":14870,"age30":11261,"not_a_linked_sample":True},
            "planning":{"expected_core_clusters_for_93_validation":required,
                        "hypothetical_rate_pct_if_one_usable_person_per_age30_text_line":round(100*required/o[0]["nonmissing_text_lines"],2),
                        "scenarios":scenarios},
            "readiness":support_gate(freeze,{w:False for w in freeze["required_witnesses"]}),
            "respondent_records_accessed":0,"joint_counts_computed":0}

if __name__=="__main__":
    print(json.dumps(make_audit(),indent=2,sort_keys=True))
