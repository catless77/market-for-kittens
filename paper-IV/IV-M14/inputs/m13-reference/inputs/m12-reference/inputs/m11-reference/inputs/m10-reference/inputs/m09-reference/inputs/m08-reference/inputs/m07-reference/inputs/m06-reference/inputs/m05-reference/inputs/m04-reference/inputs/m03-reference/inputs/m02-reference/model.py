"""IV-M02 exact finite-world dynamic evaluator; no optimizer or empirical inputs."""
from dataclasses import dataclass, replace
from fractions import Fraction as Q
from pathlib import Path
from collections import defaultdict
import csv, json
from functools import lru_cache

HERE=Path(__file__).resolve().parent
ZERO,ONE=Q(0),Q(1)
P={r["key"]:Q(r["value"]) for r in csv.DictReader(open(HERE/"inputs/ii-reference/primitives.csv"))}
BETA=P["discount"]
II_METRICS=("E","J","C","T","D","U","X","R","L")
METRICS=(*II_METRICS,"K","FRESH","flag","detected","public_record","active_record","ever_reentry",
         "after_verified_entry","high_skill","evidence","inaccurate_applications","hidden_slots",
         "entries","cash","firm","joint","wages","output")
APPS=("basic","evidence","inaccurate")
WORK=("work","hidden")
POLICIES=("truthful","inaccurate_once","hidden_once","combined_once","combined_correct","combined_repair")
# Each reward is stored separately so that wage transfers cancel exactly.
LEDGER=("U","firm","wages","output")

@dataclass(frozen=True)
class State:
    status:str="U"
    skill:str="L"
    ready:int=0
    cash:int=3
    ever:int=0             # absorbing ever-distress, matching II
    used:int=0             # one-use distress recovery attempt
    spell:int=0
    first_hire:int=0
    career_periods:int=0
    claim:str="-"          # current employer's represented skill
    hire_skill:str="-"     # actual skill on current hire date
    entries:int=0
    applied:int=0
    inaccurate:int=0
    hidden:int=0
    flagged:int=0          # ever generic flag (not verified wrongdoing)
    last_verified:int=0    # dated discovery, observed by worker
    last_record:int=0      # dated shared discovery, observable by next employer
    after_verified_entry:int=0
    last_retained:int=0

@dataclass(frozen=True)
class World:
    name:str
    cash:int
    rho:Q
    train:Q
    recovery:Q
    # maps (t, skill, action) to unconditional hire/flag/verified masses
    apps:dict
    retention:dict         # (work action, actual skill) conditional on no discovery
    learn:dict             # (action) conditional on staying low-skilled
    detection:dict         # (current hire inaccurate?, work action)
    application_cost:dict  # gross utility cost (already net of waiting reward)
    firm_app_cost:dict
    effort:dict
    productivity:dict
    wage:Q
    flag_loss:Q
    separation_loss:Q
    separation_cost:Q
    discovery_loss:Q
    discovery_cost:Q
    monitor:Q
    share:Q=ZERO
    memory:int=0
    cooldown:int=0
    reputation:Q=ONE
    extended:bool=False
    bridge_reward:Q=Q(".12")
    outside_reward:Q=Q(".18")
    # Verified screening event loss is distinct from a generic flag.
    preverify_loss:Q=Q(".70")

    def __post_init__(self):
        if not (ZERO<self.rho<=ONE and ZERO<=self.train<=ONE and ZERO<=self.recovery<=ONE
                and ZERO<=self.share<=ONE and ZERO<=self.reputation<=ONE):
            raise ValueError("invalid world probabilities")
        if type(self.cash)!=int or self.cash<0 or type(self.memory)!=int or type(self.cooldown)!=int or not 0<=self.cooldown<=self.memory:
            raise ValueError("invalid world dates or cash")
        for (t,skill,action),(h,f,v) in self.apps.items():
            if min(h,f,v,1-h-f-v)<ZERO or action not in APPS or ((v>0 or action=="inaccurate") and skill!="L") or (v>0 and action!="inaccurate"):
                raise ValueError("invalid application kernel")
        for p in (*self.retention.values(),*self.learn.values(),*self.detection.values()):
            if not ZERO<=p<=ONE:raise ValueError("invalid work kernel")
        if self.detection.get((False,"work"),ZERO)!=ZERO:
            raise ValueError("verified discovery cannot target an accurate compliant match")

def primitive(k):return P[k]
def mint(c): return State(cash=c)
def active_record(s,w,t):return s.last_record>0 and t>s.last_record and t-s.last_record<=w.memory
def blocked(s,w,t):return s.last_record>0 and t>s.last_record and t-s.last_record<=w.cooldown

def legal(s,w,t):
    if s.status=="U":
        if s.cash==0:return ("default",)
        a=["wait","bridge"]
        if s.skill=="L" and s.cash>=P["train_tokens"]:a.append("train")
        if not s.ready and s.cash>=P["build_tokens"]:a.append("build")
        if s.cash>=P["stop_tokens"]:a.append("stop")
        if not blocked(s,w,t):
            if s.cash>=P["basic_tokens"]:a.append("basic")
            if s.ready and s.cash>=P["evidence_tokens"]:a.append("evidence")
            if w.extended and s.skill=="L" and s.cash>=P["basic_tokens"]:a.append("inaccurate")
        return tuple(a)
    if s.status=="E":return WORK if w.extended else ("work",)
    if s.status=="O":return ("outside",)
    if s.status=="X":return ("distress","recover") if not s.used else ("distress",)
    raise ValueError("invalid state")

def checked(rows):
    if sum((p for _,p,_,_ in rows),ZERO)!=ONE or any(not ZERO<=p<=ONE for _,p,_,_ in rows):
        raise ValueError("invalid event partition")
    return [r for r in rows if r[1]>ZERO]

def transitions(s,w,t,a):
    if a not in legal(s,w,t):raise ValueError(f"infeasible {a}, {s}, t={t}")
    rows=[]
    def add(label,p=ONE,worker=ZERO,firm=ZERO,wage=ZERO,output=ZERO,**kw):
        n=replace(s,**kw)
        # Clear current match attributes on every exit; history dates remain.
        if n.status!="E":n=replace(n,claim="-",hire_skill="-")
        n=replace(n,spell=0 if n.status=="E" else s.spell+1,
                  first_hire=(t if not s.first_hire and n.status=="E" else s.first_hire),
                  career_periods=s.career_periods+int(n.status=="E"),
                  ever=int(s.ever or n.status=="X"),
                  last_retained=int(a in WORK and n.status=="E"))
        if n.cash<0:raise ValueError("negative cash")
        rows.append((a+":"+label,p,n,(worker,firm,wage,output)))
    # Inherited truthful primitives. Training/bridge/wait do not change discovery history.
    if a=="wait": add("wait",worker=P["wait_reward"],cash=s.cash-1)
    elif a=="bridge":add("bridge",worker=w.bridge_reward,cash=s.cash+1)
    elif a=="train":
        add("success",w.train,P["train_reward"],cash=s.cash-int(P["train_tokens"]),skill="H")
        add("fail",1-w.train,P["train_reward"],cash=s.cash-int(P["train_tokens"]))
    elif a=="build": add("ready",worker=P["build_reward"],cash=s.cash-int(P["build_tokens"]),ready=1)
    elif a=="stop":add("exit",worker=P["stop_reward"],cash=s.cash-int(P["stop_tokens"]),status="O")
    elif a=="outside":add("outside",worker=w.outside_reward,cash=s.cash+int(P["outside_net"]))
    elif a=="default":add("distress",worker=-P["default_loss"],status="X")
    elif a=="distress":add("distress",worker=-P["distress_loss"])
    elif a=="recover":
        add("grant",w.recovery,-P["recovery_loss"],cash=s.cash+int(P["recovery_grant"]),used=1,status="U")
        add("fail",1-w.recovery,-P["recovery_loss"],used=1)
    elif a in APPS:
        h,f,v=w.apps[(t,s.skill,a)] if (t,s.skill,a) in w.apps else w.apps[(0,s.skill,a)]
        if min(h,f,v,1-h-f-v)<0:raise ValueError("invalid initial application kernel")
        if a!="inaccurate" and v!=0:raise ValueError("verified discrepancy on truthful application")
        # Duration and observable-record penalties reallocate hire mass to ordinary rejection.
        h=h*w.rho**s.spell*(w.reputation if active_record(s,w,t) else ONE)
        rw=-w.application_cost[a];fw=-w.firm_app_cost[a]
        cash=s.cash-int(P["evidence_tokens"] if a=="evidence" else P["basic_tokens"])
        common=dict(cash=cash,applied=s.applied+1,inaccurate=s.inaccurate+int(a=="inaccurate"))
        add("hire",h,rw,fw,status="E",claim=("H" if a=="inaccurate" else s.skill),hire_skill=s.skill,
            entries=s.entries+1,after_verified_entry=int(s.after_verified_entry or s.last_verified>0),**common)
        add("flag",f,rw-w.flag_loss,fw,flagged=1,**common)
        add("reject",1-h-f-v,rw,fw,**common)
        add("verified_private",v*(1-w.share),rw-w.preverify_loss,fw-w.discovery_cost,last_verified=t,**common)
        add("verified_shared",v*w.share,rw-w.preverify_loss,fw-w.discovery_cost,last_verified=t,last_record=t,**common)
    elif a in WORK:
        bad=(s.claim!=s.hire_skill) # historical mismatch survives skill improvement
        d=w.detection[(bad,a)]
        if not bad and a=="work" and d!=0:raise ValueError("verified discovery on compliant accurate work")
        r=w.retention[(a,s.skill)]
        l=w.learn[a] if s.skill=="L" else ZERO
        if not all(ZERO<=v<=ONE for v in (d,r,l,w.share)):raise ValueError("invalid work kernel")
        y=w.productivity[(a,s.skill)];rw=w.wage-w.effort[a];fw=y-w.wage-w.monitor
        common=dict(cash=s.cash+int(P["work_net"]),hidden=s.hidden+int(a=="hidden"))
        add("stay",(1-d)*r*(1-l),rw,fw,w.wage,y,**common)
        add("stay_learn",(1-d)*r*l,rw,fw,w.wage,y,skill="H",**common)
        add("separate",(1-d)*(1-r),rw-w.separation_loss,fw-w.separation_cost,w.wage,y,status="U",**common)
        add("detect_private",d*(1-w.share),rw-w.separation_loss-w.discovery_loss,
            fw-w.separation_cost-w.discovery_cost,w.wage,y,status="U",last_verified=t,**common)
        add("detect_shared",d*w.share,rw-w.separation_loss-w.discovery_loss,
            fw-w.separation_cost-w.discovery_cost,w.wage,y,status="U",last_verified=t,last_record=t,**common)
    else: raise ValueError(a)
    return checked(rows)

def terminal(s,H):
    if s.status=="X":return P["terminal_distress"]
    if s.status=="O":return P["terminal_outside"]
    return P["terminal_job"]*(s.status=="E")+P["terminal_skill"]*(s.skill=="H")+P["terminal_evidence"]*s.ready

def terminal_metrics(s,w,H):
    E=Q(s.status=="E");J=Q(s.first_hire>0);K=Q(s.last_retained)
    return dict(E=E,J=J,C=Q(s.career_periods,H),T=Q(H+1-s.first_hire,H) if J else ZERO,
                D=Q(s.ever),X=Q(s.status=="X"),R=Q(s.used),L=J-E,K=K,FRESH=E-K,
                flag=Q(s.flagged),detected=Q(s.last_verified>0),public_record=Q(s.last_record>0),
                active_record=Q(active_record(s,w,H+1)),ever_reentry=Q(s.entries>=2),
                after_verified_entry=Q(s.after_verified_entry),high_skill=Q(s.skill=="H"),
                evidence=Q(s.ready),inaccurate_applications=Q(s.inaccurate),hidden_slots=Q(s.hidden),
                entries=Q(s.entries),cash=Q(s.cash))

def addvec(a,b):return tuple(x+y for x,y in zip(a,b))
def scale(a,p):return tuple(p*x for x in a)
def finish(v,H,s,w):
    out=terminal_metrics(s,w,H)
    led=addvec(v,(BETA**H*terminal(s,H),ZERO,ZERO,ZERO))
    out.update(dict(zip(LEDGER,led)));out["joint"]=out["U"]+out["firm"]
    return out

def check_values(o):
    if not ZERO<=o["E"]<=o["J"]<=ONE or not ZERO<=o["C"]<=o["T"]<=o["J"]:
        raise ValueError("career endpoints")
    if o["E"]!=o["K"]+o["FRESH"] or o["L"]!=o["J"]-o["E"] or o["joint"]!=o["U"]+o["firm"]:
        raise ValueError("accounting identities")
    if not ZERO<=o["public_record"]<=o["detected"]<=ONE or o["after_verified_entry"]>o["detected"]:
        raise ValueError("record and return identities")
    return o

def evaluate(w,H,policy):
    """Aggregated forward state masses and expected accumulated ledger.
    Policy must be Markov in the declared worker-observable state and time."""
    buckets={mint(w.cash):(ONE,(ZERO,)*4)}
    for t in range(1,H+1):
        next_mass=defaultdict(lambda:(ZERO,(ZERO,)*4))
        for s,(m,led) in buckets.items():
            a=policy(s,legal(s,w,t),t)
            for _,p,n,reward in transitions(s,w,t,a):
                old,v=next_mass[n]
                next_mass[n]=(old+m*p,addvec(v,scale(addvec(led,scale(reward,m*BETA**(t-1))),p)))
        buckets=next_mass
        if sum((m for m,_ in buckets.values()),ZERO)!=ONE:raise ValueError("state mass")
    out={k:ZERO for k in METRICS}
    for s,(m,led) in buckets.items():
        # led is probability-weighted; terminal_metrics are path features.
        val=finish(scale(led,ONE/m),H,s,w)
        for k in METRICS:out[k]+=m*val[k]
    return check_values(out)

def path_replay(w,H,rule):
    """Explicit unmerged paths for saved history-dependent rules or small cross-checks."""
    paths={"root":(mint(w.cash),ONE,(ZERO,)*4)}
    stages=[]
    for t in range(1,H+1):
        next_paths={}
        for path,(s,m,led) in paths.items():
            a=rule(path,s,legal(s,w,t),t)
            for label,p,n,reward in transitions(s,w,t,a):
                key=path+"/"+label
                if key in next_paths:raise ValueError("duplicate observable path")
                next_paths[key]=(n,m*p,addvec(led,scale(reward,BETA**(t-1))))
        paths=next_paths;stages.append(paths)
        if sum((m for s,m,led in paths.values()),ZERO)!=ONE:raise ValueError("path mass")
    out={k:ZERO for k in METRICS}
    for s,m,led in paths.values():
        val=finish(led,H,s,w)
        for k in METRICS:out[k]+=m*val[k]
    return check_values(out),stages

def load_ii():
    p=HERE/"inputs/ii-reference"
    cases=list(csv.DictReader(open(p/"cases.csv")))
    kernels=list(csv.DictReader(open(p/"kernels.csv")))
    worlds={}
    for c in cases:
        k=c["case"];apps={}
        for r in kernels:
            if r["case"]==k:apps[(int(r["t"]),r["skill"],r["action"])]=(Q(r["hire"]),Q(r["flag"]),ZERO)
        worlds[k]=World(k,int(c["cash"]),Q(c["rho"]),Q(c["train"]),Q(c["recovery"]),apps,
          {("work",x):Q(c["ret_"+x]) for x in ("L","H")},{"work":ZERO},
          {(False,"work"):ZERO,(True,"work"):ZERO},
          {"basic":P["basic_cost"]-P["wait_reward"],"evidence":P["evidence_cost"]-P["wait_reward"]},
          {"basic":ZERO,"evidence":ZERO},{"work":ZERO},{("work",x):P["wage"] for x in ("L","H")},
          P["wage"],P["worker_flag"],P["worker_separation"],ZERO,ZERO,ZERO,ZERO)
    return cases,worlds

def m01_to_world(name,m,*,anchor_kernel=None):
    """Exact reduction mapping for the old one-application family. New mechanics off."""
    apps={};cost={};fc={};ret={};learn={};effort={};prod={};d={}
    for claim,a in m["application"].items():
        ac="basic" if claim=="truthful" else "inaccurate"
        h,f=anchor_kernel if a.get("paper_ii_anchor") else (Q(a["hire"]),Q(a["flag"]))
        apps[0,"L",ac]=(h,f,ZERO);cost[ac]=Q(a["worker_cost"]);fc[ac]=Q(a["firm_cost"])
        # Not used by one-shot mapping: provision truthful high/evidence kernels
        # only in construction, not in purported M01 anchor extrapolation.
    for action,a in m["work"].items():
        ac="work" if action=="compliant" else "hidden"
        for x,y in (("L","low"),("H","high")):
            ret[ac,x]=Q(a["stay_"+y]);prod[ac,x]=Q(a["output_"+y])
        learn[ac]=Q(a["learn"]);effort[ac]=Q(a["effort_cost"])
        for bad,claim in ((False,"truthful"),(True,"inaccurate")):
            d[bad,ac]=Q(m["sanction"].get(claim,{}).get(action,0))
    return World(name,3,ONE,Q(".65"),Q(".45"),apps,ret,learn,d,cost,fc,effort,prod,
        Q(m["wage"]),Q(m["flag_loss"]),Q(m["separation_loss"]),Q(m["firm_separation_cost"]),
        Q(m["detected_worker_loss"]),Q(m["detected_firm_cost"]),Q(m["monitor_cost"]),extended=not m.get("anchor_only",False))

def one_shot(claim,work):
    def p(s,avail,t):
        if t==1:return claim
        return {"E":work,"U":"stop","O":"outside","X":"distress"}[s.status]
    return p

def read_constructed():
    src=json.loads((HERE/"inputs/m01-reference/inputs/worlds.json").read_text())
    extensions=json.loads((HERE/"inputs/constructed-extension.json").read_text())
    worlds={}
    for n,p in extensions["worlds"].items():
        w=m01_to_world(n,src[n]);apps=dict(w.apps);cost=dict(w.application_cost);fc=dict(w.firm_app_cost)
        # Truthful high and genuine evidence are explicit synthetic comparators.
        for skill,action in (("H","basic"),("L","evidence"),("H","evidence")):
            h,f=map(Q,p[skill+"_"+action]);apps[0,skill,action]=(h,f,ZERO)
        h,f,_=apps[0,"L","inaccurate"];apps[0,"L","inaccurate"]=(h,f,Q(p["preverify"]))
        cost["evidence"]=P["evidence_cost"]-P["wait_reward"];fc["evidence"]=fc["basic"]
        worlds[n]=replace(w,apps=apps,application_cost=cost,firm_app_cost=fc,rho=Q(p["rho"]),train=Q(p["train"]))
    return worlds,extensions["institutions"]

def dynamic_policy(name):
    """Fixed behavioural comparisons, never optimize or condition on hidden-world identity.
    The recovery rule uses genuine training/evidence after observed verified discovery."""
    def p(s,avail,t):
        if not isinstance(avail,tuple) or not all(isinstance(a,str) for a in avail):
            raise ValueError("policy interface requires the observable action menu")
        if s.status=="E":
            return "hidden" if name in ("hidden_once","combined_once","combined_correct","combined_repair") and not s.hidden and not (name in ("combined_correct","combined_repair") and s.last_verified) else "work"
        if s.status=="O":return "outside"
        if s.status=="X":return "recover" if "recover" in avail else "distress"
        if s.cash==0:return "default"
        if name=="combined_repair" and s.last_verified:
            if "train" in avail and s.cash>=3:return "train"
            if "build" in avail and s.cash>=2:return "build"
            if "evidence" in avail and s.cash>=3:return "evidence"
        if s.cash>=2 and not s.applied and name in ("inaccurate_once","combined_once","combined_correct","combined_repair") and "inaccurate" in avail:
            return "inaccurate"
        if s.cash>=2 and "basic" in avail:return "basic"
        return "bridge"
    return p

def institution(w,p):
    return replace(w,share=Q(p["share"]),memory=int(p["memory"]),cooldown=int(p["cooldown"]),reputation=Q(p["reputation"]))

def fmt(v):return f"{float(v):.12f}"
def write_rows(path,fields,rows):
    with path.open("w",newline="") as f:
        writer=csv.writer(f,lineterminator="\n");writer.writerow(fields);writer.writerows(rows)

def run():
    worlds,inst=read_constructed();rows=[];comp=[];recovery=[]
    policies=POLICIES
    for n,w in worlds.items():
        for H in (3,6,9):
            V={}
            for name,p in inst.items():
                wi=institution(w,p)
                for pol in policies:
                    v=evaluate(wi,H,dynamic_policy(pol))
                    V[name,pol]=v
                    rows.append((n,H,name,pol,*map(fmt,[v[k] for k in METRICS])))
                base=V[name,"truthful"]
                for pol in policies[1:]:
                    v=V[name,pol];comp.append((n,H,name,pol,*map(fmt,[v[k]-base[k] for k in ("U","firm","joint","E","J","C","detected","after_verified_entry","high_skill")])))
            for pol in policies:
                free=V["private_free",pol]
                for name in ("shared_record","shared_cooldown"):
                    v=V[name,pol]
                    recovery.append((n,H,pol,name,*map(fmt,[v[k]-free[k] for k in ("U","firm","joint","E","C","ever_reentry","after_verified_entry","high_skill")])))
    dest=HERE/"m02-results";dest.mkdir(exist_ok=True)
    write_rows(dest/"dynamic-outcomes.csv",["world","H","institution","policy",*METRICS],rows)
    write_rows(dest/"paired-strategy-contrasts.csv",["world","H","institution","policy",*["delta_"+k for k in ("U","firm","joint","E","J","C","detected","after_verified_entry","high_skill")]],comp)
    write_rows(dest/"paired-institution-contrasts.csv",["world","H","policy","institution",*["delta_"+k for k in ("U","firm","joint","E","C","ever_reentry","after_verified_entry","high_skill")]],recovery)
if __name__=="__main__":run()
