"""Independent raw-moment/certificate verifier. Imports no M08-M10 solver.
Checks vertical topology, every weak best-response region, exact suffix
constraints, full binary cover and relaxed threshold infeasibility, and
actual rational witnesses via independent fixed-p response intervals."""
from pathlib import Path
from fractions import Fraction as Q
from itertools import product,groupby
from collections import defaultdict
import csv,json
ROOT=Path(__file__).resolve().parent
REF=ROOT/"inputs/m09-reference"
M08=REF/"inputs/m08-reference"
RESULT=ROOT/"m10-results"
Z=Q(0);O=Q(1);B=Q(3,4);K=Q(7,8);P=Q(6,5);CAP=Q(1,5)
ZERO=(Z,Z,Z)
ROLES=("neutral","improve","cooperate","harm")
N=0
def eq(a,b,label):
    global N
    assert a==b,(label,a,b);N+=1
def check(b,label):eq(bool(b),True,label)
def read(path):
    with open(path,newline="") as f:return list(csv.DictReader(f))
def keyed(rows,fields):
    out={}
    for r in rows:
        k=tuple(r[x] for x in fields);check(k not in out,"unique key");out[k]=r
    return out
def a(l,xy):return l[0]+l[1]*xy[0]+l[2]*xy[1]
def sub(l,m):return tuple(x-y for x,y in zip(l,m))
def mul(l,b):return tuple(b*x for x in l)
def yf(l,p):return l[0]+l[1]*p
def center(poly):return tuple(sum(x[i] for x in poly)/len(poly) for i in (0,1))
def uniq(pts):
    out=[]
    for p in pts:
        if p not in out:out.append(p)
    return tuple(out)
def clip(poly,line):
    """Sutherland-Hodgman oriented boundary walk, no inherited geometry."""
    if not poly:return ()
    vals=[a(line,p) for p in poly]
    if min(vals)>=0:return poly
    if max(vals)<0:return ()
    out=[]
    for i,x in enumerate(poly):
        y=poly[(i+1)%len(poly)];u=vals[i];v=vals[(i+1)%len(poly)]
        if u>=0:out.append(x)
        if u*v<0:out.append(tuple((v*s-u*t)/(v-u) for s,t in zip(x,y)))
    return uniq(out)
def intersect(poly,lines):
    # Independent sequential clipping, with initial necessary checks.
    remaining=[]
    for l in set(lines):
        vals=[a(l,p) for p in poly]
        if max(vals)<0:return ()
        if min(vals)<0:remaining.append((min(vals),l))
    for _,l in sorted(remaining):
        poly=clip(poly,l)
        if not poly:break
    return poly
def rootpoly(l,r,lo,hi):
    return uniq(((l,yf(lo,l)),(r,yf(lo,r)),(r,yf(hi,r)),(l,yf(hi,l))))
def inroot(row,xy):
    p,y=xy;l,r,lo,hi=row[:4]
    return (p==l if l==r else l<p<r) and (y==yf(lo,p) if lo==hi else yf(lo,p)<y<yf(hi,p))
def data_load():
    data=defaultdict(dict)
    for r in read(M08/"inputs/m07-reference/m07-results/profile-moments.csv"):
        key=r["schedule"],(r["world"],int(r["H"]),r["institution"])
        ab=r["A_rule"],r["B_rule"];check(ab not in data[key],"raw row key")
        data[key][ab]=r
    eq(sum(map(len,data.values())),640,"raw moment inventory")
    return data
def make_games(data,group,sch,t):
    ctxs=group["contexts"]
    if isinstance(ctxs,str):
        ctxs=[ctx for sc,ctx in data if sc=="reviewed" and (ctx[1]==3 if ctxs=="H3_all" else ctx[1]==5 and ctx[2]=="private_free")]
    ret={}
    for ctx,c0 in product(map(tuple,ctxs),group["cost_scale"]):
        c=Q(c0);game={}
        for ab,r in data[sch,ctx].items():
            v=lambda x:Q(r[x])
            d=v("eligible_discounted_slots");uf=v("worker_reservation");ff=v("firm_reservation")
            aa=tuple((v("worker_"+actor+"_before_bonus")+t*v("team_output")/2-uf,v("raw_"+actor),v("credit_"+actor)-v("raw_"+actor)) for actor in ("A","B"))
            expense=(c-1)*v("monitor_review_cost")
            f=v("firm_before_bonus")-t*v("team_output")-expense-ff
            j=v("joint_nominal")-expense-2*uf-ff
            eq(aa[0][0]+aa[1][0]+f,j,"raw joint ledger")
            eq(aa[0][1]+aa[1][1],d,"raw pool budget")
            eq(aa[0][2]+aa[1][2],Z,"credited pool budget")
            check(d>=0,"nonnegative fee incidence")
            game[ab]=(aa,f,j,d,int(r["harm"]),int(r["productive"]),int(r["mutual_cooperation"]),v("expected_false_victims"))
        ret["/".join(map(str,ctx))+"/"+c0]=game
    return ret
def deviations(game):
    return {ab:tuple(set([sub(z[0][0],game[c,ab[1]][0][0]) for c in ROLES]+[sub(z[0][1],game[ab[0],c][0][1]) for c in ROLES])) for ab,z in game.items()}
def response_on_cell(dev,row,poly):
    pm=center(poly);assert inroot(row,pm)
    rr=[]
    for ab,ls in dev.items():
        yes=all(a(l,pm)>=0 for l in ls)
        if yes:
            check(all(a(l,v)>=0 for l in ls for v in poly),"weak best response throughout cell")
            rr.append(ab)
        else:
            # Exclusion certificate: either one deviation strictly improves on
            # the entire relative interior, or exact intersection lacks it.
            if any(a(l,pm)<0 and max(a(l,v) for v in poly)<=0 for l in ls):continue
            pp=intersect(poly,ls)
            check(not pp or not inroot(row,center(pp)),"no omitted response in cell")
    return tuple(sorted(rr))
def screen(rr,games,cap):
    zs=[games[s][ab] for s,rs in rr.items() for ab in rs]
    if any(not rs for rs in rr.values()):return "UNRESOLVED_NO_PURE"
    if any(z[4] for z in zs):return "HARM_RESPONSE"
    if any(not z[5] for z in zs):return "NONPRODUCTIVE_RESPONSE"
    if any(z[7]>cap for z in zs):return "FALSE_DISCIPLINE_CAP"
    return "SCREEN_PASS"
def signature(rr):return ";".join(s+":"+"|".join("+".join(ab) for ab in rs) for s,rs in rr.items())
def decode(s):return tuple(map(Q,s.split(":")))
def audit_family(rows,games,cap):
    dev={}
    for sc,g in games.items():
        ctx=sc.rsplit("/",1)[0]
        if ctx not in dev:dev[ctx]=deviations(g)
    parsed=[]
    for i,z in enumerate(rows):
        eq(int(z["cell"]),i,"contiguous cell IDs")
        l,r=Q(z["p_lo"]),Q(z["p_hi"]);lo,hi=decode(z["y_lo"]),decode(z["y_hi"])
        row=(l,r,lo,hi);check(Z<=l<=r<=P,"p range")
        poly=rootpoly(*row);eq(set(poly),set(decode(p) for p in z["polygon"].split(";")),"polygon serialization")
        # Independent direct deviation proof of every response, not sampling alone.
        cache={ctx:response_on_cell(ds,row,poly) for ctx,ds in dev.items()}
        rr={sc:cache[sc.rsplit("/",1)[0]] for sc in games}
        st=screen(rr,games,cap)
        eq(z["responses"],signature(rr),"complete relative-interior response relation")
        eq(z["status"],st,"local screen")
        parsed.append(dict(row=row,poly=poly,rr=rr,status=st,record=z))
    grouped=[(k,list(rs)) for k,rs in groupby(parsed,key=lambda x:x["row"][:2])]
    # Independently certify exact cover of p=[0,P], including every vertical
    # singleton, and each p-strip's y range [B*p,p] without gaps or overlaps.
    eq(grouped[0][0],(Z,Z),"origin stratum")
    eq(grouped[-1][0],(P,P),"maximum pool stratum")
    check(len(grouped)%2==1,"alternating p strata")
    for h,((l,r),rs) in enumerate(grouped):
        if h%2:
            check(l<r,"open p interval")
            eq(grouped[h-1][0],(l,l),"left p singleton")
            eq(grouped[h+1][0],(r,r),"right p singleton")
        else:eq(l,r,"singleton p stratum")
        pm=(l+r)/2
        check(len(rs)%2==1,"alternating quality strata")
        first=rs[0]["row"][2];last=rs[-1]["row"][3]
        for x in (l,r):eq(yf(first,x),B*x,"lower quality boundary");eq(yf(last,x),x,"upper quality boundary")
        check(any(yf(z["row"][2],pm)==K*pm and z["row"][2]==z["row"][3] for z in rs),"fee kink stratum")
        for i,z in enumerate(rs):
            _,_,lo,hi=z["row"]
            # verify kink does not cut inside a floor cell
            vals=[y-K*p for p,y in z["poly"]]
            check(not(min(vals)<0<max(vals)),"single fee segment")
            if i%2:
                check(yf(lo,pm)<yf(hi,pm),"open vertical slice")
                for x in (l,r):check(yf(lo,x)<=yf(hi,x),"no order reversal")
                eq(rs[i-1]["row"][2],lo,"lower singleton adjacent")
                eq(rs[i+1]["row"][2],hi,"upper singleton adjacent")
            else:eq(lo,hi,"singleton y slice")
            # Explicitly enumerate every later delivered-quality cell in strip.
            bad=set();zs=set();lower={ZERO}
            for j in range(i,len(rs)):
                other=rs[j];_,_,bottom,top=other["row"]
                if other["status"]!="SCREEN_PASS":bad.add(other["status"])
                for sc,abset in other["rr"].items():
                    for ab in abset:
                        v=games[sc][ab];zs.add(v)
                        for u,w,yc in v[0]:
                            lower.add((-u-yc*top[0],-w-yc*top[1],Z))
                            if j==i:lower.add((-u,-w,-yc))
                            else:lower.add((-u-yc*bottom[0],-w-yc*bottom[1],Z))
            st=next((x for x in ("UNRESOLVED_NO_PURE","HARM_RESPONSE","NONPRODUCTIVE_RESPONSE","FALSE_DISCIPLINE_CAP") if x in bad),"SCREEN_PASS")
            co=bool(zs) and all(v[6] for v in zs);err=max((v[7] for v in zs),default=Z)
            eq(z["record"]["suffix"],st,"universal suffix status")
            eq(int(z["record"]["all_cooperate"]),int(co),"universal cooperation")
            eq(Q(z["record"]["false_victims"]),err,"max false victim expectation")
            z.update(suffix=st,coop=co,lower=lower,zs=zs)
    return parsed
def bounds(poly):
    xs=[p for p,y in poly];qs=[y/p for p,y in poly if p>0]
    return min(xs),max(xs),min(qs,default=B),max(qs,default=B)
def cost(tech,q):
    a0,a1=map(Q,tech["slopes_in_x"]);x=4*q-3
    return a0*min(x,Q(1,2))+a1*max(Z,x-Q(1,2))
def outer_fee(tech,poly,root):
    _,r,ql,qh=bounds(poly)
    if r==0:return ZERO
    rp,ry=center(root);q=ry/rp if rp else B
    l,h=(B,K) if q<=K else (K,O)
    c0=cost(tech,l);s=(cost(tech,h)-c0)/(h-l)
    # For p in (0,r], (y-ql*p)/r <= (y-ql*p)/p.
    return c0+s*(ql-l),-s*ql/r,s/r
def split(poly):
    l,r,lo,hi=bounds(poly)
    if r==l and hi==lo:return None,None
    if r>l and (hi==lo or (r-l)/r>=hi-lo):line=(-(l+r)/2,O,Z)
    else:line=(Z,-(lo+hi)/2,O)
    return clip(poly,mul(line,-1)),clip(poly,line)
def relaxed(z,tech,poly,obj,target,kind):
    fee=outer_fee(tech,poly,z["poly"])
    cap=[sub((CAP,Z,Z),l) for l in z["lower"]]
    firm0={sub((v[1],-v[3],Z),mul(fee,v[3])) for v in z["zs"]}
    joint={sub((v[2],Z,Z),mul(fee,v[3])) for v in z["zs"]}
    firm={sub(f,mul(l,2)) for f in firm0 for l in z["lower"]}
    objls=firm if obj=="firm" else joint
    if kind=="RESIDUAL":
        ub=min(max(a(l,p) for p in poly) for l in objls)
        check(ub<=target,"residual valid upper bound")
        return
    eq(kind,"BOUND","leaf kind")
    # No feasible relative-interior point can reach the claimed threshold
    # even with the optimistic fee lower estimate.
    constraints=cap+([] if obj=="firm" else list(firm))+[sub(l,(target,Z,Z)) for l in objls]
    pts=intersect(poly,constraints)
    check(not pts or not inroot(z["row"],center(pts)),"leaf exact relaxed threshold exclusion")
def audit_tree(z,leaves,tech,obj,checker=None):
    by=keyed(leaves,["path"]);todo=[("",z["poly"])];nodes=0
    while todo:
        path,poly=todo.pop();nodes+=1
        check(bool(poly),"nonempty proof node")
        row=by.pop((path,),None)
        if row:
            if checker:checker(z,poly,row)
            else:relaxed(z,tech,poly,obj,Q(row["upper"]),row["kind"])
            continue
        check(any(p[0].startswith(path+"0") for p in by) and any(p[0].startswith(path+"1") for p in by),"both split descendants covered")
        a0,a1=split(poly);check(a0 and a1,"proper proof split")
        todo.append((path+"1",a1));todo.append((path+"0",a0))
    check(not by,"no orphaned or duplicate proof leaves")
    eq(nodes,2*len(leaves)-1,"full binary proof tree")
    return nodes
def closed_contains(poly,xy):
    def cross(a,b,c):return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
    if len(poly)==1:return xy==poly[0]
    # Degenerate collinear polylines from clipping are handled by bounding box.
    if all(cross(poly[0],poly[1],v)==0 for v in poly):
        return cross(poly[0],poly[1],xy)==0 and all(min(v[i] for v in poly)<=xy[i]<=max(v[i] for v in poly) for i in (0,1))
    vals=[cross(a,b,xy) for a,b in zip(poly,poly[1:]+poly[:1])]
    return min(vals)>=0 or max(vals)<=0
def conflict_check(z,tech,poly,row,ft,jt):
    kind=row["kind"]
    if kind=="RESIDUAL":return # unresolved, not a certificate of exclusion
    if kind=="COMMON_WITNESS":
        p,y,k=map(Q,(row["pool"],row["y0"],row["signing"]))
        check(inroot(z["row"],(p,y)),"common witness root")
        # Node membership: point lies on/in every oriented edge, or segment.
        check(closed_contains(poly,(p,y)),"common witness node membership")
        q=y/p if p else B;fee=cost(tech,q)
        eq(k,max(a(l,(p,y)) for l in z["lower"]),"common witness transfer")
        check(Z<=k<=CAP,"common witness transfer cap")
        f=min(v[1]-p*v[3]-fee*v[3]-2*k for v in z["zs"])
        j=min(v[2]-fee*v[3] for v in z["zs"])
        check(f>=ft and j>=jt,"common witness dual objectives")
        return
    eq(kind,"EXCLUDED","dual proof leaf kind")
    fee=outer_fee(tech,poly,z["poly"])
    lower=z["lower"]
    cap=[sub((CAP,Z,Z),l) for l in lower]
    firm0={sub((v[1],-v[3],Z),mul(fee,v[3])) for v in z["zs"]}
    joint={sub((v[2],Z,Z),mul(fee,v[3])) for v in z["zs"]}
    constraints=cap+[sub(sub(f,mul(l,2)),(ft,Z,Z)) for f in firm0 for l in lower]+[sub(j,(jt,Z,Z)) for j in joint]
    pts=intersect(poly,constraints)
    check(not pts or not inroot(z["row"],center(pts)),"simultaneous threshold exclusion")
def interval(ls,p):
    lo,hi=B,O
    for a0,b,c in ls:
        u=a0+b*p;v=c*p
        if v>0:lo=max(lo,-u/v)
        elif v<0:hi=min(hi,-u/v)
        elif u<0:return None
    return (lo,hi) if lo<=hi else None
def direct(games,p,q,k,tech,cap,screen_name):
    check(Z<=p<=P and B<=q<=O and Z<=k<=CAP,"contract range")
    # A separate 1D best-response construction at the exact chosen p.
    spans={sc:{ab:iv for ab,ls in deviations(g).items() if (iv:=interval(ls,p)) is not None} for sc,g in games.items()}
    roots=sorted({q,O,*[e for s in spans.values() for iv in s.values() for e in iv if q<=e<=O]})
    cells=[]
    for i,x in enumerate(roots):
        cells.append((x,x))
        if i+1<len(roots):cells.append((x,roots[i+1]))
    fee=cost(tech,q);w=[];f=[];j=[];errors=[];co=[]
    for l,r in cells:
        mid=(l+r)/2
        for sc,g in games.items():
            rs=[ab for ab,iv in spans[sc].items() if iv[0]<=mid<=iv[1]]
            check(bool(rs),"direct witness pure coverage")
            for ab in rs:
                v=g[ab];check(v[5] and not v[4],"direct witness productive nonharmful")
                for line in v[0]:w.extend([a(line,(p,p*l))+k,a(line,(p,p*r))+k])
                f.append(v[1]-p*v[3]-fee*v[3]-2*k);j.append(v[2]-fee*v[3]);errors.append(v[7]);co.append(v[6])
    values=(min(w),min(f),min(j),max(errors),int(all(co)))
    check(min(values[:2])>=0 and values[3]<=cap,"direct participation and false cap")
    if screen_name=="cooperative":eq(values[4],1,"direct mutual cooperation")
    eq(k,max(Z,k-values[0]),"minimal common signing transfer")
    return values
def main():
    des=json.loads((REF/"inputs/design.json").read_text());cfg=json.loads((ROOT/"inputs/design.json").read_text())
    groups={g["name"]:g for g in json.loads((M08/"inputs/design.json").read_text())["groups"]}
    data=data_load()
    rows=defaultdict(list)
    for r in read(RESULT/"response-cells.csv"):rows[r["group"],r["schedule"],r["team_rate"]].append(r)
    leaves=defaultdict(list)
    kfields=("group","technology","screen","objective")
    for r in read(RESULT/"proof-leaves.csv"):leaves[tuple(r[x] for x in kfields)+(r["schedule"],r["team_rate"],r["cell"])].append(r)
    sel=keyed(read(RESULT/"selection.csv"),kfields);summary=keyed(read(RESULT/"proof-summary.csv"),kfields)
    old=keyed(read(REF/"m09-results/selection.csv"),kfields)
    conflicts=keyed(read(RESULT/"conflict-summary.csv"),["group","technology"])
    conflict_leaves=defaultdict(list)
    for r in read(RESULT/"conflict-proof.csv"):
        conflict_leaves[r["group"],r["technology"],r["schedule"],r["team_rate"],r["cell"]].append(r)
    for gn in des["groups"]:
        cap=Q(groups[gn]["false_cap"]);families={};cert_lower={}
        for sch,t0 in product(des["schedules"],des["team_rates"]):
            t=Q(t0);g=make_games(data,groups[gn],sch,t)
            families[sch,str(t)]=(g,audit_family(rows.pop((gn,sch,str(t))),g,cap))
        print("PASS independent response cover",gn,flush=True)
        for tech,screen_name,obj in product(des["technologies"],("productive","cooperative"),("firm","joint")):
            key=(gn,tech["name"],screen_name,obj);s=sel.pop(key);su=summary.pop(key);prior=old.pop(key)
            rootcount=nn=nl=res=0;maxub=Z
            for (sch,t),(g,zs) in families.items():
                for i,z in enumerate(zs):
                    kk=key+(sch,t,str(i))
                    if z["suffix"]!="SCREEN_PASS" or screen_name=="cooperative" and not z["coop"]:
                        check(kk not in leaves,"rejected root has no proof");continue
                    ls=leaves.pop(kk);rootcount+=1;nl+=len(ls);res+=sum(r["kind"]=="RESIDUAL" for r in ls)
                    nn+=audit_tree(z,ls,tech,obj);maxub=max(maxub,*[Q(r["upper"]) for r in ls])
            for val,k in ((rootcount,"roots"),(nn,"nodes"),(nl,"leaves"),(res,"residuals")):eq(val,int(su[k]),"proof summary "+k)
            # M09's selected witness is not a stand-in for its supremum.
            prev=direct(families[prior["schedule"],prior["team_rate"]][0],Q(prior["pool"]),Q(prior["q0"]),Q(prior["signing"]),tech,cap,screen_name)
            fields=("worker_margin","firm_margin","joint_margin","false_victims","all_cooperate")
            for val,k in zip(prev,fields):eq(val,Q(prior[k]),"frozen M09 witness "+k)
            eq(Q(s["m09_witness"]),prev[1 if obj=="firm" else 2],"M09 seed objective")
            eq(Q(s["m09_sup"]),Q(prior["program_sup"]),"M09 predecessor supremum")
            g,zs=families[s["schedule"],s["team_rate"]];p,q,k=map(Q,(s["pool"],s["q0"],s["signing"]))
            if s["source"]=="M10":
                z=zs[int(s["cell"])];check(inroot(z["row"],(p,p*q)),"exact selected floor cell")
                eq(z["suffix"],"SCREEN_PASS","selected root admitted")
                if screen_name=="cooperative":check(z["coop"],"selected cooperative root")
            else:
                eq(s["source"],"M09","seed provenance")
                for x in ("schedule","team_rate","pool","q0","signing"):eq(s[x],prior[x],"unchanged seed contract")
            actual=direct(g,p,q,k,tech,cap,screen_name)
            for x,v in zip(fields,actual):eq(Q(s[x]),v,"M10 direct witness "+x)
            eq(Q(s["x"]),4*q-3,"investment normalization");eq(Q(s["fee"]),cost(tech,q),"exact technology fee")
            lower=Q(s["lower"]);upper=Q(s["upper"])
            eq(lower,actual[1 if obj=="firm" else 2],"exact feasible lower bound")
            cert_lower[tech["name"],screen_name,obj]=lower
            check(lower>=Q(s["m09_witness"]),"no witness regression")
            eq(upper,max(lower,Q(prior["program_sup"]),maxub),"global bound from cover")
            check(Q(prior["program_sup"])<=max(lower,maxub),"predecessor supremum included in actual proof")
            eq(Q(s["gap"]),upper-lower,"absolute gap")
            eq(Q(s["improvement_over_m09_sup"]),lower-Q(prior["program_sup"]),"certified improvement")
            eq(s["qualification"],"GAP_CERTIFIED" if upper-lower<=Q(cfg["absolute_objective_gap"]) else "BOUNDED_RESIDUAL","qualification verdict")
            print("PASS",*key,"leaves",nl,"residuals",res,flush=True)
        for tech in des["technologies"]:
            name=tech["name"];r=conflicts.pop((gn,name))
            tol=Q(cfg["absolute_objective_gap"])
            ft,jt=Q(r["firm_threshold"]),Q(r["joint_threshold"])
            for th,obj0 in ((ft,"firm"),(jt,"joint")):
                expected=min(cert_lower[name,sc,obj0] for sc in ("productive","cooperative"))-tol
                eq(th,Q(expected*10**9//1,10**9),"dual near-optimal threshold")
                check(th>0,"positive dual threshold")
            roots=nodes=nl=res=common=0
            for (sch,t),(g,zs) in families.items():
                for i,z in enumerate(zs):
                    kk=(gn,name,sch,t,str(i))
                    if z["suffix"]!="SCREEN_PASS":
                        check(kk not in conflict_leaves,"rejected root has no dual proof");continue
                    ls=conflict_leaves.pop(kk);roots+=1;nl+=len(ls)
                    res+=sum(x["kind"]=="RESIDUAL" for x in ls);common+=sum(x["kind"]=="COMMON_WITNESS" for x in ls)
                    nodes+=audit_tree(z,ls,tech,None,lambda z,poly,row:conflict_check(z,tech,poly,row,ft,jt))
            for val,k in ((roots,"roots"),(nodes,"nodes"),(nl,"leaves"),(res,"residuals"),(common,"common_witnesses")):eq(val,int(r[k]),"dual proof roster "+k)
            eq(r["verdict"],"DISJOINT" if not res and not common else "COMMON_WITNESS" if common else "BOUNDED_RESIDUAL","dual verdict")
            print("PASS dual proof",gn,name,r["verdict"],"leaves",nl,flush=True)
    check(not rows and not leaves and not sel and not summary and not old and not conflicts and not conflict_leaves,"all exact rosters consumed")
    print("PASS",N,"independent exact topology/ledger/leaf/witness assertions")
if __name__=="__main__":main()
