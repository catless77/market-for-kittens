"""IV-M07: monitoring catalogue; frozen exact IV-M06 payoff-moment kernel."""
from pathlib import Path
from dataclasses import replace
from fractions import Fraction as Q
import sys,json,csv
HERE=Path(__file__).resolve().parent
REF=HERE/"inputs/m06-reference"
sys.path.insert(1,str(REF))
import model as x
import regions as r

def catalogue():
    d=json.loads((HERE/"inputs/catalogue.json").read_text())
    out={n:x.x.Monitor(**{k:Q(v) for k,v in m.items()}) for n,m in d["schedules"].items()}
    assert out["reviewed"]==x.M["reviewed"]
    return out

def world(ctx,monitor):
    w=x.world(ctx)
    return replace(w,monitors={**w.monitors,"reviewed":monitor})

def row(ctx,a,b,z,floors):
    u,v,f=z.base;p=x.profile(z,Q(1),Q(1),Q(0))
    return dict(zip(MOMENT_COLS,(*ctx,a,b,*map(str,(z.exposure,z.raw_a,z.raw_b,z.credit_a,z.credit_b,z.team_output,
        u["net_U"]-u["bonus"],v["net_U"]-v["bonus"],f["net_primary_firm"]+f["bonus_pool_paid"],f["net_joint"],
        f["monitor_cost"]+f["review_cost"],f["expected_false_victims"],*floors)),str(int(p.harm)),str(int(p.productive)),str(int(p.cooperative)))))

def gameprofile(z,q,c,t):
    v=lambda k:Q(z[k])
    if not 0<=q<=1 or c<0 or t<0:raise ValueError("invalid institution")
    a,b,d=v("raw_A"),v("raw_B"),v("eligible_discounted_slots")
    ca,cb=v("credit_A"),v("credit_B")
    if a+b!=d or ca+cb!=d:raise ValueError("nonconserved payout")
    team=t*v("team_output")
    ua=x.Aff(v("worker_A_before_bonus")+team/2,(1-q)*a+q*ca)
    ub=x.Aff(v("worker_B_before_bonus")+team/2,(1-q)*b+q*cb)
    firm=x.Aff(v("firm_before_bonus")-(c-1)*v("monitor_review_cost")-team,-d)
    joint=x.Aff(v("joint_nominal")-(c-1)*v("monitor_review_cost"))
    return x.GameProfile(ua,ub,firm,joint,bool(int(z["harm"])),bool(int(z["productive"])),v("expected_false_victims"),bool(int(z["mutual_cooperation"])))

MOMENT_COLS="world H institution A_rule B_rule eligible_discounted_slots raw_A raw_B credit_A credit_B team_output worker_A_before_bonus worker_B_before_bonus firm_before_bonus joint_nominal monitor_review_cost expected_false_victims worker_reservation firm_reservation joint_reservation harm productive mutual_cooperation".split()
def context(row):return row["world"],int(row["H"]),row["institution"]
def read(path):
    with open(path,newline="") as f:return list(csv.DictReader(f))

def write(path,cols,rows):
    with open(path,"w",newline="") as f:
        writer=csv.DictWriter(f,fieldnames=cols,lineterminator="\n")
        writer.writeheader();writer.writerows(rows)

def baseline():
    out=read(REF/"m06-results/payoff-moments.csv")
    assert len(out)==160
    assert list(out[0])==MOMENT_COLS
    return out

def floors_for(rows):
    by={}
    for z in rows:
        ctx=context(z)
        v=tuple(Q(z[k]) for k in ("worker_reservation","firm_reservation","joint_reservation"))
        assert v[2]==2*v[0]+v[1]
        assert by.setdefault(ctx,v)==v
    return by
