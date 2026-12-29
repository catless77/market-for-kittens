#!/usr/bin/env python3
"""Illustrative normal-score simulation; not a fitted model or realized power."""
import csv,math,random,sys
rng=random.Random(20261229);n=3364;events=96
# Information approximation for rare binary outcome, under ideal observation.
# True complete-risk-set N and information are unknown; this is optimistic.
draws=[rng.gauss(0,1) for _ in range(50000)]
w=csv.writer(sys.stdout,delimiter='\t',lineterminator='\n')
w.writerow(['hypothetical_OR_per_SD','design_effect','conditional_predictor_variance','effective_events_proxy','SE_log_OR_approx','simulated_rejection_fraction'])
for de in (1,1.5,2):
 for variance in (1,.5):
  info=events*(1-events/n)*variance/de;se=1/math.sqrt(info)
  for odds in (1.15,1.30,1.50):
   power=sum(abs(z+math.log(odds)/se)>1.959964 for z in draws)/len(draws)
   w.writerow([odds,de,variance,round(info,1),round(se,4),round(power,3)])
