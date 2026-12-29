"""Conservative reported-channel observation and linkage rules."""
def strict_link(slot,first,stop,current,roster):
 """Unique date candidate and independent current/end corroboration; not a proof of identity.
 Conflicts and many-to-one are never silently resolved."""
 if first is None or stop is not None and stop<first:return None
 matches=[r for r in roster if r['start']==first and (current is None or r['current']==current) and (stop is None or (r['current']==0 and r['stop']==stop))]
 if len(matches)!=1:return None
 r=matches[0]
 if r['slot']!=slot or r['stop'] is not None and r['stop']<first:return None # no inferred permutations
 if not (current is not None and r['current']==current or stop is not None and r['current']==0 and r['stop']==stop):return None
 return r['slot']
def wave_state(occ,roster,links,no_paid,codes,core):
 # positive exact code is known regardless of linkage/correspondence elsewhere.
 if any(c in core for c in occ.values()):return 'CORE_DETECTED'
 if no_paid and not occ and not roster:return 'EXPLICIT_NO_PAID_WORK'
 # 'linked noncore' distinguishes reported channel, NEVER true career non-entry
 if roster and len({r['uid'] for r in roster})==len(roster) and set(occ)==set(links) and len(occ)==len(roster) and set(links.values())=={r['slot'] for r in roster} and all(c in codes and c not in core for c in occ.values()):
  return 'LINKED_ALL_REPORTED_NONCORE'
 return 'UNKNOWN'
