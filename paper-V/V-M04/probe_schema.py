"""Blind format diagnostic: no user values, score distributions or code payload output."""
import sys,tarfile,gzip,re,collections,json
from pathlib import Path
from codebench_rules import assessment,submissions,exam_grade
from audit_codebench import META,USER,EXEC,GRADE,path
from datetime import datetime
def run(file,sem):
 c=collections.Counter();err=collections.Counter();kinds=collections.Counter();languages=collections.Counter(); shapes=collections.Counter();grade_fields=collections.Counter();marker=collections.Counter()
 with tarfile.open(file,'r|gz') as f:
  for m in f:
   n=path(m.name,sem)
   if not n or not m.isfile():continue
   if META.fullmatch(n):
    c['assessment']+=1
    try:s=f.extractfile(m).read().decode('utf-8-sig')
    except UnicodeError:err['metadata encoding']+=1;continue
    for k,ct in [('type',kinds),('language',languages)]:
     a=re.findall(r'^---- '+k+r':\s*([^\r\n]+)$',s,re.M);ct.update([x.strip() for x in a])
    try:assessment(s);c['assessment_valid']+=1
    except Exception as e:err['assessment '+str(e)]+=1
   elif GRADE.fullmatch(n):
    c['grade']+=1
    try:s=f.extractfile(m).read().decode('utf-8-sig')
    except UnicodeError:err['grade encoding']+=1;continue
    grade_fields.update(re.findall(r'^---- ([^:\r\n]+):',s,re.M))
    try:exam_grade(s);c['grade_nonblank_valid']+=1
    except Exception as e:err['grade '+str(e)[:60]]+=1
   elif EXEC.fullmatch(n):
    c['exec']+=1
    try:s=f.extractfile(m).read().decode('utf-8-sig')
    except UnicodeError:err['exec encoding']+=1;continue
    for x in re.findall(r'^== ([A-Z]+) \(',s,re.M):marker[x]+=1
    try:
     ev=submissions(s);c['exec_parse_valid']+=1;c['submission_events']+=len(ev);c['submission_grade_missing_or_invalid']+=sum(v is None for t,v in ev)
    except Exception as e:err['execution '+str(e)[:60]]+=1
   else:
    # anonymized path shape alone, never participant ids
    shapes[re.sub(r'\d+','N',n)[:120]]+=1
  print(json.dumps(dict(semester=sem,counts=c,errors=err,kinds=kinds,languages=languages,grade_fields=grade_fields,markers=marker,other_file_shapes=dict(shapes.most_common(25))),indent=2))
if __name__=='__main__':run(Path(sys.argv[1]),sys.argv[2])
