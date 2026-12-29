"""Independent certificate checker: reads frozen raw moments, not model8/model9.
Constructs response intervals by solving raw deviations; computes each robust
suffix by explicit traversal and maximum by a lower-envelope hull."""
from fractions import Fraction as Q
from pathlib import Path
from collections import defaultdict,Counter
from itertools import product
import csv,json
ROOT=Path(__file__).resolve().parent
RES=ROOT/"m09-results";REF=ROOT/"inputs/m08-reference"
ZERO=Q(0);ONE=Q(1);BASE=Q(3,4);KNOT=Q(7,8)
ROLES=("neutral","improve","cooperate","harm")
N=0
def eq(x,y,label):
    global N
    assert x==y,(label,x,y);N+=1
def check(x,label):eq(bool(x),True,label)
def read(p):
    with open(p,newline="") as f:return list(csv.DictReader(f))
def keyed(rows,fields):
    out={}
    for z in rows:
        k=tuple(z[f] for f in fields);check(k not in out,"unique key");out[k]=z
    return out
def makeiv(lo,hi,lc=True,hc=True):return (lo,hi,lc,hc) if lo<hi or lo==hi and lc and hc else None
def show(iv):
    if iv is None:return ""
    a,b,lc,hc=iv;return ("[" if lc else "(")+str(a)+","+str(b)+("]" if hc else ")")
def inside(iv,x):
    return iv is not None and (iv[0]<x or iv[0]==x and iv[2]) and (x<iv[1] or x==iv[1] and iv[3])
def mid(iv):return (iv[0]+iv[1])/2
def ev(line,q):return line[0]+line[1]*q
def limit(iv,lines):
    if iv is None:return None
    a,b,lc,hc=iv
    lows=[a];highs=[b]
    for u,v in lines:
        if v>0:lows.append(-u/v)
        elif v<0:highs.append(-u/v)
        elif u<0:return None
    lo=max(lows);hi=min(highs)
    return makeiv(lo,hi,lc if lo==a else True,hc if hi==b else True)
def rawdata():
    ret=defaultdict(dict)
    for r in read(REF/"inputs/m07-reference/m07-results/profile-moments.csv"):
        key=r["schedule"],(r["world"],int(r["H"]),r["institution"])
        ret[key][r["A_rule"],r["B_rule"]]=r
    eq(sum(map(len,ret.values())),640,"raw complete rows")
    return ret
def game_data(data,group,sch,p,t):
    ctxs=group["contexts"]
    if isinstance(ctxs,str):
        ctxs=[ctx for sc,ctx in data if sc=="reviewed" and (ctx[1]==3 if ctxs=="H3_all" else ctx[1]==5 and ctx[2]=="private_free")]
    ret={}
    for ctx,c in product(map(tuple,ctxs),group["cost_scale"]):
        g={}
        for ab,r in data[sch,ctx].items():
            v=lambda x:Q(r[x])
            d=v("eligible_discounted_slots");uf=v("worker_reservation");ff=v("firm_reservation")
            a=tuple((v("worker_"+actor+"_before_bonus")+p*v("raw_"+actor)+t*v("team_output")/2-uf,p*(v("credit_"+actor)-v("raw_"+actor))) for actor in ("A","B"))
            expense=(Q(c)-1)*v("monitor_review_cost")
            f=v("firm_before_bonus")-t*v("team_output")-p*d-expense-ff
            j=v("joint_nominal")-expense-2*uf-ff
            g[ab]=(a,f,j,d,int(r["harm"]),int(r["productive"]),int(r["mutual_cooperation"]),v("expected_false_victims"))
            eq(a[0][0]+a[1][0]+f,j,"raw joint ledger")
            eq(a[0][1]+a[1][1],ZERO,"budget balance")
        ret["/".join(map(str,ctx))+"/"+c]=g
    return ret
def partition(games,base=BASE):
    marks={base,ONE}
    if base<=KNOT:marks.add(KNOT)
    for game in games.values():
        for (a,b),z in game.items():
            ds=[]
            for actor in (0,1):
                for rule in ROLES:
                    other=game[(rule,b) if actor==0 else (a,rule)][0][actor]
                    u,v=z[0][actor];ds.append((u-other[0],v-other[1]))
            iv=limit((base,ONE,True,True),ds)
            if iv:marks.update(iv[:2])
    cuts=sorted(marks);cells=[]
    for i,x in enumerate(cuts):
        cells.append((x,x,True,True))
        if i+1<len(cuts):cells.append((x,cuts[i+1],False,False))
    result=[]
    for iv in cells:
        q=mid(iv);rr={}
        for sc,g in games.items():
            values={ab:tuple(ev(a,q) for a in z[0]) for ab,z in g.items()}
            rr[sc]=tuple(sorted((a,b) for a,b in g if all(values[a,b][0]>=values[c,b][0] and values[a,b][1]>=values[a,c][1] for c in ROLES)))
        result.append((iv,rr))
    return result
def status(rr,games,cap):
    zs=[games[s][ab] for s,r in rr.items() for ab in r]
    if any(not r for r in rr.values()):return "UNRESOLVED_NO_PURE"
    if any(z[4] for z in zs):return "HARM_RESPONSE"
    if any(not z[5] for z in zs):return "NONPRODUCTIVE_RESPONSE"
    if any(z[7]>cap for z in zs):return "FALSE_DISCIPLINE_CAP"
    return "SCREEN_PASS"
def cost(tech,q):
    a,b=map(Q,tech["slopes_in_x"]);x=4*q-3
    return a*min(x,Q(1,2))+b*max(ZERO,x-Q(1,2))
def envelope(lines):
    """Lower envelope from descending slopes, intersection starts increasing."""
    d={}
    for a,b in lines:d[b]=min(d.get(b,a),a)
    stack=[]
    for b,a in sorted(d.items(),reverse=True):
        while stack:
            c,e,start=stack[-1]
            cross=(a-c)/(e-b)
            if start is not None and cross<=start:stack.pop()
            else:break
        stack.append((a,b,cross if stack else None))
    return stack
def maximum(iv,lines):
    env=envelope(lines)
    pts={iv[0],iv[1],*[s for _,_,s in env if s is not None and iv[0]<=s<=iv[1]]}
    v=max(min(ev((a,b),q) for a,b in lines) for q in pts)
    return v,limit(iv,[(a-v,b) for a,b in lines])
def suffix_bounds(games,cells,i,cap):
    # Explicitly enumerate every later interval; current start is variable x=q0.
    zset=set();lower={(ZERO,ZERO)};bad=set()
    for j in range(i,len(cells)):
        iv,rr=cells[j];st=status(rr,games,cap)
        if st!="SCREEN_PASS":bad.add(st)
        for s,r in rr.items():
            for ab in r:
                z=games[s][ab];zset.add(z)
                for a,b in z[0]:
                    lower.add((-a-b*iv[1],ZERO))
                    if j==i:lower.add((-a,-b))
                    else:lower.add((-a-b*iv[0],ZERO))
    st=next((x for x in ("UNRESOLVED_NO_PURE","HARM_RESPONSE","NONPRODUCTIVE_RESPONSE","FALSE_DISCIPLINE_CAP") if x in bad),"SCREEN_PASS")
    return st,all(z[6] for z in zset) and bool(zset),max((z[7] for z in zset),default=ZERO),lower,zset
def economics(iv,lower,zset,tech):
    # Independently interpolate exact cost line from endpoints of segment.
    q=mid(iv);left,right=(BASE,KNOT) if q<=KNOT else (KNOT,ONE)
    slope=(cost(tech,right)-cost(tech,left))/(right-left)
    intercept=cost(tech,left)-slope*left
    firm={(z[1]-z[3]*intercept,-z[3]*slope) for z in zset}
    joint={(z[2]-z[3]*intercept,-z[3]*slope) for z in zset}
    # Every inequality: k>=worker deficits, k<=.2, 2k<=firm surplus.
    obj={(f-2*l,g-2*m) for f,g in firm for l,m in lower}
    adm=limit(iv,[(Q(1,5)-a,-b) for a,b in lower]+list(obj))
    if not adm:return None,None,None
    return adm,maximum(adm,obj),maximum(adm,joint)
def direct_witness(games,cells,q,k,fee):
    w=[];f=[];j=[];e=[];coop=[]
    for iv,rr in cells:
        if iv[1]<q or iv[1]==q and not iv[3]:continue
        for sc,rs in rr.items():
            check(bool(rs),"witness pure response")
            for ab in rs:
                z=games[sc][ab];check(z[5] and not z[4],"witness productive nonharm")
                for a in z[0]:w.extend([ev(a,max(iv[0],q))+k,ev(a,iv[1])+k])
                f.append(z[1]-z[3]*fee-2*k);j.append(z[2]-z[3]*fee);e.append(z[7]);coop.append(z[6])
    return min(w),min(f),min(j),max(e),int(all(coop))
def regression(data,groups):
    # Frozen IV-M08 strict H3 all-world all-record, uncertain cost witness.
    p=Q("2754390950371063796467758379/5605900272771866390030000000")
    g=game_data(data,groups["H3_all_cost_uncertain"],"low_burden",p,ZERO)
    cs=partition(g,Q(9,10));w=direct_witness(g,cs,Q(9,10),ZERO,Q(1,10))
    for value,target in zip(w[:4],("611690691143352072871510706903/31241834461120000000000000000000","13983534223445577884893298693/624836689222400000000000000000","2461517547379079927/40000000000000000000","320114249/100000000000")):
        eq(value,Q(target),"M08 frozen exact strict gain")
    check(w[4]==1 and min(w[:3])>0 and w[3]<Q(1,50),"M08 strict band")
    print("PASS IV-M08 strict fixed-p closed-band regression:",*[format(float(x),".9f") for x in w[:4]])
def union(ivs):
    out=[]
    for a,b,lc,hc in sorted(ivs,key=lambda v:(v[0],not v[2],v[1])):
        if out and (a<out[-1][1] or a==out[-1][1] and (lc or out[-1][3])):
            x,y,xc,yc=out.pop()
            out.append((x,max(y,b),xc or (a==x and lc),hc if b>y else yc or (b==y and hc)))
        else:out.append((a,b,lc,hc))
    return out
def bands_regression(data,groups):
    """Recompute every available fixed-p band at frozen p,k and fee, over [0,1].
    Blank rows (no predecessor-selected positive p) are not global re-solves."""
    total=0;blank=0
    for name,prefix,coop in (("fixed-contract-bands.csv","guaranteed_q",False),("cooperation-bands.csv","cooperative_q",True)):
        for r in read(REF/"m08-results"/name):
            if not r["fixed_p"]:
                blank+=1;continue
            p=Q(r["fixed_p"]);k=Q(r["signing_transfer"]);fee=ZERO if r["license"]=="free_benchmark" else Q(1,10)
            group=groups[r["group"]];g=game_data(data,group,r["schedule"],p,Q(r["team_rate"]))
            cs=partition(g,ZERO);valid=[]
            for iv,rr in cs:
                if status(rr,g,Q(group["false_cap"]))!="SCREEN_PASS":continue
                zs=[g[s][ab] for s,rs in rr.items() for ab in rs]
                if coop and not all(z[6] for z in zs):continue
                if any(z[1]-fee*z[3]-2*k<0 for z in zs):continue
                admit=limit(iv,[(a+k,b) for z in zs for a,b in z[0]])
                if admit:valid.append(admit)
            u=union(valid)
            last=next((v for v in u if v[1]==ONE and v[3]),None)
            check(last is not None,"M08 q=1 band")
            eq(last[0],Q(r[prefix+"_lo"]),"M08 exact lower end")
            eq(int(last[2]),int(r[prefix+"_lo_closed"]),"M08 lower endpoint inclusion")
            eq(last[1],Q(r[prefix+"_hi"]),"M08 upper end")
            column="cooperative_q_union" if coop else "q_union"
            eq(";".join(map(show,u)),r[column],"M08 entire fixed-contract q union")
            total+=1
    eq(total+blank,720,"predecessor bands roster")
    print("PASS",total,"nonblank predecessor fixed-contract bands, blank rows recorded:",blank)
def main():
    des=json.loads((ROOT/"inputs/design.json").read_text())
    groups={g["name"]:g for g in json.loads((REF/"inputs/design.json").read_text())["groups"]}
    data=rawdata();fields=["group","schedule","team_rate","pool"]
    RR=keyed(read(RES/"response-cells.csv"),fields+["cell"])
    REG=keyed(read(RES/"investment-regions.csv"),fields+["technology","cell"])
    POL=keyed(read(RES/"policy-summary.csv"),fields+["technology","screen"])
    SEL=keyed(read(RES/"selection.csv"),["group","technology","screen","objective"])
    TIE=keyed(read(RES/"maximizing-cells.csv"),["group","technology","screen","objective","schedule","team_rate","pool","cell"])
    best=defaultdict(list);families={}
    for gn,sch,t0,p0 in product(des["groups"],des["schedules"],des["team_rates"],des["pools"]):
        t,p=Q(t0),Q(p0);k0=(gn,sch,str(t),str(p));g=game_data(data,groups[gn],sch,p,t);cap=Q(groups[gn]["false_cap"])
        cs=partition(g);families[k0]=(g,cs,cap)
        for i,(iv,rr) in enumerate(cs):
            row=RR.pop(k0+(str(i),))
            eq(row["quality"],show(iv),"quality cell")
            eq(row["status"],status(rr,g,cap),"cell screen")
            eq(row["responses"],";".join(s+":"+"|".join("+".join(ab) for ab in r) for s,r in rr.items()),"all weak pure responses")
        prepared=[suffix_bounds(g,cs,i,cap) for i in range(len(cs))]
        for tech in des["technologies"]:
            name=tech["name"];admitted=[]
            for i,(iv,_) in enumerate(cs):
                st,co,err,lower,zset=prepared[i]
                row=REG.pop(k0+(name,str(i)))
                adm=fo=jo=None
                if st=="SCREEN_PASS":
                    adm,fo,jo=economics(iv,lower,zset,tech)
                    st="FEASIBLE" if adm else "PARTICIPATION"
                eq(row["floor_cell"],show(iv),"floor cell")
                eq(row["status"],st,"robust screen")
                eq(row["all_cooperate"],str(int(co)),"all cooperate")
                eq(Q(row["false_victims"]),err,"max false victim expectation")
                eq(row["admitted"],show(adm),"exact feasible floor interval")
                for obj,o in (("firm",fo),("joint",jo)):
                    eq(row[obj+"_sup"],str(o[0]) if o else "","exact objective supremum")
                    eq(row[obj+"_attaining"],show(o[1]) if o else "","exact objective attaining set")
                if adm:admitted.append((i,co,adm,fo,jo))
            for screen in ("productive","cooperative"):
                pr=POL.pop(k0+(name,screen));eligible=[a for a in admitted if screen=="productive" or a[1]]
                eq(int(pr["admitted_cells"]),len(eligible),"policy count")
                for obj,j in (("firm",3),("joint",4)):
                    v=max((a[j][0] for a in eligible),default=None)
                    entries=[(k0,a[0],a[2],a[j]) for a in eligible if a[j][0]==v]
                    eq(pr[obj+"_sup"],str(v) if v is not None else "","policy sup")
                    eq(int(pr[obj+"_attained"]),int(any(a[3][1] is not None for a in entries)),"policy attainment")
                    bk=(gn,name,screen,obj)
                    if entries and (not best[bk] or v>best[bk][0][3][0]):best[bk]=entries
                    elif entries and v==best[bk][0][3][0]:best[bk].extend(entries)
    check(not RR and not REG and not POL,"complete cell and policy inventories")
    for gn,name,screen,obj in product(des["groups"],[t["name"] for t in des["technologies"]],("productive","cooperative"),("firm","joint")):
        bk=(gn,name,screen,obj);s=SEL.pop(bk);entries=best[bk];v=entries[0][3][0] if entries else None
        att=[a for a in entries if a[3][1] is not None]
        eq(s["program_sup"],str(v) if v is not None else "","global sup")
        eq(int(s["program_attained"]),int(bool(att)),"global attainment")
        eq(int(s["supremum_cells"]),len(entries),"global maximizing cell count")
        eq(int(s["attaining_cells"]),len(att),"global attaining cell count")
        for kk,i,adm,o in entries:
            tr=TIE.pop(bk+kk[1:]+(str(i),))
            eq(tr["admitted"],show(adm),"global tie admitted")
            eq(tr["attaining"],show(o[1]),"global tie attainment")
            eq(Q(tr["program_sup"]),v,"global tie value")
        if v is None or v<=0:
            eq(s["choice"],"OUTSIDE_TIED_PROGRAM" if v==0 and att else "OUTSIDE","outside choice");continue
        eq(s["choice"],"MAXIMUM" if att else "SUPREMUM_ONLY_NEAR_WITNESS","selection type")
        kk=(gn,s["schedule"],s["team_rate"],s["pool"]);i=int(s["cell"]);q=Q(s["q0"]);k=Q(s["signing"])
        ee=[e for e in (att or entries) if e[:2]==(kk,i)]
        eq(len(ee),1,"selected optimizing cell")
        e=ee[0];check(inside(e[2],q),"witness in feasible interval")
        if att:check(inside(e[3][1],q),"attaining witness")
        eq(Q(s["x"]),4*q-3,"normalized investment")
        tech=next(t for t in des["technologies"] if t["name"]==name);fee=cost(tech,q)
        eq(Q(s["fee"]),fee,"piecewise fee")
        g,cs,cap=families[kk];w=direct_witness(g,cs,q,k,fee)
        for a,b in zip(w,("worker_margin","firm_margin","joint_margin","false_victims","all_cooperate")):eq(Q(s[b]),a,"direct witness "+b)
        check(ZERO<=k<=Q(1,5) and min(w[:2])>=0 and w[3]<=cap,"participation and false cap")
        eq(k,max(ZERO,k-w[0]),"minimal signing transfer")
        if screen=="cooperative":eq(w[4],1,"cooperation")
        actual=w[1] if obj=="firm" else w[2]
        check(actual<=v and actual>=Q(99,100)*v,"near-sup witness")
        if att:eq(actual,v,"attaining objective")
    check(not SEL and not TIE,"complete decision and tie inventories")
    regression(data,groups)
    bands_regression(data,groups)
    print("PASS",N,"independent exact/ledger/roster/decision assertions")
if __name__=="__main__":main()
