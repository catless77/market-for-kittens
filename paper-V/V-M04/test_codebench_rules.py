import unittest
from datetime import timedelta
from codebench_rules import *

def a(kind,start,end,ex='1'):
    return assessment(f'-- ASSESSMENT DATA:\n---- start: {start}\n---- end: {end}\n---- language: Python 3\n---- type: {kind}\n---- total_exercises: 1\n-- EXERCISES:\n---- exercise 01: {ex}\n')
def block(kind,stamp,score=None):
    return f'== {kind} ({stamp})\n-- CODE:\nprint(0)\n'+('' if score is None else f'-- GRADE:\n{score}%\n')+'*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*-*\n'
def grade(s=0,c=0,i=1,b=1,n=2):
    return f'---- final score  (0-10): {s}\n---- number of exercises: {n}\n---- correct: {c}\n---- incorrect: {i}\n---- blank: {b}\n'

class Rules(unittest.TestCase):
    def setUp(self):
        self.h=a('homework','2018-03-01 09:00','2018-04-10 09:00')
        self.e=a('exam','2018-03-23 09:00','2018-03-23 11:00','2 or 3')
        self.L=dt('2018-03-15 09:00')
    def test_schedule(self):self.assertEqual(landmark({1:self.h,2:self.e}),(self.h.start,self.L,2))
    def test_tied_exam(self):self.assertIsNone(landmark({1:self.h,2:self.e,3:self.e}))
    def test_exam_before_gap(self):
        self.assertIsNone(landmark({1:self.h,2:a('exam','2018-03-20 09:00','2018-03-20 11:00')}))
    def test_not_final_exam_cherry_pick(self):
        late=a('exam','2018-04-20 09:00','2018-04-20 11:00')
        self.assertEqual(landmark({1:self.h,2:self.e,3:late})[-1],2)
    def test_invalid_assessment(self):
        with self.assertRaises(ValueError): a('exam','2018-03-20 09:00','2018-03-20 08:00')
    def test_alternate_exercises(self):self.assertEqual(self.e.exercises,frozenset({2,3}))
    def test_bad_roster(self):
        with self.assertRaises(ValueError):a('exam','2018-03-20 09:00','2018-03-20 10:00','2 or 2')
    def test_ignore_tests(self):
        t=block('TEST','2018-03-01 12:00:00')+block('SUBMITION','2018-03-01 12:10:00',0)
        self.assertEqual(submissions(t),[(dt('2018-03-01 12:10:00'),0)])
    def test_missing_grade(self):
        self.assertIsNone(submissions(block('SUBMITION','2018-03-01 12:10:00'))[0][1])
    def test_invalid_grade(self):
        self.assertIsNone(submissions(block('SUBMITION','2018-03-01 12:10:00',101))[0][1])
    def test_future_and_before_release_ignored(self):
        x=[(dt('2018-02-28 09:00'),1),(dt('2018-03-01 10:00'),0),(dt('2018-03-02 10:00'),.5),(self.L,1)]
        out=task_signal(x,self.h,self.L)
        self.assertEqual(out[:2],(0,.5))
        self.assertEqual(len(out[2]),2)
    def test_same_time_conflict(self):
        t=dt('2018-03-01 10:00')
        self.assertIsNone(task_signal([(t,0),(t,1)],self.h,self.L))
    def test_identical_ties(self):
        t=dt('2018-03-01 10:00')
        self.assertEqual(task_signal([(t,.5),(t,.5)],self.h,self.L),(.5,0,[t]))
    def test_missing_early_score(self):
        t=dt('2018-03-01 10:00')
        self.assertIsNone(task_signal([(t,None),(t+timedelta(seconds=1),1)],self.h,self.L))
    def test_future_missing_cannot_change(self):
        t=dt('2018-03-01 10:00');x=[(t,.5)]
        self.assertEqual(task_signal(x,self.h,self.L),task_signal(x+[(self.L,None)],self.h,self.L))
    def test_three_tasks(self):
        t=dt('2018-03-01 10:00')
        self.assertIsNone(features([(0,1,[t])]*2))
        v=features([(0,1,[t]),(.5,0,[t]),(1,0,[t])])
        self.assertEqual(v['mean_first'],.5);self.assertAlmostEqual(v['first_full'],1/3)
    def test_zero_exam_grade_valid(self):self.assertEqual(exam_grade(grade()),(0,2))
    def test_blank_exam(self):
        with self.assertRaises(ValueError):exam_grade(grade(i=0,b=2))
    def test_bad_grade_counts(self):
        with self.assertRaises(ValueError):exam_grade(grade(n=3))
    def test_out_of_range(self):
        with self.assertRaises(ValueError):exam_grade(grade(s=11))
    def test_actual_grade_header(self):
        self.assertEqual(exam_grade(grade().replace('final score  (0-10)','grade (0-10)')),(0,2))
    def test_competing_grade_headers_refused(self):
        with self.assertRaises(ValueError): exam_grade(grade()+'---- grade (0-10): 10\n')
    def test_incomplete_metadata_preserves_schedule_only(self):
        s='---- start: 2018-03-23 09:00\n---- end: 2018-03-23 11:00\n---- language: Python 3\n---- type: exam\n---- total_exercises: 2\n---- exercise 01:\n---- exercise 02: 3\n'
        r=assessment(s,allow_incomplete=True)
        self.assertFalse(r.membership_valid);self.assertEqual(r.exercises,frozenset())
        self.assertEqual(r.start,self.e.start);self.assertEqual(r.n_blocks,2)
        with self.assertRaises(ValueError):assessment(s)
    def test_bad_header(self):
        with self.assertRaises(ValueError):submissions('unrecognized event')
if __name__=='__main__':unittest.main(verbosity=2)
