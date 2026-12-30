# VI-M01 deterministic exact-rational engine. No floating point, no fitted values.
# Build with overflow/bounds checks ON. All normal execution uses mutation=none.
import std/[os, strutils]

type
  Q = object
    n,d: int64
  Cell = object
    id: string
    w,c,q,k,cap,r: array[2,Q]
    demand,h,eta,delta: Q
    fixedTotal: bool
  Mut = enum none, referralDouble, rawLeadReferral, missingCap, revenueUnconverted,
    qualityConversion, missingCrowdout, noDiscount, reverseBR, wrongRationing
  Outcome = object
    request, allocated, genericContact, genericConverted, referralConverted,
      prospective, admittedGeneric, admittedReferral, enrolled, lostGeneric,
      lostReferral, capacityLost, unallocatedReferral, quality, cost, profit: Q
  Period = object
    base,generic,outside,requested,allocated,uniqueTotal: Q
    o: array[2,Outcome]
  GameProfile = object
    p: array[2,int]
    t: array[2,Period]
    payoff,gross,enrolled,quality: array[2,Q]

proc gcd(a,b:int64):int64 =
  var x=abs(a); var y=abs(b)
  while y != 0:
    let t=x mod y; x=y; y=t
  x
proc rat(n:int64,d:int64=1):Q =
  if d==0: raise newException(ValueError,"zero denominator")
  if n==0: return Q(n:0,d:1)
  let g=gcd(n,d)
  if d<0: Q(n: -(n div g),d: -(d div g)) else: Q(n:n div g,d:d div g)
proc parseQ(s:string):Q =
  let x=s.split('/')
  if x.len==1: rat(parseBiggestInt(x[0]).int64)
  elif x.len==2: rat(parseBiggestInt(x[0]).int64,parseBiggestInt(x[1]).int64)
  else: raise newException(ValueError,"bad rational " & s)
proc `$`(x:Q):string =
  if x.d==1: $x.n else: $x.n & "/" & $x.d
proc `+`(a,b:Q):Q =
  let g=gcd(a.d,b.d)
  rat(a.n*(b.d div g)+b.n*(a.d div g),(a.d div g)*b.d)
proc `-`(a,b:Q):Q = a+rat(-b.n,b.d)
proc `*`(a,b:Q):Q =
  let g=gcd(a.n,b.d); let h=gcd(b.n,a.d)
  rat((a.n div g)*(b.n div h),(a.d div h)*(b.d div g))
proc `/`(a,b:Q):Q = a*rat(b.d,b.n)
proc `==`(a,b:Q):bool = a.n==b.n and a.d==b.d
proc `<`(a,b:Q):bool = a.n*b.d < b.n*a.d
proc `<=`(a,b:Q):bool = a==b or a<b
proc minQ(a,b:Q):Q = (if a<b: a else: b)
let zero=rat(0); let one=rat(1); let m=one; let cr=rat(3,4)
let profiles=[[0,0],[0,1],[1,0],[1,1]]
let names=["PP","PM","MP","MM"]
proc parseCell(line:string):Cell =
  let f=line.split('\t')
  if f.len!=27: raise newException(ValueError,"roster fields " & $f.len)
  result.id=f[0]
  result.w=[one,parseQ(f[12])]; result.c=[parseQ(f[13]),parseQ(f[14])]
  result.q=[parseQ(f[15]),parseQ(f[16])];result.k=[rat(2),parseQ(f[17])]
  result.cap=[parseQ(f[18]),parseQ(f[19])];result.r=[parseQ(f[20]),parseQ(f[21])]
  result.demand=parseQ(f[22]);result.h=parseQ(f[23]);result.eta=parseQ(f[24]);result.delta=parseQ(f[25])
  if f[26] notin ["FIXED_TOTAL","ADDITIONAL_REFERRAL"]: raise newException(ValueError,"regime")
  result.fixedTotal=(f[26]=="FIXED_TOTAL")
proc period(c:Cell,p:array[2,int],base:Q,req:array[2,Q],mut:Mut):Period =
  result.base=base
  result.requested=req[0]+req[1]
  var alloc=req
  if c.fixedTotal and zero<result.requested:
    let f=minQ(one,base/result.requested)
    for i in 0..1: alloc[i]=req[i]*f
  result.allocated=alloc[0]+alloc[1]
  result.generic=if c.fixedTotal and mut!=missingCrowdout: base-result.allocated else: base
  result.uniqueTotal=result.generic+result.allocated
  var a:array[2,Q]
  for i in 0..1:
    let s=p[i]; a[i]=c.w[s]*(one+c.eta*c.q[s])
  let denom=one+a[0]+a[1]
  result.outside=result.generic/denom
  for i in 0..1:
    let s=p[i]
    var o:Outcome
    o.request=req[i];o.allocated=alloc[i];o.unallocatedReferral=req[i]-alloc[i]
    o.genericContact=result.generic*a[i]/denom
    let conversion=if mut==qualityConversion: c.q[s] else: c.c[s]
    o.genericConverted=conversion*o.genericContact
    o.referralConverted=cr*alloc[i]
    if mut==referralDouble: o.referralConverted=o.referralConverted+o.referralConverted
    o.prospective=o.genericConverted+o.referralConverted
    o.enrolled=if mut==missingCap: o.prospective else: minQ(c.cap[s],o.prospective)
    if o.prospective==zero:
      o.admittedGeneric=zero;o.admittedReferral=zero
    elif mut==wrongRationing:
      o.admittedGeneric=minQ(o.enrolled,o.genericConverted);o.admittedReferral=o.enrolled-o.admittedGeneric
    else:
      o.admittedGeneric=o.genericConverted*o.enrolled/o.prospective
      o.admittedReferral=o.referralConverted*o.enrolled/o.prospective
    o.lostGeneric=o.genericContact-o.genericConverted
    o.lostReferral=o.allocated-o.referralConverted
    o.capacityLost=o.prospective-o.enrolled
    o.quality=c.q[s]*o.enrolled;o.cost=c.k[s]
    o.profit=m*(if mut==revenueUnconverted: o.genericContact+o.allocated else: o.enrolled)-o.cost
    result.o[i]=o
proc evaluate(c:Cell,p:array[2,int],mut:Mut):GameProfile =
  result.p=p
  result.t[0]=period(c,p,c.demand,[zero,zero],mut)
  var requests:array[2,Q]
  for i in 0..1:
    let o=result.t[0].o[i]
    requests[i]=c.r[p[i]]*(if mut==rawLeadReferral:o.genericContact else:o.enrolled)
  result.t[1]=period(c,p,c.demand*c.h,requests,mut)
  for i in 0..1:
    let a=result.t[0].o[i];let b=result.t[1].o[i]
    let delta=if mut==noDiscount:one else:c.delta
    result.enrolled[i]=a.enrolled+b.enrolled
    result.quality[i]=a.quality+b.quality
    result.gross[i]=m*(a.enrolled+c.delta*b.enrolled)
    result.payoff[i]=a.profit+delta*b.profit
proc rate(z,n:Q):string = (if n==zero: "NA" else: $(z/n))
proc writeRow(f:File,fields:seq[string]) = f.writeLine(fields.join("\t"))
proc outFields(o:Outcome):seq[string] =
  @[$o.request,$o.allocated,$o.genericContact,$o.genericConverted,$o.referralConverted,
    $o.prospective,$o.admittedGeneric,$o.admittedReferral,$o.enrolled,$o.lostGeneric,
    $o.lostReferral,$o.capacityLost,$o.unallocatedReferral,$o.quality,$o.cost,$o.profit]
let sharedHeader = @["cell","profile","period","base_demand","generic_pool","generic_outside","requested","allocated","unique_total"]
let sideFields = @["request","allocated_ref","generic_contact","generic_converted","referral_converted","prospective","admitted_generic","admitted_referral","enrolled","unconverted_generic","unconverted_referral","capacity_lost","unallocated_referral","quality","fixed_cost","profit"]
let profHeader = @["cell","profile","payoff_i","payoff_j","enrolled_i","enrolled_j","quality_i","quality_j","rate_i","rate_j","total_enrolled","total_quality","total_rate"]
let matrixHeader = @["cell","pp_i","pp_j","pm_i","pm_j","mp_i","mp_j","mm_i","mm_j","dP_i","dM_i","dP_j","dM_j","boundary_P_i","boundary_M_i","boundary_P_j","boundary_M_j","equilibria","n_eq","tie","no_pure"]
proc run(input,outdir:string,mut:Mut) =
  createDir(outdir)
  let lf=open(outdir/"ledger.tsv",fmWrite); defer:lf.close()
  let pf=open(outdir/"profiles.tsv",fmWrite);defer:pf.close()
  let mf=open(outdir/"matrix.tsv",fmWrite);defer:mf.close()
  var lh=sharedHeader
  for tag in ["i","j"]:
    for s in sideFields:lh.add(tag & "_" & s)
  writeRow(lf,lh);writeRow(pf,profHeader);writeRow(mf,matrixHeader)
  var count=0;var first=true
  for line in lines(input):
    if first:
      first=false
      if not line.startsWith("cell\ti_w\t"):raise newException(ValueError,"roster header")
      continue
    let c=parseCell(line);inc count
    var g:array[4,GameProfile]
    for n,p in profiles:
      g[n]=evaluate(c,p,mut)
      let x=g[n]
      for t in 0..1:
        let z=x.t[t]
        writeRow(lf,@[c.id,names[n],$(t+1),$z.base,$z.generic,$z.outside,$z.requested,$z.allocated,$z.uniqueTotal] & outFields(z.o[0]) & outFields(z.o[1]))
      let en=x.enrolled[0]+x.enrolled[1];let qu=x.quality[0]+x.quality[1]
      writeRow(pf,@[c.id,names[n],$x.payoff[0],$x.payoff[1],$x.enrolled[0],$x.enrolled[1],$x.quality[0],$x.quality[1],rate(x.quality[0],x.enrolled[0]),rate(x.quality[1],x.enrolled[1]),$en,$qu,rate(qu,en)])
    # Compute both players' actual unilateral deviations independently.
    let d=[g[0].payoff[0]-g[2].payoff[0],g[1].payoff[0]-g[3].payoff[0],g[0].payoff[1]-g[1].payoff[1],g[2].payoff[1]-g[3].payoff[1]]
    let gd=[g[0].gross[0]-g[2].gross[0],g[1].gross[0]-g[3].gross[0],g[0].gross[1]-g[1].gross[1],g[2].gross[1]-g[3].gross[1]]
    var row = @[c.id]
    for x in g:row.add(@[$x.payoff[0],$x.payoff[1]])
    for v in d:row.add($v)
    for v in gd:row.add($(c.k[0]-v/(one+c.delta)))
    var eligible:seq[string]
    for n,p in profiles:
      var eligibleBoth=true
      for i in 0..1:
        let own=p[i];let rival=p[1-i];let x=d[i*2+rival]
        let z=if mut==reverseBR:zero-x else:x
        if (own==0 and z<zero) or (own==1 and zero<z):eligibleBoth=false
      if eligibleBoth:eligible.add(names[n])
    var tie=false
    for v in d:tie=tie or v==zero
    row.add(@[(if eligible.len==0:"-" else:eligible.join(",")),$eligible.len,(if tie:"1" else:"0"),(if eligible.len==0:"1" else:"0")]);writeRow(mf,row)
  echo "NATIVE cells=",count," profiles=",count*4," period_rows=",count*8," mutant=",mut
if paramCount()<2 or paramCount()>3:quit("usage: engine roster.tsv outdir [challenge-mutant]",2)
let mut=if paramCount()==3:parseEnum[Mut](paramStr(3)) else:none
if mut!=none and extractFilename(paramStr(1))!="challenges.tsv":quit("mutation only admitted on challenge roster",2)
run(paramStr(1),paramStr(2),mut)
