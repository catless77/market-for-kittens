"""Independent CSV proof checker: line intersections and planar half-edge cycles.
No production geometry, payoff, experiment or inherited simulator imports.
Closed feasible polygons are reconstructed from candidate boundary intersections."""
from pathlib import Path
from fractions import Fraction as Q
from math import gcd,lcm
from itertools import product,combinations
from functools import cmp_to_key
from collections import defaultdict
import csv,json
D=Path(__file__).parent
P=Q(6,5);Z=Q(0);C=Q(1,5);O=(Z,Z);TRI=(O,(P,Z),(P,P));ROLES=("neutral","improve","cooperate","harm")
checks=0
def eq(a,b,label):
    global checks
    assert a==b,(label,a,b)
    checks+=1
def read(p):
    with open(p,newline="") as f:return list(csv.DictReader(f))
def val(l,p):return l[0]+l[1]*p[0]+l[2]*p[1]
def diff(a,b):return tuple(x-y for x,y in zip(a,b))
def cross(a,b):return a[0]*b[1]-a[1]*b[0]
def orient(a,b,c):return cross(diff(b,a),diff(c,a))
def edges(f):return list(zip(f,f[1:]+f[:1])) if len(f)>2 else [(f[0],f[1])] if len(f)==2 else []
def boundary(a,b):
    dx,dy=diff(b,a);return dy*a[0]-dx*a[1],-dy,dx
def norm(l):
    d=lcm(*(Q(x).denominator for x in l));a=tuple(int(x*d) for x in l);v=gcd(*a)
    if not v:return a
    if next(x for x in a if x)<0:v=-v
    return tuple(x//v for x in a)
def point(l,k):
    a,b,c=l;d,e,f=k;det=b*f-c*e
    if not det:return None
    return (Q(c*d-a*f)/det,Q(a*e-b*d)/det)
def hull(ps):
    ps=sorted(set(ps))
    if len(ps)<=2:return tuple(ps)
    def side(seq):
        s=[]
        for p in seq:
            while len(s)>1 and orient(s[-2],s[-1],p)<=0:s.pop()
            s.append(p)
        return s[:-1]
    return tuple(side(ps)+side(reversed(ps)))
def inside(f,p,strict=False):
    if len(f)==1:return f[0]==p
    if len(f)==2:return orient(*f,p)==0 and (f[0]<p<f[1] if strict else f[0]<=p<=f[1])
    return all(orient(a,b,p)>0 if strict else orient(a,b,p)>=0 for a,b in edges(f))
def mean(f):return sum(x for x,y in f)/len(f),sum(y for x,y in f)/len(f)
def arrange(lines):
    active=set()
    for l in lines:
        vs=[val(l,p) for p in TRI]
        if min(vs)<0<max(vs):active.add(norm(l))
    active.update(norm(boundary(a,b)) for a,b in edges(TRI))
    vertices=set()
    for l,k in combinations(sorted(active),2):
        p=point(l,k)
        if p is not None and inside(TRI,p):vertices.add(p)
    ee=set()
    for l in active:
        pp=sorted(p for p in vertices if val(l,p)==0);ee.update(zip(pp,pp[1:]))
    adj=defaultdict(list)
    for a,b in ee:adj[a].append(b);adj[b].append(a)
    for p,ns in adj.items():
        def cmp(a,b):
            a=diff(a,p);b=diff(b,p)
            ha=int(a[1]<0 or a[1]==0 and a[0]<0);hb=int(b[1]<0 or b[1]==0 and b[0]<0)
            if ha!=hb:return ha-hb
            v=cross(a,b);return -1 if v>0 else 1 if v<0 else 0
        ns.sort(key=cmp_to_key(cmp))
    seen=set();faces=set()
    for a,b in [e for x,y in ee for e in ((x,y),(y,x))]:
        if (a,b) in seen:continue
        start=(a,b);seq=[]
        while (a,b) not in seen:
            seen.add((a,b));seq.append(a)
            cc=adj[b];a,b=b,cc[(cc.index(a)-1)%len(cc)]
        eq((a,b),start,"closed half-edge cycle")
        if sum(cross(a,b) for a,b in zip(seq,seq[1:]+seq[:1]))>0:faces.add(hull(seq))
    eq(len(vertices)-len(ee)+len(faces),1,"Euler subdivision")
    eq(sum(sum(cross(a,b) for a,b in edges(f)) for f in faces),P*P,"exact triangle area")
    return sorted([(p,) for p in vertices])+sorted(ee)+sorted(faces)
def intersect(f,ls):
    active=[]
    for l in set(ls):
        vs=[val(l,p) for p in f]
        if max(vs)<0:return ()
        if min(vs)<0:active.append(l)
    if not active:return f
    if len(f)==1:return () # any active inequality rejects singleton
    if len(f)==2:
        lo,hi=Z,Q(1)
        for l in active:
            a=val(l,f[0]);b=val(l,f[1])-a
            if not b:
                if a<0:return ()
                continue
            if b>0:lo=max(lo,-a/b)
            else:hi=min(hi,-a/b)
        if lo>hi:return ()
        def interp(t):return tuple(a+t*(b-a) for a,b in zip(*f))
        return hull([interp(lo),interp(hi)])
    allowed=lambda p:inside(f,p) and all(val(l,p)>=0 for l in active)
    result=[p for p in f if allowed(p)]
    boundaries=[boundary(a,b) for a,b in edges(f)]
    for l,k in list(product(active,boundaries))+list(combinations(active,2)):
        p=point(l,k)
        if p is not None and allowed(p):result.append(p)
    return hull(result)
def open_intersection(cell,ls):
    f=intersect(cell,ls)
    return f if f and inside(cell,mean(f),True) else ()
def proj(cell,poly,ratio=True):
    pp=[p for p in poly if p[0]>0] if ratio else list(poly)
    if not pp:return None
    f=lambda p:p[1]/p[0] if ratio else p[0]
    lo,hi=min(map(f,pp)),max(map(f,pp))
    def attainable(v):
        pts=[p for p in pp if f(p)==v]
        if ratio and O in poly:pts.append(O)
        return inside(cell,mean(pts),True)
    return lo,hi,attainable(lo),attainable(hi)
def union(rr):
    result=[]
    for a,b,lc,hc in sorted(rr,key=lambda v:(v[0],not v[2],v[1])):
        if result and (a<result[-1][1] or a==result[-1][1] and (lc or result[-1][3])):
            x,y,l,r=result.pop()
            result.append((x,max(y,b),l or (x==a and lc),hc if b>y else r if b<y else r or hc))
        else:result.append((a,b,lc,hc))
    return result
def ut(u):return ";".join(("[" if l else "(")+str(a)+","+str(b)+("]" if r else ")") for a,b,l,r in u)
def parse(s):return tuple(tuple(map(Q,x.split(":"))) for x in s.split(";")) if s else ()
def game(z,t,c):
    v=lambda k:Q(z[k])
    d=v("eligible_discounted_slots");raw=[v("raw_A"),v("raw_B")];credit=[v("credit_A"),v("credit_B")]
    eq(sum(raw),sum(credit),"conserved payout");eq(sum(raw),d,"conserved budget")
    a,b=tuple((v("worker_"+i+"_before_bonus")+t*v("team_output")/2,r,k-r) for i,r,k in zip("AB",raw,credit))
    f=(v("firm_before_bonus")-(c-1)*v("monitor_review_cost")-t*v("team_output"),-d,Z)
    eq(v("joint_reservation"),2*v("worker_reservation")+v("firm_reservation"),"reservation accounting")
    return a,b,f,v("joint_nominal")-(c-1)*v("monitor_review_cost"),d,v("worker_reservation"),v("firm_reservation"),int(z["harm"]),int(z["productive"]),v("expected_false_victims"),int(z["mutual_cooperation"])
def lines(gg):
    for (a,b),v in gg.items():
        for c in ROLES:yield diff(v[0],gg[c,b][0]);yield diff(v[1],gg[a,c][1])
def best(gg,p):
    a={ab:val(v[0],p) for ab,v in gg.items()};b={ab:val(v[1],p) for ab,v in gg.items()}
    ma={j:max(a[i,j] for i in ROLES) for j in ROLES};mb={i:max(b[i,j] for j in ROLES) for i in ROLES}
    return tuple(ab for ab in product(ROLES,repeat=2) if a[ab]==ma[ab[1]] and b[ab]==mb[ab[0]])
def inspect(games,p,error):
    responses={};actual=[];cache={}
    for label,gg in games.items():
        c=tuple(label.split("/")[:3])
        if c not in cache:cache[c]=best(gg,p)
        rr=cache[c];responses[label]=rr;actual.extend(gg[k] for k in rr)
    s="SCREEN_PASS"
    if any(not v for v in responses.values()):s="UNRESOLVED_NO_PURE"
    elif any(v[7] for v in actual):s="HARM_RESPONSE"
    elif any(not v[8] for v in actual):s="NONPRODUCTIVE_RESPONSE"
    elif any(v[9]>error for v in actual):s="FALSE_DISCIPLINE_CAP"
    sig=";".join(k+":"+",".join(a+"|"+b for a,b in rr) for k,rr in responses.items())
    return s,actual,sig
def lu(actual,fee,fixed=None):
    k=(Z,Z,Z) if fixed is None else (fixed,Z,Z)
    lower={k};upper={(C,Z,Z) if fixed is None else k}
    for a,b,f,j,d,u,h,*_ in actual:
        lower.update(((u-a[0],-a[1],-a[2]),(u-b[0],-b[1],-b[2])))
        upper.add(((f[0]-fee*d-h)/2,f[1]/2,f[2]/2))
    return lower,upper
def constraints(actual,fee,cap=Q(1),fixed=None):
    lo,hi=lu(actual,fee,fixed)
    return [diff(h,l) for l in lo for h in hi]+[(Z,cap,-Q(1))]
def margins(actual,fee,p):
    lo,hi=lu(actual,fee)
    k=max(val(v,p) for v in lo);kh=min(val(v,p) for v in hi)
    wm=min(min(val(v[0],p),val(v[1],p))+k-v[5] for v in actual)
    fm=min(val(v[2],p)-fee*v[4]-2*k-v[6] for v in actual)
    jm=min(v[3]-fee*v[4]-2*v[5]-v[6] for v in actual)
    eq(Z<=k<=kh<=C and wm>=0 and fm>=0,True,"valid common signing transfer")
    return k,kh,wm,fm,jm,max(v[9] for v in actual),int(all(v[10] for v in actual))
def headroom(screened,maxfee):
    candidates=[]
    for cell,z in screened:
        if not all(x==y for x,y in cell):continue
        a,b=cell[0][0],cell[-1][0]
        f=hull([(a,Z),(b,Z),(a,maxfee),(b,maxfee)])
        lower={(Z,Z,Z)};upper={(C,Z,Z)}
        for aa,bb,ff,j,d,u,h,*_ in z:
            lower.update((u-v[0],-v[1]-v[2],Z) for v in (aa,bb))
            upper.add(((ff[0]-h)/2,(ff[1]+ff[2])/2,-d/2))
        poly=intersect(f,[diff(h,l) for l in lower for h in upper])
        ok=lambda p:a<p[0]<b if a<b else p[0]==a
        if poly and ok(mean(poly)):
            h=max(p[1] for p in poly)
            candidates.append((h,ok(mean([p for p in poly if p[1]==h]))))
    if not candidates:return ("0","","","")
    h=max(v[0] for v in candidates)
    return "1",str(h),str(int(any(x==h and a for x,a in candidates))),str(int(h==maxfee))
def band(screened,fee):
    u=[]
    for cell,z in screened:
        if all(x==y for x,y in cell):
            p=open_intersection(cell,constraints(z,fee,fixed=Z))
            if p:u.append(proj(cell,p,False))
    uu=union(u)
    if not uu:return ("","","","","","")
    a,b,_,_=max(uu,key=lambda v:(v[1]-v[0],-v[0]))
    p=(a+b)/2
    if not p:return ("","","","","","")
    qi=[]
    for cell,z in screened:
        f=open_intersection(cell,constraints(z,fee,fixed=Z)+[(-p,Q(1),Z),(p,-Q(1),Z)])
        if f:
            q=proj(cell,f)
            if q:qi.append(q)
    qu=union(qi);last=next(v for v in qu if v[1]==1 and v[3])
    return str(p),"0",str(last[0]),str(int(last[2])),"1",ut(qu)
def main():
    cfg=json.loads((D/"inputs/design.json").read_text())
    raw=defaultdict(dict)
    for z in read(D/"inputs/m07-reference/m07-results/profile-moments.csv"):
        key=z["schedule"],(z["world"],int(z["H"]),z["institution"])
        raw[key][z["A_rule"],z["B_rule"]]=z
    eq(len(raw),40,"moment cases")
    def index(rows,keys,multi=False):
        result=defaultdict(list) if multi else {}
        for z in rows:
            k=tuple(z[v] for v in keys)
            if multi:result[k].append(z)
            else:
                assert k not in result;result[k]=z
        return result
    pref=D/"m08-results"
    cc=index(read(pref/"response-cells.csv"),("schedule","group","team_rate"),True)
    rr=index(read(pref/"admitted-regions.csv"),("schedule","group","team_rate","license","cell"))
    ss=index(read(pref/"attribution-frontier.csv"),("schedule","group","team_rate","license"))
    hh=index(read(pref/"quality-fee-headroom.csv"),("schedule","group","team_rate"))
    bb=index(read(pref/"fixed-contract-bands.csv"),("schedule","group","team_rate","license"))
    seen=[set() for _ in range(5)];cache={};gamescache={}
    for sch in cfg["schedules"]:
      for group in cfg["groups"]:
        ctx=group["contexts"]
        if isinstance(ctx,str):ctx=[k for s,k in raw if s==sch and (k[1]==3 if ctx=="H3_all" else k[1]==5 and k[2]=="private_free")]
        else:ctx=list(map(tuple,ctx))
        for t in map(Q,cfg["team_rates"]):
            key=sch,group["name"],str(t);seen[0].add(key);seen[3].add(key)
            def get(c,scale):
                k=sch,c,t,scale
                if k not in gamescache:gamescache[k]={ab:game(z,t,scale) for ab,z in raw[sch,c].items()}
                return gamescache[k]
            akey=sch,tuple(ctx),t
            if akey not in cache:cache[akey]=arrange(l for c in ctx for l in lines(get(c,Q(1))))
            cells=cache[akey];eq(len(cc[key]),len(cells),"complete arrangement")
            games={"/".join(map(str,(*c,s))):get(c,s) for c,s in product(ctx,map(Q,group["cost_scale"]))}
            screened=[]
            for i,(cell,z) in enumerate(zip(cells,cc[key])):
                eq((int(z["cell"]),int(z["dimension"]),parse(z["cell_vertices"])),(i,min(len(cell)-1,2),cell),"exact cell identity")
                st,actual,sig=inspect(games,mean(cell),Q(group["false_cap"]))
                eq((z["screen_status"],z["response_sets"]),(st,sig),"all pure responses and screen")
                if st=="SCREEN_PASS":screened.append((i,cell,actual))
            for lic in cfg["licenses"]:
                name=lic["name"];cap=Q(lic["capacity"]);fee=Q(lic["fee"]);skey=(*key,name);seen[2].add(skey)
                qi=[];zero=False;n=coop=0
                for i,cell,z in screened:
                    rkey=(*skey,str(i));f=open_intersection(cell,constraints(z,fee,cap))
                    if not f:
                        eq(rkey in rr,False,"no extra admitted cell");continue
                    seen[1].add(rkey);row=rr[rkey];n+=1
                    eq(parse(row["polygon"]),f,"maximal feasible polygon")
                    p=mean(f);iszero=p==O;zero|=iszero
                    it=None if iszero else proj(cell,f)
                    if it:qi.append(it)
                    expected=(str(it[0]),str(it[1]),str(int(it[2])),str(int(it[3]))) if it else ("","","","")
                    eq(tuple(row[v] for v in ("q_lo","q_hi","q_lo_closed","q_hi_closed")),expected,"exact quality projection")
                    eq((int(row["zero_pool"]),Q(row["witness_p"]),row["witness_q"]),(int(iszero),p[0],str(p[1]/p[0]) if not iszero else ""),"witness coordinates")
                    w=margins(z,fee,p);coop+=w[-1]
                    eq(tuple(Q(row[v]) for v in ("signing_transfer","transfer_max","worst_worker_margin","worst_firm_margin","worst_joint_margin","worst_false_victims","all_mutual_cooperation")),w,"exact payoff margins")
                if zero:qi.append((Z,cap,True,True))
                u=union(qi);row=ss[skey]
                eq(tuple(int(row[v]) for v in ("cells","screen_pass","feasible_cells","participation_or_capacity_rejected","zero_pool","all_cooperation_cells")),(len(cells),len(screened),n,len(screened)-n,int(zero),coop),"frontier counts")
                eq((row["q_union"],row["q_infimum"],row["q_infimum_closed"],row["q_supremum"],row["q_supremum_closed"]),(ut(u),str(u[0][0]) if u else "",str(int(u[0][2])) if u else "",str(u[-1][1]) if u else "",str(int(u[-1][3])) if u else ""),"complete projected union")
                eq((Q(row["capacity"]),Q(row["fee"])),(cap,fee),"license")
                if name in cfg["band_licenses"]:
                    seen[4].add(skey);row=bb[skey]
                    eq(tuple(row[v] for v in ("fixed_p","signing_transfer","guaranteed_q_lo","guaranteed_q_lo_closed","guaranteed_q_hi","q_union")),band([(cell,z) for _,cell,z in screened],fee),"fixed contract robust band")
            row=hh[key]
            eq(tuple(row[v] for v in ("zero_fee_admitted","fee_supremum","fee_supremum_attained","right_censored")),headroom([(cell,z) for _,cell,z in screened],Q(cfg["fee_headroom_cap"])),"quality fee headroom")
        print("PASS independent",sch,group["name"],flush=True)
    for seen0,actual in zip(seen,(cc,rr,ss,hh,bb)):eq(seen0,set(actual),"complete output census")
    print("PASS",checks,"independent assertions;",sum(map(len,cc.values())),"cells;",len(rr),"admitted subcells;",len(ss),"quality frontiers")
if __name__=="__main__":main()
