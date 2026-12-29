"""Lift frozen IV-M07 payoff rows into affine (p,p*q) coefficients."""
from pathlib import Path
from fractions import Fraction as Q
from dataclasses import dataclass
from collections import defaultdict
import csv,json
import geometry as g
HERE=Path(__file__).resolve().parent
REF=HERE/"inputs/m07-reference"
ROLES=("neutral","improve","cooperate","harm")
CAP=Q(1,5)
ZERO=(Q(0),)*3
class Profile:
    def __init__(self,z,t,c):
        v=lambda k:Q(z[k])
        a,b,d=v("raw_A"),v("raw_B"),v("eligible_discounted_slots")
        ca,cb=v("credit_A"),v("credit_B")
        assert a+b==ca+cb==d
        self.a=(v("worker_A_before_bonus")+t*v("team_output")/2,a,ca-a)
        self.b=(v("worker_B_before_bonus")+t*v("team_output")/2,b,cb-b)
        self.f=(v("firm_before_bonus")-(c-1)*v("monitor_review_cost")-t*v("team_output"),-d,Q(0))
        self.j=v("joint_nominal")-(c-1)*v("monitor_review_cost")
        self.d=d;self.uf=v("worker_reservation");self.ff=v("firm_reservation")
        assert v("joint_reservation")==2*self.uf+self.ff
        self.harm=bool(int(z["harm"]));self.prod=bool(int(z["productive"]));self.coop=bool(int(z["mutual_cooperation"]));self.error=v("expected_false_victims")
    def firm(self,fee):return g.plus(self.f,(-fee*self.d,Q(0),Q(0)))
def read(p):
    with open(p,newline="") as f:return list(csv.DictReader(f))
def write(p,fields,rows):
    with open(p,"w",newline="") as f:
        w=csv.writer(f,lineterminator="\n");w.writerow(fields);w.writerows(rows)
def load():
    data=defaultdict(dict)
    for z in read(REF/"m07-results/profile-moments.csv"):
        key=z["schedule"],(z["world"],int(z["H"]),z["institution"])
        ab=z["A_rule"],z["B_rule"];assert ab not in data[key];data[key][ab]=z
    assert len(data)==40 and all(len(v)==16 for v in data.values())
    return data
def design():return json.loads((HERE/"inputs/design.json").read_text())
def contexts(group,data):
    if isinstance(group["contexts"],str):
        tag=group["contexts"]
        return [ctx for sch,ctx in data if sch=="reviewed" and (ctx[1]==3 if tag=="H3_all" else ctx[1]==5 and ctx[2]=="private_free")]
    return list(map(tuple,group["contexts"]))
def game(data,schedule,ctx,t,c):
    return {ab:Profile(z,t,c) for ab,z in data[schedule,ctx].items()}
def response(game,p):
    a={ab:g.aff(z.a,p) for ab,z in game.items()}
    b={ab:g.aff(z.b,p) for ab,z in game.items()}
    ma={j:max(a[i,j] for i in ROLES) for j in ROLES}
    mb={i:max(b[i,j] for j in ROLES) for i in ROLES}
    return tuple((i,j) for i in ROLES for j in ROLES if a[i,j]==ma[j] and b[i,j]==mb[i])
def lines(game):
    for (a,b),z in game.items():
        for c in ROLES:
            yield g.sub(z.a,game[c,b].a)
            yield g.sub(z.b,game[a,c].b)
def screen(games,p,error_cap):
    by={};rr={}
    for k,game in games.items():
        ctx=k.rsplit("/",1)[0]
        if ctx not in by:by[ctx]=response(game,p)
        rr[k]=by[ctx]
    z=[games[k][ab] for k,r in rr.items() for ab in r]
    if any(not r for r in rr.values()):return "UNRESOLVED_NO_PURE",z,rr
    if any(v.harm for v in z):return "HARM_RESPONSE",z,rr
    if any(not v.prod for v in z):return "NONPRODUCTIVE_RESPONSE",z,rr
    if any(v.error>error_cap for v in z):return "FALSE_DISCIPLINE_CAP",z,rr
    return "SCREEN_PASS",z,rr
def bounds(z,fee,fixed_k=None):
    if fixed_k is None:
        lower={ZERO};upper={(CAP,Q(0),Q(0))}
        for v in z:
            lower.update((g.sub((v.uf,Q(0),Q(0)),v.a),g.sub((v.uf,Q(0),Q(0)),v.b)))
            upper.add(g.scale(g.sub(v.firm(fee),(v.ff,Q(0),Q(0))),Q(1,2)))
        return lower,upper
    k=(fixed_k,Q(0),Q(0))
    return {k,*[g.sub((v.uf,Q(0),Q(0)),l) for v in z for l in (v.a,v.b)]},{k,*[g.scale(g.sub(v.firm(fee),(v.ff,Q(0),Q(0))),Q(1,2)) for v in z]}
def constraints(z,fee,cap=Q(1),fixed_k=None):
    lower,upper=bounds(z,fee,fixed_k)
    return [g.sub(u,l) for l in lower for u in upper]+[(Q(0),cap,-Q(1))]
def margins(z,p,fee):
    l,u=bounds(z,fee)
    k=max(g.aff(v,p) for v in l);kh=min(g.aff(v,p) for v in u)
    w=min(min(g.aff(v.a,p),g.aff(v.b,p))+k-v.uf for v in z)
    f=min(g.aff(v.firm(fee),p)-2*k-v.ff for v in z)
    j=min(v.j-fee*v.d-2*v.uf-v.ff for v in z)
    assert Q(0)<=k<=kh<=CAP and min(w,f)>=0
    return k,kh,w,f,j,max(v.error for v in z),int(all(v.coop for v in z))
