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
def source_audit(root,spec):
    pins=manifest(root/'SOURCE-PINS.sha256')
    ref=root/'inputs/m18-reference'
    old=manifest(ref/'SOURCE-PINS.sha256')
    require(len(old)==19 and pins==dict(old,**{'paper-IV/IV-M18/SHA256SUMS':digest(ref/'SHA256SUMS')}),'20 source pins with frozen M18')
    orig=manifest(ref/'SHA256SUMS')
    actual={str(p.relative_to(ref)) for p in ref.rglob('*') if p.is_file()}
    require(len(orig)==462 and actual==set(orig)|{'SHA256SUMS'},'complete M18 file roster')
    require(not any(p.is_symlink() for p in ref.rglob('*')),'source symlink')
    for rel,h in orig.items():require(digest(ref/rel)==h,'M18 reference digest '+rel)
    extras=root/'inputs/additional'
    expected={'IV-M01/inputs/worlds.json','IV-M02/inputs/constructed-extension.json'}
    require({str(p.relative_to(extras)) for p in extras.rglob('*') if p.is_file()}==expected,'extra input roster')
    for r in expected:
        name,rel=r.split('/',1)
        require(digest(extras/r)==manifest(ref/'inputs/frozen'/name/'SHA256SUMS')[rel],'additional frozen input bytes '+r)
    return len(orig)+2
def result_rows(root,source):
    with (root/source).open(newline='') as f:return list(csv.DictReader(f))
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
    require(len(spec['claims'])==len(claims)==20 and set(claims)=={f'C{i:02}' for i in range(1,21)},'claim roster')
    metric_ids=[m['id'] for m in spec['metrics']]
    require(len(metric_ids)==len(set(metric_ids))==322,'metric roster')
    require([r['metric'] for r in register]==metric_ids,'register roster/order')
    tex=dict(re.findall(r'\\expandafter\\def\\csname m:([A-Za-z0-9_]+)\\endcsname\{([^{}]*)\}',macro_text))
    require(len(tex)==len(re.findall(r'\\expandafter\\def\\csname m:',macro_text))==322 and set(tex)==set(metric_ids),'macro roster')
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
    require(len(cache)==44,'result file roster')
    # Frozen values must remain identical for all retained legacy metrics.
    ref=root/'inputs/m18-reference'
    old={r['metric']:r for r in csv.DictReader((ref/'generated/claim-register.csv').open())}
    deleted={'m13conf','m13leaves','m14survive','m14total','m14conf'}
    require(set(old)-set(vals)==deleted and len(set(old)&set(vals))==194,'legacy metric identity roster')
    for k in set(old)&set(vals):
        require(vals[k]==Fraction(old[k]['raw_value']) and tex[k]==old[k]['display'],'retained metric '+k)
    exact={'n19careerContexts':27,'n19entryPositive':27,'n19utilityPositive':9,'n19utilityNegative':18,
          'n19dualTotal':18,'n19dualU':12,'n19dualJ':6,'n19simzero':15,'n19simzeroTotal':15,
          'n19simTotal':60,'n19simLeaves':643,'n19adopt':594,'n19physical':660,'n19inferior':6,
          'n19physCases':450,'n19physLeaves':3960,'n19funded':594,'n19binding':594,'n19prefirmneg':96,
          'n19gatebind':91,'n19incumbents':294,'n19incStrict':103}
    for size in ('fine','medium','coarse'):
        exact.update({'n19sim'+size:15,'n19sim'+size+'Total':15})
        for end,num in [('total',165),('basic',134),('both',84),('pos',120),('posboth',54),('benchtotal',45),
                        ('benchfail',15),('benchmiss',0),('benchboth',30),('firmtotal',60),('firmfail',6),
                        ('firmmiss',0),('firmboth',54),('jointtotal',60),('jointfail',10),('jointmiss',50),('jointboth',0)]:
            exact['n19'+size+end]=num
    for cost,p,i in [('0',0,0),('05',0,3),('10',72,0),('15',72,3),('20',156,0),('30',180,0),('50',180,0)]:
        exact['n19v'+cost+'physical']=p;exact['n19v'+cost+'inferior']=i
    for k,value in exact.items():require(vals[k]==value,'independent expected '+k)
    for k,expected in {'n19fabricationE':'38.16','n19fabricationJ':'67.29','n19fabricationhigh_skill':'31.87','n19fabricationU':'0.88384',
         'n19hiddenE':'33.63','n19hiddenJ':'59.11','n19hiddenhigh_skill':'23.15','n19hiddenU':'1.02012',
         'n19zero3':'0.06809','n19zero6':'0.04758','n19zero9':'0.01063','n19lambda':'0.48019',
         'n19minSlack':'0.000005633','n19paymentMin':'0.013400','n19paymentMax':'0.090920'}.items():
        require(tex[k]==expected,'independent rendered value '+k)
    require(vals['n19adopt']+vals['n19physical']+vals['n19inferior']==1260,'mechanism decomposition')
    require(vals['n19examplefirm_net']<vals['n19examplelegacy_lower'] and vals['n19examplejoint_net']>=vals['n19examplegate'],'eligible example inequalities')
    return len(used)
def load(root=H):
    return json.loads((root/'claims.json').read_text()),list(csv.DictReader((root/'generated/claim-register.csv').open())),(root/'generated/metrics.tex').read_text(),(root/'paper.tex').read_text()
if __name__=='__main__':
    spec,reg,tex,paper=load()
    n=source_audit(H,spec)
    u=check_editorial(H,spec,reg,tex,paper)
    print(f'PASS {n} frozen files; 20 source pins; 20 claim families, 322 scalars, {u} manuscript metrics, 44 result files; exact independent selector, rounding, invariants and roster correspondence')
