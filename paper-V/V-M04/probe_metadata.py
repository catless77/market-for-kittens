from pathlib import Path
import tarfile,re,sys,collections,json
from audit_codebench import META,EXEC,path
from codebench_rules import assessment,one,landmark
def main(sem,file):
 d=collections.defaultdict(dict);raw={};links=collections.Counter();k=collections.Counter()
 for m in (t:=tarfile.open(file,'r|gz')):
  if not m.isfile():continue
  n=path(m.name,sem)
  if not n:continue
  q=META.fullmatch(n)
  if q:
   s=t.extractfile(m).read().decode('utf-8-sig')
   rows=re.findall(r'^---- exercise\s+(\d+):\s*([^\r\n]*)$',s,re.M)
   raw[q[2],q[3]]=dict(kind=one(s,'type'),total=one(s,'total_exercises'),rows=[(i,x) for i,x in rows])
   try:d[q[2]][q[3]]=assessment(s)
   except ValueError as e:
    d[q[2]][q[3]]=None
    print('INVALID-ASSESSMENT-METADATA (no respondent data)',sem,q[2],q[3],str(e),raw[q[2],q[3]],'start',one(s,'start'),'end',one(s,'end'))
  q=EXEC.fullmatch(n)
  if q:links[q[2],q[4],q[5]]+=1
 for (cl,a,e),n in links.items():
  if (cl,a) not in raw:k['assessment_unlinked_files']+=n;continue
  v=raw[cl,a]; ids={int(i) for _,x in v['rows'] for i in re.findall(r'\d+',x)}
  if int(e) not in ids:
   k[v['kind']+'_unlinked_files']+=n
   k[v['kind']+'_unlinked_distinct_assessment_exercise']+=1
 print('UNLINKED ALL TIME',sem,dict(k))
if __name__=='__main__':main(sys.argv[1],sys.argv[2])
