from release_checks import *
from revise191 import render
def rejects(label,fn,fragment):
    try:fn()
    except AssertionError as e:require(fragment in str(e),(label,str(e)))
    else:raise AssertionError('survived '+label)
    print('KILLED',label)
def mutate(rs,i,**kw):
    z=list(rs);z[i]=dict(z[i],**kw);return z
rows,ex,career=calculations()
rejects('missing schedule-context row',lambda:check_schedules(rows[1:]),'complete schedule-context roster')
rejects('fake nonexcluded result',lambda:check_schedules(mutate(rows,0,excludes_at_zero=0)),'both thresholds agree')
rejects('inflated ceiling without deficit correction',lambda:check_schedules(mutate(rows,0,optimistic_joint_ceiling='1')),'exact deficit identity')
rejects('omit direct firm-floor violation',lambda:check_floors(ex[1:]),'180 unique violations')
rejects('non-strict profile response',lambda:check_floors(mutate(ex,0,weak_slack_min='0')),'strict violation')
rejects('invented shortfall',lambda:check_floors(mutate(ex,0,shortfall='1')),'strict violation')
paper=render()
require(paper==(H/'paper.tex').read_text(),'exact manuscript reconstruction including intended numeric labels')
for old,new in [('n19utilityPositive','n19utilityNegative'),('n19fineboth','n19finebasic'),('pubReviewedMiss','pubCarefulMiss')]:
    corrupt=paper.replace(r'\M{'+old+'}',r'\M{'+new+'}',1)
    rejects('swap valid label '+old,lambda:require(corrupt==render(),'exact manuscript reconstruction'),'exact manuscript reconstruction')
print('PASS 9 semantic mutations and sentence-bound manuscript reconstruction')
