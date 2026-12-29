"""Independent editorial correspondence audit, not a fresh economic proof."""
import csv, hashlib, json, operator, re
from collections import Counter
from decimal import Decimal, localcontext, ROUND_HALF_EVEN
from fractions import Fraction
from pathlib import Path
H=Path(__file__).resolve().parent
def require(ok, label):
    if not ok: raise AssertionError(label)
def digest(path):
    with path.open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()
def manifest(path):
    out={}
    for line in path.read_text().splitlines():
        hash_,name=line.split('  ',1); name=name.removeprefix('./')
        require(re.fullmatch('[0-9a-f]{64}',hash_) is not None,'digest format')
        require(not name.startswith('/') and '..' not in Path(name).parts and name not in out,'manifest path')
        out[name]=hash_
    return out
def source_audit(root, spec):
    pins=manifest(root/'SOURCE-PINS.sha256')
    expected={'paper-II/II-M27/SHA256SUMS','paper-II/II-M38/SHA256SUMS'} | {f'paper-IV/IV-M{i:02}/SHA256SUMS' for i in range(1,18)}
    require(set(pins)==expected,'source pin roster')
    frozen=root/'inputs/frozen'
    require({p.name for p in frozen.iterdir()}=={f'IV-M{i:02}' for i in range(1,18)},'milestone roster')
    files=0
    for i in range(1,18):
        name=f'IV-M{i:02}'; base=frozen/name
        require(digest(base/'SHA256SUMS')==pins[f'paper-IV/{name}/SHA256SUMS'],'source manifest digest '+name)
        orig=manifest(base/'SHA256SUMS')
        actual={str(p.relative_to(base)) for p in base.rglob('*') if p.is_file()}
        require(not any(p.is_symlink() for p in base.rglob('*')),'source symlink')
        if i==17: allowed=set(orig)|{'SHA256SUMS'}
        else:
            allowed={'SHA256SUMS','SOURCE-PINS.sha256','README.md'}|({'MODEL.md','RESEARCH-PROTOCOL.md'} if i==1 else {'RESEARCH-NOTE.md'})
            allowed|={m['source'].split('/',1)[1] for m in spec['metrics'] if m.get('source','').startswith(name+'/')}
        require(actual==allowed, f'source file roster {name}: {actual^allowed}')
        for rel in actual-{'SHA256SUMS'}:
            require(rel in orig and digest(base/rel)==orig[rel],'source bytes '+name+'/'+rel);files+=1
    return files
def result_rows(root, source):
    with (root/'inputs/frozen'/source).open(newline='') as f: return list(csv.DictReader(f))
def display(v,m):
    v*=Fraction(m['scale'])
    if m['format']=='d':
        require(v.denominator==1,'integer format'); return str(v.numerator)
    require(re.fullmatch(r'\.\d+f',m['format']) is not None,'precision')
    digits=int(m['format'][1:-1])
    # Exact rounding to a decimal lattice, nearest-even.
    scaled=v*10**digits
    n=round(scaled)
    # Preserve the sign of a negative value rounded to zero.
    sign='-' if scaled<0 else ''
    whole,frac=divmod(abs(n),10**digits)
    return f'{sign}{whole}.{frac:0{digits}d}'
def check_editorial(root,spec,register,macro_text,paper):
    claims={c['id']:c for c in spec['claims']}
    require(len(spec['claims'])==len(claims)==18 and set(claims)=={f'C{i:02}' for i in range(1,19)},'claim roster')
    metric_ids=[m['id'] for m in spec['metrics']]
    require(len(metric_ids)==len(set(metric_ids))==199,'metric roster')
    require([r['metric'] for r in register]==metric_ids,'register roster/order')
    tex=dict(re.findall(r'\\expandafter\\def\\csname m:([A-Za-z0-9_]+)\\endcsname\{([^{}]*)\}',macro_text))
    require(len(tex)==len(re.findall(r'\\expandafter\\def\\csname m:',macro_text))==199 and set(tex)==set(metric_ids),'macro roster')
    tags=re.findall(r'\\claim\{(C\d\d)\}',paper)
    require(Counter(tags)==Counter(claims.keys()),'manuscript claim roster')
    used=set(re.findall(r'\\M\{([A-Za-z0-9_]+)\}',paper))
    require(used<=set(metric_ids),'unknown manuscript metric')
    require({m['claim'] for m in spec['metrics'] if m['id'] in used}==set(claims),'manuscript metric coverage')
    vals={};cache={}
    ops={'gt':operator.gt,'ge':operator.ge,'lt':operator.lt,'le':operator.le}
    for metric,rec in zip(spec['metrics'],register):
        mid=metric['id'];op=metric['op'];count=0
        src=metric.get('source','derived')
        where=metric.get('where',metric.get('terms',[]))
        if op=='subdiv':
            x,y,z=[vals[k] for k in where];require(z>0,'nonpositive denominator')
            value=(x-y)/z
        else:
            if src not in cache:cache[src]=result_rows(root,src)
            chosen=cache[src]
            for k,rel,ref in where:
                if rel=='eq':chosen=[r for r in chosen if r[k]==ref]
                elif rel=='in':chosen=[r for r in chosen if r[k] in ref]
                else:chosen=[r for r in chosen if r[k] and ops[rel](Fraction(r[k]),Fraction(ref))]
            count=len(chosen)
            if op=='count':value=Fraction(count)
            elif op=='distinct_count':value=Fraction(len(set(tuple(r[k] for k in metric['keys']) for r in chosen)))
            else:
                numbers=[Fraction(r[metric['field']]) for r in chosen]
                if op=='value': require(len(numbers)==1,'scalar uniqueness '+mid);value=numbers[0]
                elif op=='sum':value=sum(numbers,Fraction(0))
                elif op=='min':value=min(numbers)
                elif op=='max':value=max(numbers)
                else:raise AssertionError('unknown op')
        vals[mid]=value
        expect={'metric':mid,'claim':metric['claim'],'source':src,'operation':op,'field':metric.get('field',''),'selector':json.dumps(where,separators=(',',':')),'matched_rows':str(count),'raw_value':str(value),'display':display(value,metric),'scope':claims[metric['claim']]['scope']}
        for k,v in expect.items():require(rec[k]==v,'register '+k+' '+mid)
        require(tex[mid]==expect['display'],'macro value '+mid)
    require(len(cache)==33,'result file roster')
    # Fixed independent cross-milestone invariants, not generated from the register.
    exact={'m3noduty':18,'m3nodutytotal':18,'m3unauthworse':18,'m4relativebad':14,'m4relativetotal':48,'m4equalbad':0,'m4equaltotal':48,'m5coop':10,'m5opfail':70,'m5optotal':70,'m6admitted':59,'m6total':1204,'m7admitted':783,'m8basicproductive':14,'m8basiccoop':0,'m9total':60,'m9unattained':48,'m10total':60,'m10conf':15,'m11comp75':14,'m11comp90':8,'m11comp95':6,'m13welfaregain':8,'m13positive':4,'m13comp':13,'m13conf':15,'m14survive':134,'m14total':165,'m14strict':135,'m14strictTotal':135,'m14conf':15,'m15qualified':1200,'m15off':105,'m15offTotal':105,'m15wcoarse':11,'m15wmedium':4,'m16bill_onlyreservation':0,'m16bill_onlyincumbent':0,'m16surplusreservation':93,'m16surplusincumbent':78,'m16rivals':171,'m16rivalTotal':171,'m16offzero':105,'m16offhigh':0,'m17adopt':594,'m17noadopt':666,'m17open':0,'m17total':1260,'m17dom':24,'m17beaten':156,'m17countertotal':180,'m17domcontexts':12,'m17prevpass':151,'m17prevtotal':171,'m17legacypass':0,'m17legacytotal':90}
    for k,v in exact.items():require(vals[k]==v,'independent expected '+k)
    for k in ['bill_onlyreservation','bill_onlyincumbent','surplusreservation','surplusincumbent']:require(vals[f'm16{k}Total']==93,'target-tier denominator')
    require(vals['m1aU']>0>vals['m1bU'] and vals['m1hiddenU']>0>vals['m1hiddenjoint'] and vals['m1c3U']>0 and vals['m1c6U']>0>vals['m1c9U'],'career return signs')
    require(vals['m2combinedJ']>vals['m2truthJ'] and all(vals['m2combined'+k]<vals['m2truth'+k] for k in ['E','high_skill','U','joint']),'entry/survival distinction')
    require(Fraction('.8586')<vals['m8q']<Fraction('.8588') and vals['m8qclosed']==0,'open quality infimum')
    require(Fraction('.0299')<vals['m12dropLo']<=vals['m12dropHi']<Fraction('.0305') and vals['m12oldDropLo']>Fraction('.51'),'matched cliff bounds')
    sums=Counter()
    for floor,targets in [('reservation',[90,90,54,54,12,0,0]),('incumbent',[90,87,54,51,12,0,0])]:
        for cost,n in zip(['0','05','10','15','20','30','50'],targets):
            prefix=f'm17v{cost}{floor}'
            require(vals[prefix+'ADOPT']==n and vals[prefix+'NO_ADOPT']==90-n and vals[prefix+'UNRESOLVED']==0,'adoption roster '+prefix)
            for x in ['ADOPT','NO_ADOPT','UNRESOLVED']:sums[x]+=vals[prefix+x]
    require(tuple(sums[x] for x in ['ADOPT','NO_ADOPT','UNRESOLVED'])==(594,666,0),'adoption totals')
    return len(used)
def load(root=H):
    return json.loads((root/'claims.json').read_text()),list(csv.DictReader((root/'generated/claim-register.csv').open())),(root/'generated/metrics.tex').read_text(),(root/'paper.tex').read_text()
if __name__=='__main__':
    spec,reg,tex,paper=load()
    n=source_audit(H,spec)
    u=check_editorial(H,spec,reg,tex,paper)
    print(f'PASS {n} frozen files; 19 source pins (17 local original manifests); 18 claim families, 199 scalars, {u} manuscript metrics, 33 result files; exact independent selector, rounding, invariants and roster correspondence')
