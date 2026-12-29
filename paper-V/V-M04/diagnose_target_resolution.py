"""Schedule-only target-resolution diagnostics, plus label-support cardinality
already in the blind receipt. No model or score/feature association."""
import json,sys,collections
from pathlib import Path
from verify_codebench import metadata
args=sys.argv[1:]
out={}
for sem,name in [('2018-1',args[0]),('2019-1',args[1])]:
    a,en,lm=metadata(Path(name),sem)
    blocks=collections.Counter();gaps=collections.Counter();earlier=0;bad_irrelevant=0
    for cl,(cut,target) in lm.items():
        v=a[cl,target];blocks[v[3]]+=1
        gaps[(v[1]-cut).days]+=1
        if any(x[0]=='exam' and x[1]<cut for (c,j),x in a.items() if c==cl):earlier+=1
        bad_irrelevant+=sum(x[4] is None for (c,j),x in a.items() if c==cl and j!=target and not(x[0]=='homework' and x[1]<cut))
    out[sem]=dict(target_exam_question_blocks_class_counts=dict(sorted(blocks.items())),min_whole_days_landmark_to_exam=min(gaps),max_whole_days_landmark_to_exam=max(gaps),classes_with_earlier_exam=earlier,irrelevant_incomplete_assessment_rosters=bad_irrelevant)
Path(args[2]).write_text(json.dumps(out,indent=2)+'\n')
print('PASS: aggregate schedule and target resolution diagnostics (no scores used)')
